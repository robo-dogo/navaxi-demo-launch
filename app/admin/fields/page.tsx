"use client";

import { useEffect, useMemo, useState } from "react";
import Link from "next/link";
import { aiListingQualityGate } from "@/data/adminExpansion";

type FieldType = "text" | "number" | "boolean" | "select" | "textarea";

type PropertyField = {
  key: string;
  label: string;
  icon: string;
  type: FieldType;
  visible: boolean;
  core: boolean;
};

const STORAGE_KEY = "stayfinder_property_fields";

const defaultFields: PropertyField[] = [
  {
    key: "bedrooms",
    label: "Bedrooms",
    icon: "\u{1F6CF}\uFE0F",
    type: "number",
    visible: true,
    core: true,
  },
  {
    key: "bathrooms",
    label: "Bathrooms",
    icon: "\u{1F6C1}",
    type: "number",
    visible: true,
    core: true,
  },
  {
    key: "area",
    label: "Area",
    icon: "\u{1F4D0}",
    type: "text",
    visible: true,
    core: true,
  },
  {
    key: "type",
    label: "Type",
    icon: "\u{1F3F7}\uFE0F",
    type: "text",
    visible: true,
    core: true,
  },
  {
    key: "livingRoom",
    label: "Living Room",
    icon: "\u{1F6CB}\uFE0F",
    type: "number",
    visible: true,
    core: true,
  },
  {
    key: "balcony",
    label: "Balcony",
    icon: "\u{1F305}",
    type: "number",
    visible: true,
    core: true,
  },
  {
    key: "gardenArea",
    label: "Garden",
    icon: "\u{1F331}",
    type: "number",
    visible: true,
    core: true,
  },
  {
    key: "terraceArea",
    label: "Terrace",
    icon: "\u{1F3E0}",
    type: "number",
    visible: true,
    core: true,
  },
  {
    key: "status",
    label: "Status",
    icon: "\u2705",
    type: "text",
    visible: true,
    core: true,
  },
  {
    key: "parking",
    label: "Parking",
    icon: "\u{1F697}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "furnishing",
    label: "Furnishing",
    icon: "\u{1FA91}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "floor",
    label: "Floor",
    icon: "\u{1F3E2}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "facing",
    label: "Facing",
    icon: "\u{1F9ED}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "propertyAge",
    label: "Property Age",
    icon: "\u23F0",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "petFriendly",
    label: "Pet Friendly",
    icon: "\u{1F43E}",
    type: "boolean",
    visible: true,
    core: false,
  },
  {
    key: "waterSupply",
    label: "Water Supply",
    icon: "\u{1F4A7}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "powerBackup",
    label: "Power Backup",
    icon: "\u26A1",
    type: "boolean",
    visible: true,
    core: false,
  },
  {
    key: "wifi",
    label: "Wi-Fi",
    icon: "\u{1F4F6}",
    type: "boolean",
    visible: true,
    core: false,
  },
  {
    key: "security",
    label: "Security",
    icon: "\u{1F6E1}\uFE0F",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "lift",
    label: "Lift",
    icon: "\u{1F6D7}",
    type: "boolean",
    visible: true,
    core: false,
  },
  {
    key: "kitchen",
    label: "Kitchen",
    icon: "\u{1F373}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "deposit",
    label: "Deposit",
    icon: "\u{1F4B0}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "nearbySchool",
    label: "Nearby School",
    icon: "\u{1F3EB}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "nearbyHospital",
    label: "Nearby Hospital",
    icon: "\u{1F3E5}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "nearbyMarket",
    label: "Nearby Market",
    icon: "\u{1F6D2}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "publicTransport",
    label: "Public Transport",
    icon: "\u{1F68C}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "gym",
    label: "Gym",
    icon: "\u{1F3CB}\uFE0F",
    type: "boolean",
    visible: true,
    core: false,
  },
  {
    key: "pool",
    label: "Pool",
    icon: "\u{1F3CA}",
    type: "boolean",
    visible: true,
    core: false,
  },
  {
    key: "airConditioning",
    label: "Air Conditioning",
    icon: "\u2744\uFE0F",
    type: "boolean",
    visible: true,
    core: false,
  },
];

const emptyField: PropertyField = {
  key: "",
  label: "",
  icon: "\u2728",
  type: "text",
  visible: true,
  core: false,
};

function makeKey(label: string) {
  return label
    .trim()
    .replace(/[^a-zA-Z0-9\s]/g, "")
    .replace(/\s+(.)/g, (_, char) => char.toUpperCase())
    .replace(/^\w/, (char) => char.toLowerCase());
}

function loadFieldsFromStorage(): PropertyField[] {
  const saved = localStorage.getItem(STORAGE_KEY);

  if (!saved) {
    return defaultFields;
  }

  try {
    const parsed = JSON.parse(saved);

    if (!Array.isArray(parsed)) {
      return defaultFields;
    }

    const savedMap = new Map<string, PropertyField>();

    parsed.forEach((field: PropertyField) => {
      if (field?.key) {
        savedMap.set(field.key, field);
      }
    });

    const mergedDefaults = defaultFields.map((field) => {
      const savedField = savedMap.get(field.key);

      return savedField
        ? {
            ...field,
            ...savedField,
            core: field.core,
          }
        : field;
    });

    const customFields = parsed.filter(
      (field: PropertyField) =>
        field?.key && !defaultFields.some((defaultField) => defaultField.key === field.key)
    );

    return [...mergedDefaults, ...customFields];
  } catch {
    return defaultFields;
  }
}

export default function AdminFieldSettingsPage() {
  const [fields, setFields] = useState<PropertyField[]>(defaultFields);
  const [draftField, setDraftField] = useState<PropertyField>(emptyField);
  const [search, setSearch] = useState("");

  useEffect(() => {
    setFields(loadFieldsFromStorage());
  }, []);

  useEffect(() => {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(fields));
  }, [fields]);

  const filteredFields = useMemo(() => {
    const query = search.trim().toLowerCase();

    if (!query) return fields;

    return fields.filter((field) => {
      return (
        field.label.toLowerCase().includes(query) ||
        field.key.toLowerCase().includes(query) ||
        field.type.toLowerCase().includes(query)
      );
    });
  }, [fields, search]);

  const visibleFieldCount = fields.filter((field) => field.visible).length;
  const hiddenFieldCount = fields.length - visibleFieldCount;
  const coreFieldCount = fields.filter((field) => field.core).length;
  const customFieldCount = fields.length - coreFieldCount;
  const qualityGateCheckCount = aiListingQualityGate.reduce(
    (total, gate) => total + gate.checks.length,
    0
  );
  function updateField(key: string, updates: Partial<PropertyField>) {
    setFields((prev) =>
      prev.map((field) =>
        field.key === key
          ? {
              ...field,
              ...updates,
            }
          : field
      )
    );
  }

  function addField() {
    const label = draftField.label.trim();

    if (!label) {
      alert("Field label is required.");
      return;
    }

    const key = draftField.key.trim() || makeKey(label);

    if (!key) {
      alert("Field key could not be generated.");
      return;
    }

    const alreadyExists = fields.some((field) => field.key === key);

    if (alreadyExists) {
      alert("A field with this key already exists.");
      return;
    }

    const newField: PropertyField = {
      ...draftField,
      key,
      label,
      icon: draftField.icon.trim() || "âœ¨",
      core: false,
    };

    setFields((prev) => [...prev, newField]);
    setDraftField(emptyField);
  }

  function deleteField(key: string) {
    setFields((prev) => prev.filter((field) => field.key !== key));
  }

  function resetFields() {
    const confirmed = confirm(
      "Reset all property fields to default settings?"
    );

    if (!confirmed) return;

    setFields(defaultFields);
  }

  return (
    <main className="min-h-screen bg-slate-100 px-6 py-28">
      <section className="mx-auto max-w-7xl">
        <div className="mb-8 flex flex-col gap-4 md:flex-row md:items-start md:justify-between">
          <div>
            <Link
              href="/admin"
              className="mb-3 inline-block text-sm font-semibold text-slate-600 hover:text-slate-950"
            >
              â† Back to Admin
            </Link>

            <h1 className="text-3xl font-bold text-slate-900">
              Property Field Settings
            </h1>

            <p className="mt-2 max-w-2xl text-slate-600">
              Control property fields and custom dimensions used by listings.
              These fields are the foundation for future AI listing quality
              checks, search readiness, and cleaner property intake.
            </p>
          </div>

          <button
            onClick={resetFields}
            className="rounded-xl border border-slate-300 bg-white px-5 py-3 font-semibold text-slate-800 hover:bg-slate-50"
          >
            Reset Defaults
          </button>
        </div>

        <div className="grid gap-6 lg:grid-cols-[1fr_2fr]">
          <section className="mb-6 grid gap-4 md:grid-cols-5">
          <div className="rounded-2xl bg-white p-5 shadow">
            <p className="text-sm text-slate-500">Total Fields</p>
            <p className="mt-2 text-3xl font-bold text-slate-900">
              {fields.length}
            </p>
          </div>

          <div className="rounded-2xl bg-white p-5 shadow">
            <p className="text-sm text-slate-500">Visible</p>
            <p className="mt-2 text-3xl font-bold text-green-700">
              {visibleFieldCount}
            </p>
          </div>

          <div className="rounded-2xl bg-white p-5 shadow">
            <p className="text-sm text-slate-500">Hidden</p>
            <p className="mt-2 text-3xl font-bold text-amber-700">
              {hiddenFieldCount}
            </p>
          </div>

          <div className="rounded-2xl bg-white p-5 shadow">
            <p className="text-sm text-slate-500">Core Fields</p>
            <p className="mt-2 text-3xl font-bold text-blue-700">
              {coreFieldCount}
            </p>
          </div>

          <div className="rounded-2xl bg-white p-5 shadow">
            <p className="text-sm text-slate-500">Custom Fields</p>
            <p className="mt-2 text-3xl font-bold text-purple-700">
              {customFieldCount}
            </p>
          </div>
        </section>

        <section className="mb-6 rounded-2xl border border-blue-100 bg-blue-50 p-5 shadow">
          <h2 className="text-xl font-bold text-blue-950">
            AI Listing Quality Gate Alignment
          </h2>

          <p className="mt-2 max-w-4xl text-sm leading-6 text-blue-800">
            Property fields are not just display settings. They become the
            structured listing DNA used for future AI checks, cleaner property
            intake, better search filters, and stronger customer trust.
          </p>

          <div className="mt-5 grid gap-4 lg:grid-cols-3">
            {aiListingQualityGate.map((gate) => (
              <article
                key={gate.title}
                className="rounded-xl border border-blue-100 bg-white p-4"
              >
                <div className="flex items-start justify-between gap-3">
                  <h3 className="font-bold text-slate-900">{gate.title}</h3>
                  <span className="rounded-full bg-blue-100 px-3 py-1 text-xs font-bold text-blue-700">
                    {gate.status}
                  </span>
                </div>

                <p className="mt-2 text-sm leading-6 text-slate-600">
                  {gate.description}
                </p>

                <p className="mt-3 text-xs font-semibold text-slate-500">
                  Checks: {gate.checks.length}
                </p>
              </article>
            ))}
          </div>

          <p className="mt-4 rounded-xl bg-white px-4 py-3 text-sm font-semibold text-slate-700">
            Total future AI checks connected to field quality:{" "}
            {qualityGateCheckCount}
          </p>
        </section>
        <section className="rounded-2xl bg-white p-5 shadow">
            <h2 className="text-xl font-bold text-slate-900">
              Add New Field
            </h2>

            <div className="mt-5 space-y-4">
              <div>
                <label className="mb-1 block text-sm font-semibold text-slate-700">
                  Label
                </label>
                <input
                  value={draftField.label}
                  onChange={(event) =>
                    setDraftField((prev) => ({
                      ...prev,
                      label: event.target.value,
                      key: makeKey(event.target.value),
                    }))
                  }
                  placeholder="Example: Maintenance Charge"
                  className="w-full rounded-xl border border-slate-300 px-4 py-3 outline-none focus:border-slate-900"
                />
              </div>

              <div>
                <label className="mb-1 block text-sm font-semibold text-slate-700">
                  Field Key
                </label>
                <input
                  value={draftField.key}
                  onChange={(event) =>
                    setDraftField((prev) => ({
                      ...prev,
                      key: event.target.value,
                    }))
                  }
                  placeholder="maintenanceCharge"
                  className="w-full rounded-xl border border-slate-300 px-4 py-3 outline-none focus:border-slate-900"
                />
              </div>

              <div>
                <label className="mb-1 block text-sm font-semibold text-slate-700">
                  Icon / Emoji
                </label>
                <input
                  value={draftField.icon}
                  onChange={(event) =>
                    setDraftField((prev) => ({
                      ...prev,
                      icon: event.target.value,
                    }))
                  }
                  placeholder="âœ¨"
                  className="w-full rounded-xl border border-slate-300 px-4 py-3 outline-none focus:border-slate-900"
                />
              </div>

              <div>
                <label className="mb-1 block text-sm font-semibold text-slate-700">
                  Field Type
                </label>
                <select
                  value={draftField.type}
                  onChange={(event) =>
                    setDraftField((prev) => ({
                      ...prev,
                      type: event.target.value as FieldType,
                    }))
                  }
                  className="w-full rounded-xl border border-slate-300 px-4 py-3 outline-none focus:border-slate-900"
                >
                  <option value="text">Text</option>
                  <option value="number">Number</option>
                  <option value="boolean">Yes / No</option>
                  <option value="select">Select</option>
                  <option value="textarea">Long Text</option>
                </select>
              </div>

              <label className="flex items-center gap-2 text-sm font-semibold text-slate-700">
                <input
                  type="checkbox"
                  checked={draftField.visible}
                  onChange={(event) =>
                    setDraftField((prev) => ({
                      ...prev,
                      visible: event.target.checked,
                    }))
                  }
                />
                Visible by default
              </label>

              <button
                onClick={addField}
                className="w-full rounded-xl bg-slate-900 px-5 py-3 font-bold text-white hover:bg-slate-800"
              >
                Add Field
              </button>
            </div>
          </section>

          <section className="rounded-2xl bg-white p-5 shadow">
            <div className="mb-5 flex flex-col gap-3 md:flex-row md:items-center md:justify-between">
              <div>
                <h2 className="text-xl font-bold text-slate-900">
                  Current Fields
                </h2>
                <p className="mt-1 text-sm text-slate-500">
                  Total fields: {fields.length}
                </p>
              </div>

              <input
                value={search}
                onChange={(event) => setSearch(event.target.value)}
                placeholder="Search fields..."
                className="rounded-xl border border-slate-300 px-4 py-3 outline-none focus:border-slate-900"
              />
            </div>

            <div className="space-y-4">
              {filteredFields.map((field) => (
                <div
                  key={field.key}
                  className="rounded-2xl border border-slate-200 bg-slate-50 p-4"
                >
                  <div className="grid gap-4 md:grid-cols-[80px_1fr_1fr_160px]">
                    <div>
                      <label className="mb-1 block text-xs font-semibold text-slate-500">
                        Icon
                      </label>
                      <input
                        value={field.icon}
                        onChange={(event) =>
                          updateField(field.key, {
                            icon: event.target.value,
                          })
                        }
                        className="w-full rounded-xl border border-slate-300 px-3 py-2 text-center text-xl outline-none focus:border-slate-900"
                      />
                    </div>

                    <div>
                      <label className="mb-1 block text-xs font-semibold text-slate-500">
                        Label
                      </label>
                      <input
                        value={field.label}
                        onChange={(event) =>
                          updateField(field.key, {
                            label: event.target.value,
                          })
                        }
                        className="w-full rounded-xl border border-slate-300 px-3 py-2 outline-none focus:border-slate-900"
                      />
                    </div>

                    <div>
                      <label className="mb-1 block text-xs font-semibold text-slate-500">
                        Key
                      </label>
                      <input
                        value={field.key}
                        disabled={field.core}
                        onChange={(event) =>
                          updateField(field.key, {
                            key: event.target.value,
                          })
                        }
                        className="w-full rounded-xl border border-slate-300 px-3 py-2 outline-none disabled:bg-slate-200 disabled:text-slate-500"
                      />
                    </div>

                    <div>
                      <label className="mb-1 block text-xs font-semibold text-slate-500">
                        Type
                      </label>
                      <select
                        value={field.type}
                        onChange={(event) =>
                          updateField(field.key, {
                            type: event.target.value as FieldType,
                          })
                        }
                        className="w-full rounded-xl border border-slate-300 px-3 py-2 outline-none focus:border-slate-900"
                      >
                        <option value="text">Text</option>
                        <option value="number">Number</option>
                        <option value="boolean">Yes / No</option>
                        <option value="select">Select</option>
                        <option value="textarea">Long Text</option>
                      </select>
                    </div>
                  </div>

                  <div className="mt-4 flex flex-wrap items-center justify-between gap-3">
                    <div className="flex flex-wrap gap-2">
                      <span
                        className={`rounded-full px-3 py-1 text-xs font-bold ${
                          field.core
                            ? "bg-blue-100 text-blue-700"
                            : "bg-purple-100 text-purple-700"
                        }`}
                      >
                        {field.core ? "Core Field" : "Custom Field"}
                      </span>

                      <span
                        className={`rounded-full px-3 py-1 text-xs font-bold ${
                          field.visible
                            ? "bg-green-100 text-green-700"
                            : "bg-slate-200 text-slate-600"
                        }`}
                      >
                        {field.visible ? "Visible" : "Hidden"}
                      </span>
                    </div>

                    <div className="flex flex-wrap gap-2">
                      <button
                        onClick={() =>
                          updateField(field.key, {
                            visible: !field.visible,
                          })
                        }
                        className="rounded-xl bg-amber-500 px-4 py-2 text-sm font-bold text-white hover:bg-amber-600"
                      >
                        {field.visible ? "Hide" : "Show"}
                      </button>

                      {!field.core && (
                        <button
                          onClick={() => deleteField(field.key)}
                          className="rounded-xl bg-red-600 px-4 py-2 text-sm font-bold text-white hover:bg-red-700"
                        >
                          Delete
                        </button>
                      )}
                    </div>
                  </div>
                </div>
              ))}

              {filteredFields.length === 0 && (
                <p className="rounded-xl bg-slate-100 p-4 text-slate-500">
                  No matching fields found.
                </p>
              )}
            </div>
          </section>
        </div>
      </section>
    </main>
  );
}

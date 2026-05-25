"use client";

import Link from "next/link";
import type { FormEvent } from "react";
import { useEffect, useMemo, useState } from "react";
import { useParams } from "next/navigation";
import { properties as starterProperties } from "@/data/properties";
import PublicAIShell from "@/components/PublicAIShell";

type FieldType = "text" | "number" | "boolean" | "select" | "textarea";

type PropertyField = {
  key: string;
  label: string;
  icon: string;
  type: FieldType;
  visible: boolean;
  core: boolean;
};

type Property = {
  id: string | number;
  title?: string;
  location?: string;
  city?: string;
  price?: string;
  type?: string;
  status?: string;
  image?: string;
  area?: string;
  bedrooms?: number;
  bathrooms?: number;
  livingRoom?: number;
  balcony?: number;
  gardenArea?: number;
  terraceArea?: number;
  description?: string;
  hidden?: boolean;
  [key: string]: any;
};

type DisplayField = {
  key: string;
  label: string;
  value: any;
  icon: string;
  core: boolean;
};

const PROPERTY_STORAGE_KEYS = [
  "stayfinder_saved_properties",
  "stayfinder_stress_test_properties",
  "stayfinder_properties",
  "savedProperties",
  "properties",
  "demoProperties",
  "adminProperties",
  "propertyListings",
  "listings",
];

const FIELD_SETTINGS_KEY = "stayfinder_property_fields";
const ENQUIRIES_KEY = "stayfinder_property_enquiries";
const SAVED_FAVORITES_KEY = "stayfinder_favorite_property_ids";

const defaultFieldSettings: PropertyField[] = [
  {
    key: "bedrooms",
    label: "Bedrooms",
    icon: "ðŸ›ï¸",
    type: "number",
    visible: true,
    core: true,
  },
  {
    key: "bathrooms",
    label: "Bathrooms",
    icon: "ðŸ›",
    type: "number",
    visible: true,
    core: true,
  },
  {
    key: "area",
    label: "Area",
    icon: "ðŸ“",
    type: "text",
    visible: true,
    core: true,
  },
  {
    key: "type",
    label: "Type",
    icon: "ðŸ·ï¸",
    type: "text",
    visible: true,
    core: true,
  },
  {
    key: "livingRoom",
    label: "Living Room",
    icon: "ðŸ›‹ï¸",
    type: "number",
    visible: true,
    core: true,
  },
  {
    key: "balcony",
    label: "Balcony",
    icon: "ðŸŒ…",
    type: "number",
    visible: true,
    core: true,
  },
  {
    key: "gardenArea",
    label: "Garden",
    icon: "ðŸŒ¹",
    type: "number",
    visible: true,
    core: true,
  },
  {
    key: "terraceArea",
    label: "Terrace",
    icon: "ðŸ ",
    type: "number",
    visible: true,
    core: true,
  },
  {
    key: "status",
    label: "Status",
    icon: "âœ…",
    type: "text",
    visible: true,
    core: true,
  },
  {
    key: "parking",
    label: "Parking",
    icon: "ðŸš—",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "furnishing",
    label: "Furnishing",
    icon: "ðŸª‘",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "floor",
    label: "Floor",
    icon: "ðŸ¢",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "facing",
    label: "Facing",
    icon: "ðŸ§­",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "propertyAge",
    label: "Property Age",
    icon: "ðŸ•°ï¸",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "petFriendly",
    label: "Pet Friendly",
    icon: "ðŸ¾",
    type: "boolean",
    visible: true,
    core: false,
  },
  {
    key: "waterSupply",
    label: "Water Supply",
    icon: "ðŸ’§",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "powerBackup",
    label: "Power Backup",
    icon: "âš¡",
    type: "boolean",
    visible: true,
    core: false,
  },
  {
    key: "wifi",
    label: "Wi-Fi",
    icon: "ðŸ“¶",
    type: "boolean",
    visible: true,
    core: false,
  },
  {
    key: "security",
    label: "Security",
    icon: "ðŸ›¡ï¸",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "lift",
    label: "Lift",
    icon: "ðŸ›—",
    type: "boolean",
    visible: true,
    core: false,
  },
  {
    key: "kitchen",
    label: "Kitchen",
    icon: "ðŸ³",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "deposit",
    label: "Deposit",
    icon: "ðŸ’°",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "nearbySchool",
    label: "Nearby School",
    icon: "ðŸ«",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "nearbyHospital",
    label: "Nearby Hospital",
    icon: "ðŸ¥",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "nearbyMarket",
    label: "Nearby Market",
    icon: "ðŸ›’",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "publicTransport",
    label: "Public Transport",
    icon: "ðŸšŒ",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "gym",
    label: "Gym",
    icon: "ðŸ‹ï¸",
    type: "boolean",
    visible: true,
    core: false,
  },
  {
    key: "pool",
    label: "Pool",
    icon: "ðŸŠ",
    type: "boolean",
    visible: true,
    core: false,
  },
  {
    key: "airConditioning",
    label: "Air Conditioning",
    icon: "â„ï¸",
    type: "boolean",
    visible: true,
    core: false,
  },
];

function normalizeProperty(raw: any): Property {
  return {
    ...raw,
    id: raw?.id ?? "",
    title: raw?.title ?? "Untitled Property",
    location: raw?.location ?? "",
    city: raw?.city ?? "",
    price: raw?.price ?? "",
    type: raw?.type ?? "",
    status: raw?.status ?? "Available",
    image: raw?.image ?? "/property1.jpg",
    area: raw?.area ?? "",
    bedrooms: Number(raw?.bedrooms ?? 0),
    bathrooms: Number(raw?.bathrooms ?? 0),
    livingRoom: Number(raw?.livingRoom ?? 0),
    balcony: Number(raw?.balcony ?? 0),
    gardenArea: Number(raw?.gardenArea ?? 0),
    terraceArea: Number(raw?.terraceArea ?? 0),
    description: raw?.description ?? "",
    hidden: Boolean(raw?.hidden ?? false),
  };
}

function collectPropertiesFromParsed(parsed: any, collected: Property[]) {
  if (Array.isArray(parsed)) {
    collected.push(...parsed.map(normalizeProperty));
    return;
  }

  if (parsed && typeof parsed === "object") {
    const possibleArrays = [
      parsed.properties,
      parsed.savedProperties,
      parsed.demoProperties,
      parsed.adminProperties,
      parsed.propertyListings,
      parsed.listings,
      parsed.items,
      parsed.data,
    ];

    possibleArrays.forEach((item) => {
      if (Array.isArray(item)) {
        collected.push(...item.map(normalizeProperty));
      }
    });
  }
}

function getPropertiesFromLocalStorage(): Property[] {
  const collected: Property[] = [];

  PROPERTY_STORAGE_KEYS.forEach((key) => {
    const value = localStorage.getItem(key);

    if (!value) return;

    try {
      collectPropertiesFromParsed(JSON.parse(value), collected);
    } catch {
      // Ignore broken storage values
    }
  });

  return collected;
}

function loadFieldSettings(): PropertyField[] {
  const saved = localStorage.getItem(FIELD_SETTINGS_KEY);

  if (!saved) return defaultFieldSettings;

  try {
    const parsed = JSON.parse(saved);

    if (!Array.isArray(parsed)) return defaultFieldSettings;

    const savedMap = new Map<string, PropertyField>();

    parsed.forEach((field: PropertyField) => {
      if (field?.key) {
        savedMap.set(field.key, field);
      }
    });

    const mergedDefaults = defaultFieldSettings.map((field) => {
      const savedField = savedMap.get(field.key);

      return savedField
        ? {
            ...field,
            ...savedField,
            core: field.core,
          }
        : field;
    });

    const customFields = parsed.filter((field: PropertyField) => {
      return (
        field?.key &&
        !defaultFieldSettings.some(
          (defaultField) => defaultField.key === field.key
        )
      );
    });

    return [...mergedDefaults, ...customFields];
  } catch {
    return defaultFieldSettings;
  }
}

function formatValue(value: any) {
  if (value === null || value === undefined) return "Not specified";

  if (typeof value === "boolean") return value ? "Yes" : "No";

  if (Array.isArray(value)) return value.length ? value.join(", ") : "Not specified";

  if (typeof value === "object") return JSON.stringify(value);

  if (value === "") return "Not specified";

  return String(value);
}

function hasMeaningfulValue(value: any) {
  if (value === null || value === undefined) return false;
  if (typeof value === "string" && value.trim() === "") return false;
  if (Array.isArray(value) && value.length === 0) return false;
  return true;
}

function buildDisplayFields(
  property: Property,
  fieldSettings: PropertyField[]
): DisplayField[] {
  return fieldSettings
    .filter((field) => field.visible)
    .filter((field) => {
      if (field.core) return true;
      return hasMeaningfulValue(property[field.key]);
    })
    .map((field) => ({
      key: field.key,
      label: field.label,
      icon: field.icon || "âœ¨",
      value: property[field.key],
      core: field.core,
    }));
}

function readFavoriteIds(): string[] {
  const saved = localStorage.getItem(SAVED_FAVORITES_KEY);

  if (!saved) return [];

  try {
    const parsed = JSON.parse(saved);

    if (!Array.isArray(parsed)) return [];

    return parsed.map(String);
  } catch {
    return [];
  }
}

export default function PropertyDetailPage() {
  const params = useParams();
  const routeId = Array.isArray(params.id) ? params.id[0] : params.id;

  const [localProperties, setLocalProperties] = useState<Property[]>([]);
  const [fieldSettings, setFieldSettings] =
    useState<PropertyField[]>(defaultFieldSettings);
  const [loaded, setLoaded] = useState(false);

  const [favoriteIds, setFavoriteIds] = useState<string[]>([]);
  const [enquiryName, setEnquiryName] = useState("");
  const [enquiryContact, setEnquiryContact] = useState("");
  const [enquiryMessage, setEnquiryMessage] = useState("");
  const [enquiryStatus, setEnquiryStatus] = useState("");

  useEffect(() => {
    setLocalProperties(getPropertiesFromLocalStorage());
    setFieldSettings(loadFieldSettings());
    setFavoriteIds(readFavoriteIds());
    setLoaded(true);
  }, []);

  const allProperties = useMemo(() => {
    const starter = starterProperties.map(normalizeProperty);
    const local = localProperties.map(normalizeProperty);

    const merged = [...local, ...starter];
    const seen = new Set<string>();

    return merged.filter((property) => {
      const id = String(property.id);

      if (!id || seen.has(id)) return false;

      seen.add(id);
      return true;
    });
  }, [localProperties]);

  const property = allProperties.find((item) => {
    return String(item.id) === String(routeId);
  });

  const propertyId = String(property?.id ?? routeId ?? "");
  const isSaved = favoriteIds.includes(propertyId);

  function toggleSaveProperty() {
    const currentIds = readFavoriteIds();

    const nextIds = currentIds.includes(propertyId)
      ? currentIds.filter((id) => id !== propertyId)
      : [propertyId, ...currentIds];

    localStorage.setItem(SAVED_FAVORITES_KEY, JSON.stringify(nextIds));
    setFavoriteIds(nextIds);
  }

  function handleSendEnquiry(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    if (!property) return;

    if (!enquiryName.trim() || !enquiryContact.trim()) {
      setEnquiryStatus("Name and contact are required.");
      return;
    }

    const saved = localStorage.getItem(ENQUIRIES_KEY);
    let previousEnquiries: any[] = [];

    if (saved) {
      try {
        const parsed = JSON.parse(saved);

        if (Array.isArray(parsed)) {
          previousEnquiries = parsed;
        }
      } catch {
        previousEnquiries = [];
      }
    }

    const newEnquiry = {
      id: `enquiry-${Date.now()}`,
      propertyId,
      propertyTitle: property.title,
      name: enquiryName,
      contact: enquiryContact,
      message: enquiryMessage,
      createdAt: new Date().toISOString(),
    };

    localStorage.setItem(
      ENQUIRIES_KEY,
      JSON.stringify([newEnquiry, ...previousEnquiries])
    );

    setEnquiryName("");
    setEnquiryContact("");
    setEnquiryMessage("");
    setEnquiryStatus("Enquiry saved.");
  }

  if (!loaded) {
    return (
      <>
      <PublicAIShell placeholder="Ask about this property, enquiry, visit planning, documents, or nearby services..." compactLabel="SF" />
      <main className="min-h-screen bg-[#f8fafc] px-4 pb-44 pt-44 md:px-6 md:pt-48 lg:pb-44 lg:pt-28">
      <button
        type="button"
        onClick={() => {
          try {
            window.sessionStorage.setItem("navaxi.demoView.shouldRestore.v3", "yes");
          } catch {
            // Demo-only restore flag.
          }

          if (window.history.length > 1) {
            window.history.back();
          } else {
            window.location.href = "/demo-view";
          }
        }}
        className="navaxi-direct-property-back-button fixed left-3 top-[4.35rem] z-[2147483647] inline-flex items-center justify-center rounded-full border border-white/25 bg-slate-950 px-3 py-2 text-[11px] font-black uppercase tracking-[0.12em] text-white shadow-2xl shadow-slate-950/60 backdrop-blur active:scale-95 md:left-4 md:top-[4.65rem]"
        aria-label="Back to Listings"
      >
        â† Back to Listings
      </button>

        <section className="mx-auto max-w-5xl rounded-2xl bg-white p-8 shadow">
          <h1 className="text-2xl font-bold text-slate-900">
            Loading property...
          </h1>
        </section>
      </main>
    </>
  );
  }

  if (!property) {
    return (
      <>
      <PublicAIShell placeholder="Ask about this property, enquiry, visit planning, documents, or nearby services..." compactLabel="SF" />
      <main className="min-h-screen bg-[#f8fafc] px-4 pb-44 pt-44 md:px-6 md:pt-48 lg:pb-44 lg:pt-28">
      <button
        type="button"
        onClick={() => {
          try {
            window.sessionStorage.setItem("navaxi.demoView.shouldRestore.v3", "yes");
          } catch {
            // Demo-only restore flag.
          }

          if (window.history.length > 1) {
            window.history.back();
          } else {
            window.location.href = "/demo-view";
          }
        }}
        className="navaxi-direct-property-back-button fixed left-3 top-[4.35rem] z-[2147483647] inline-flex items-center justify-center rounded-full border border-white/25 bg-slate-950 px-3 py-2 text-[11px] font-black uppercase tracking-[0.12em] text-white shadow-2xl shadow-slate-950/60 backdrop-blur active:scale-95 md:left-4 md:top-[4.65rem]"
        aria-label="Back to Listings"
      >
        â† Back to Listings
      </button>

        <section className="mx-auto max-w-5xl rounded-2xl bg-white p-8 shadow">
          <h1 className="text-3xl font-bold text-slate-900">
            Property not found
          </h1>

          <p className="mt-3 text-slate-600">
            The page opened correctly, but no property with this ID was found.
          </p>

          <p className="mt-3 rounded-xl bg-slate-100 p-4 text-sm text-slate-700">
            Current route ID: <strong>{String(routeId)}</strong>
          </p>

          <Link
            href="/"
            className="mt-6 inline-block rounded-xl bg-slate-900 px-5 py-3 font-semibold text-white hover:bg-slate-800"
          >
            Go back home
          </Link>
        </section>
      </main>
    </>
  );
  }

  const displayFields = buildDisplayFields(property, fieldSettings);
  const mainFields = displayFields.filter((field) => field.core);
  const moreFields = displayFields.filter((field) => !field.core);

  return (
    <>
      <PublicAIShell placeholder="Ask about this property, enquiry, visit planning, documents, or nearby services..." compactLabel="SF" />
      <main className="min-h-screen bg-[#f8fafc] px-4 pb-44 pt-44 md:px-6 md:pt-48 lg:pb-44 lg:pt-28">
      <button
        type="button"
        onClick={() => {
          try {
            window.sessionStorage.setItem("navaxi.demoView.shouldRestore.v3", "yes");
          } catch {
            // Demo-only restore flag.
          }

          if (window.history.length > 1) {
            window.history.back();
          } else {
            window.location.href = "/demo-view";
          }
        }}
        className="navaxi-direct-property-back-button fixed left-3 top-[4.35rem] z-[2147483647] inline-flex items-center justify-center rounded-full border border-white/25 bg-slate-950 px-3 py-2 text-[11px] font-black uppercase tracking-[0.12em] text-white shadow-2xl shadow-slate-950/60 backdrop-blur active:scale-95 md:left-4 md:top-[4.65rem]"
        aria-label="Back to Listings"
      >
        â† Back to Listings
      </button>

      <section className="mx-auto max-w-6xl">
        <Link
          href="/"
          className="mb-6 inline-block text-sm font-semibold text-slate-600 hover:text-slate-950"
        >
          â† Back to listings
        </Link>

        <div className="overflow-hidden rounded-[2rem] bg-white/95 shadow-xl ring-1 ring-slate-200/70 backdrop-blur dark:bg-white/5 dark:ring-white/10">
          <img
            src={property.image || "/property1.jpg"}
            alt={property.title || "Property image"}
            className="h-80 w-full object-cover md:h-[28rem]"
          />

          <div className="p-6 md:p-8">
            <div className="flex flex-col gap-4 md:flex-row md:items-start md:justify-between">
              <div>
                <h1 className="text-3xl font-bold text-slate-900 md:text-4xl">
                  {property.title}
                </h1>

                <p className="mt-2 text-lg text-slate-600">
                  ðŸ“ {property.location}
                </p>

                <p className="mt-1 text-slate-500">{property.city}</p>
              </div>

              <div className="rounded-2xl bg-slate-900 px-5 py-4 text-white">
                <p className="text-sm text-slate-300">Price</p>
                <p className="text-2xl font-bold">
                  {property.price || "Price not listed"}
                </p>
              </div>
            </div>

            {mainFields.length > 0 && (
              <div className="mt-8">
                <h2 className="mb-4 text-2xl font-bold text-slate-900">
                  Property Features
                </h2>

                <div className="grid grid-cols-2 gap-4 md:grid-cols-3">
                  {mainFields.map((field) => (
                    <div
                      key={field.key}
                      className="rounded-2xl border border-slate-200 bg-white p-4 shadow-sm dark:border-white/10 dark:bg-white/5"
                    >
                      <div className="mb-2 text-2xl">{field.icon}</div>

                      <p className="text-sm text-slate-500">{field.label}</p>

                      <p className="text-lg font-semibold text-slate-900">
                        {formatValue(field.value)}
                      </p>
                    </div>
                  ))}
                </div>
              </div>
            )}

            {moreFields.length > 0 && (
              <div className="mt-8">
                <h2 className="mb-4 text-2xl font-bold text-slate-900">
                  More Details
                </h2>

                <div className="grid grid-cols-2 gap-4 md:grid-cols-3">
                  {moreFields.map((field) => (
                    <div
                      key={field.key}
                      className="rounded-2xl border border-slate-200 bg-white p-4 shadow-sm dark:border-white/10 dark:bg-white/5"
                    >
                      <div className="mb-2 text-2xl">{field.icon}</div>

                      <p className="text-sm text-slate-500">{field.label}</p>

                      <p className="text-lg font-semibold text-slate-900">
                        {formatValue(field.value)}
                      </p>
                    </div>
                  ))}
                </div>
              </div>
            )}

            <div className="mt-8">
              <h2 className="mb-3 text-2xl font-bold text-slate-900">
                Description
              </h2>

              <p className="leading-7 text-slate-700">
                {property.description || "No description added yet."}
              </p>
            </div>

            <div className="mt-8 grid gap-6 lg:grid-cols-[1.2fr_0.8fr]">
              <form
                onSubmit={handleSendEnquiry}
                className="rounded-3xl border border-slate-200 bg-white/80 p-5 shadow-sm dark:border-white/10 dark:bg-white/5"
              >
                <h2 className="text-xl font-bold text-slate-900">
                  Send Enquiry
                </h2>

                <p className="mt-2 text-slate-600">
                  Ask a question, request a visit, or contact the owner/agent.
                </p>

                <div className="mt-5 grid gap-4 md:grid-cols-2">
                  <input
                    value={enquiryName}
                    onChange={(event) => setEnquiryName(event.target.value)}
                    placeholder="Your name"
                    className="rounded-xl border border-slate-300 px-4 py-3 outline-none focus:border-slate-900"
                  />

                  <input
                    value={enquiryContact}
                    onChange={(event) => setEnquiryContact(event.target.value)}
                    placeholder="Phone or email"
                    className="rounded-xl border border-slate-300 px-4 py-3 outline-none focus:border-slate-900"
                  />
                </div>

                <textarea
                  value={enquiryMessage}
                  onChange={(event) => setEnquiryMessage(event.target.value)}
                  placeholder="Message"
                  rows={4}
                  className="mt-4 w-full rounded-xl border border-slate-300 px-4 py-3 outline-none focus:border-slate-900"
                />

                {enquiryStatus && (
                  <p className="mt-3 text-sm font-semibold text-slate-700">
                    {enquiryStatus}
                  </p>
                )}

                <button
                  type="submit"
                  className="mt-5 rounded-xl bg-blue-600 px-5 py-3 font-bold text-white hover:bg-blue-700"
                >
                  Send Enquiry
                </button>
              </form>

              <div className="rounded-3xl border border-slate-200 bg-white/80 p-5 shadow-sm dark:border-white/10 dark:bg-white/5">
                <h2 className="text-xl font-bold text-slate-900">
                  Save Property
                </h2>

                <p className="mt-2 text-slate-600">
                  Save this property so you can return to it later.
                </p>

                <button
                  onClick={toggleSaveProperty}
                  className={`mt-5 w-full rounded-xl px-5 py-3 font-bold text-white ${
                    isSaved
                      ? "bg-slate-700 hover:bg-slate-800"
                      : "bg-green-600 hover:bg-green-700"
                  }`}
                >
                  {isSaved ? "Saved âœ“" : "Save Property"}
                </button>

                <a
                  href={`https://wa.me/?text=${encodeURIComponent(
                    `I am interested in this property: ${property.title} - ${property.location}`
                  )}`}
                  target="_blank"
                  rel="noreferrer"
                  className="mt-3 block w-full rounded-xl bg-emerald-600 px-5 py-3 text-center font-bold text-white hover:bg-emerald-700"
                >
                  WhatsApp
                </a>
              </div>
            </div>
          </div>
        </div>
      </section>
      </main>
    </>
  );
}



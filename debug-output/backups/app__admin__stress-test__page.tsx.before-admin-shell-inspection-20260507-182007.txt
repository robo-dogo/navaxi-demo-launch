"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { adminModules, aiListingQualityGate, auditLogs } from "@/data/adminExpansion";

type FieldType = "text" | "number" | "boolean" | "select" | "textarea";

type PropertyField = {
  key: string;
  label: string;
  icon: string;
  type: FieldType;
  visible: boolean;
  core: boolean;
};

type StressProperty = {
  id: string;
  title: string;
  location: string;
  city: string;
  price: string;
  type: string;
  status: string;
  image: string;
  area: string;
  bedrooms: number;
  bathrooms: number;
  livingRoom: number;
  balcony: number;
  gardenArea: number;
  terraceArea: number;
  description: string;
  hidden?: boolean;
  [key: string]: any;
};

const STRESS_PROPERTIES_KEY = "stayfinder_stress_test_properties";
const FIELD_SETTINGS_KEY = "stayfinder_property_fields";
const FIELD_BACKUP_KEY = "stayfinder_backup_property_fields_before_stress";

const stressFieldSettings: PropertyField[] = [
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
    label: "Balcony Hidden Test",
    icon: "ðŸŒ…",
    type: "number",
    visible: false,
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
    label: "Status Hidden Test",
    icon: "âœ…",
    type: "text",
    visible: false,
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
    key: "amenities",
    label: "Amenities",
    icon: "âœ¨",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "documents",
    label: "Documents",
    icon: "ðŸ“„",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "ownerNote",
    label: "Owner Note Hidden Test",
    icon: "ðŸ™ˆ",
    type: "textarea",
    visible: false,
    core: false,
  },
];

const stressProperties: StressProperty[] = [
  {
    id: "stress-001",
    title: "Stress Test Full Feature Apartment",
    location: "Panaji, Goa",
    city: "Panaji",
    price: "₹42,000/month",
    type: "Flat",
    status: "Available",
    image: "/property1.jpg",
    area: "1450 sq.ft",
    bedrooms: 3,
    bathrooms: 2,
    livingRoom: 1,
    balcony: 2,
    gardenArea: 1,
    terraceArea: 1,
    description:
      "Full-feature stress test property with almost every available field filled.",
    parking: "Covered parking",
    furnishing: "Fully furnished",
    floor: "4th floor",
    facing: "East facing",
    propertyAge: "3 years",
    petFriendly: true,
    waterSupply: "24/7 municipal + borewell",
    powerBackup: true,
    wifi: true,
    security: "CCTV + guard",
    lift: true,
    kitchen: "Modular kitchen",
    deposit: "2 months",
    amenities: ["Gym", "Pool", "Clubhouse"],
    documents: {
      titleClear: true,
      taxPaid: true,
      occupancyCertificate: true,
    },
    ownerNote: "This should stay hidden if field settings are respected.",
  },
  {
    id: "stress-002",
    title: "Stress Test Minimal Listing",
    location: "Margao, Goa",
    city: "Margao",
    price: "",
    type: "Room",
    status: "Draft",
    image: "/property2.jpg",
    area: "",
    bedrooms: 0,
    bathrooms: 0,
    livingRoom: 0,
    balcony: 0,
    gardenArea: 0,
    terraceArea: 0,
    description:
      "Minimal property. This tests empty values and Not specified fallbacks.",
    parking: "",
    furnishing: "",
    petFriendly: false,
    powerBackup: false,
    wifi: false,
    lift: false,
  },
  {
    id: "stress-003",
    title: "Stress Test Land Plot",
    location: "Mapusa, Goa",
    city: "Mapusa",
    price: "₹85,00,000",
    type: "Land",
    status: "For Sale",
    image: "/property3.jpg",
    area: "6000 sq.ft",
    bedrooms: 0,
    bathrooms: 0,
    livingRoom: 0,
    balcony: 0,
    gardenArea: 1,
    terraceArea: 0,
    description:
      "Land listing with property-specific values. Tests non-apartment data.",
    facing: "North-East",
    waterSupply: "Nearby connection available",
    documents: {
      surveyPlan: true,
      conversionSanad: false,
    },
  },
  {
    id: "stress-004",
    title: "Stress Test Office Space",
    location: "Vasco, Goa",
    city: "Vasco",
    price: "₹65,000/month",
    type: "Office",
    status: "Available",
    image: "/property4.jpg",
    area: "2200 sq.ft",
    bedrooms: 0,
    bathrooms: 2,
    livingRoom: 0,
    balcony: 0,
    gardenArea: 0,
    terraceArea: 1,
    description:
      "Office listing to test business-style fields inside the same detail page.",
    parking: "6 car parks",
    furnishing: "Semi furnished",
    floor: "2nd floor",
    powerBackup: true,
    wifi: true,
    security: "Access control",
    lift: true,
    deposit: "6 months",
  },
  {
    id: "stress-005",
    title: "Stress Test PG Listing",
    location: "Porvorim, Goa",
    city: "Porvorim",
    price: "₹9,500/month",
    type: "PG",
    status: "Available",
    image: "/property5.jpg",
    area: "Shared room",
    bedrooms: 1,
    bathrooms: 1,
    livingRoom: 1,
    balcony: 1,
    gardenArea: 0,
    terraceArea: 0,
    description:
      "PG-style listing. Tests shared-living data and boolean fields.",
    furnishing: "Bed + cupboard",
    petFriendly: false,
    waterSupply: "24/7",
    powerBackup: false,
    wifi: true,
    kitchen: "Shared kitchen",
    deposit: "₹10,000",
    amenities: ["Meals optional", "Laundry nearby"],
  },
];

type Status = {
  stressPropertyCount: number;
  fieldSettingsActive: boolean;
  backupAvailable: boolean;
};

function readStatus(): Status {
  const storedProperties = localStorage.getItem(STRESS_PROPERTIES_KEY);
  const storedFields = localStorage.getItem(FIELD_SETTINGS_KEY);
  const backupFields = localStorage.getItem(FIELD_BACKUP_KEY);

  let count = 0;

  if (storedProperties) {
    try {
      const parsed = JSON.parse(storedProperties);

      if (Array.isArray(parsed)) {
        count = parsed.length;
      }
    } catch {
      count = 0;
    }
  }

  return {
    stressPropertyCount: count,
    fieldSettingsActive: Boolean(storedFields),
    backupAvailable: Boolean(backupFields),
  };
}

export default function AdminStressTestPage() {
  const [status, setStatus] = useState<Status>({
    stressPropertyCount: 0,
    fieldSettingsActive: false,
    backupAvailable: false,
  });

  const activeModuleCount = adminModules.filter(
    (moduleItem) => moduleItem.status === "Active"
  ).length;

  const qualityGateCheckCount = aiListingQualityGate.reduce(
    (total, gate) => total + gate.checks.length,
    0
  );

  const stressQaCards = [
    {
      label: "Admin Modules",
      value: adminModules.length,
      note: `${activeModuleCount} active`,
    },
    {
      label: "Audit Records",
      value: auditLogs.length,
      note: "Mock append-only logs",
    },
    {
      label: "AI Quality Gates",
      value: aiListingQualityGate.length,
      note: `${qualityGateCheckCount} checks`,
    },
    {
      label: "Stress Properties",
      value: stressProperties.length,
      note: "Seedable test listings",
    },
  ];

  useEffect(() => {
    setStatus(readStatus());
  }, []);

  function refreshStatus() {
    setStatus(readStatus());
  }

  function seedStressProperties() {
    localStorage.setItem(
      STRESS_PROPERTIES_KEY,
      JSON.stringify(stressProperties)
    );

    refreshStatus();
    alert("Stress test properties added.");
  }

  function clearStressProperties() {
    localStorage.removeItem(STRESS_PROPERTIES_KEY);

    refreshStatus();
    alert("Stress test properties cleared.");
  }

  function seedStressFieldSettings() {
    const existingBackup = localStorage.getItem(FIELD_BACKUP_KEY);
    const currentFields = localStorage.getItem(FIELD_SETTINGS_KEY);

    if (!existingBackup) {
      localStorage.setItem(
        FIELD_BACKUP_KEY,
        JSON.stringify({
          existed: Boolean(currentFields),
          value: currentFields,
        })
      );
    }

    localStorage.setItem(
      FIELD_SETTINGS_KEY,
      JSON.stringify(stressFieldSettings)
    );

    refreshStatus();
    alert("Stress field settings applied. Existing settings were backed up.");
  }

  function restoreFieldSettings() {
    const backup = localStorage.getItem(FIELD_BACKUP_KEY);

    if (!backup) {
      alert("No field settings backup found.");
      return;
    }

    try {
      const parsed = JSON.parse(backup);

      if (parsed.existed && parsed.value) {
        localStorage.setItem(FIELD_SETTINGS_KEY, parsed.value);
      } else {
        localStorage.removeItem(FIELD_SETTINGS_KEY);
      }

      localStorage.removeItem(FIELD_BACKUP_KEY);

      refreshStatus();
      alert("Original field settings restored.");
    } catch {
      alert("Backup was damaged. Could not restore field settings.");
    }
  }

  function fullCleanStressTest() {
    localStorage.removeItem(STRESS_PROPERTIES_KEY);

    const backup = localStorage.getItem(FIELD_BACKUP_KEY);

    if (backup) {
      try {
        const parsed = JSON.parse(backup);

        if (parsed.existed && parsed.value) {
          localStorage.setItem(FIELD_SETTINGS_KEY, parsed.value);
        } else {
          localStorage.removeItem(FIELD_SETTINGS_KEY);
        }

        localStorage.removeItem(FIELD_BACKUP_KEY);
      } catch {
        localStorage.removeItem(FIELD_BACKUP_KEY);
      }
    }

    refreshStatus();
    alert("Stress test cleaned up.");
  }

  return (
    <main className="min-h-screen bg-slate-100 px-6 py-28">
      <section className="mx-auto max-w-6xl">
        <div className="mb-8">
          <Link
            href="/admin"
            className="mb-3 inline-block text-sm font-semibold text-slate-600 hover:text-slate-950"
          >
            â† Back to Admin
          </Link>

          <h1 className="text-3xl font-bold text-slate-900">
            StayFinder Stress Test
          </h1>

          <p className="mt-2 max-w-3xl text-slate-600">
            This page creates test listings and test field settings to check the
            property detail page, hidden fields, custom fields, boolean values,
            empty values, arrays, and object values.
          </p>
        </div>

        <div className="grid gap-6 lg:grid-cols-[1fr_1fr]">
          <section className="rounded-2xl bg-white p-5 shadow">
            <h2 className="text-xl font-bold text-slate-900">Controls</h2>

            <div className="mt-5 space-y-3">
              <button
                onClick={seedStressProperties}
                className="w-full rounded-xl bg-green-600 px-5 py-3 font-bold text-white hover:bg-green-700"
              >
                1. Add Stress Test Properties
              </button>

              <button
                onClick={seedStressFieldSettings}
                className="w-full rounded-xl bg-blue-600 px-5 py-3 font-bold text-white hover:bg-blue-700"
              >
                2. Apply Stress Field Settings
              </button>

              <button
                onClick={restoreFieldSettings}
                className="w-full rounded-xl bg-amber-500 px-5 py-3 font-bold text-white hover:bg-amber-600"
              >
                Restore Original Field Settings
              </button>

              <button
                onClick={clearStressProperties}
                className="w-full rounded-xl bg-red-600 px-5 py-3 font-bold text-white hover:bg-red-700"
              >
                Clear Stress Test Properties
              </button>

              <button
                onClick={fullCleanStressTest}
                className="w-full rounded-xl border border-slate-300 bg-white px-5 py-3 font-bold text-slate-800 hover:bg-slate-50"
              >
                Full Clean Stress Test
              </button>
            </div>
          </section>

          <section className="rounded-2xl bg-white p-5 shadow">
            <h2 className="text-xl font-bold text-slate-900">Current Status</h2>

            <div className="mt-5 space-y-3">
              <div className="rounded-xl bg-slate-100 p-4">
                <p className="text-sm text-slate-500">
                  Stress test properties
                </p>
                <p className="text-2xl font-bold text-slate-900">
                  {status.stressPropertyCount}
                </p>
              </div>

              <div className="rounded-xl bg-slate-100 p-4">
                <p className="text-sm text-slate-500">Field settings active</p>
                <p className="text-2xl font-bold text-slate-900">
                  {status.fieldSettingsActive ? "Yes" : "No"}
                </p>
              </div>

              <div className="rounded-xl bg-slate-100 p-4">
                <p className="text-sm text-slate-500">Backup available</p>
                <p className="text-2xl font-bold text-slate-900">
                  {status.backupAvailable ? "Yes" : "No"}
                </p>
              </div>

              <button
                onClick={refreshStatus}
                className="w-full rounded-xl bg-slate-900 px-5 py-3 font-bold text-white hover:bg-slate-800"
              >
                Refresh Status
              </button>
            </div>
          </section>
        </div>

        <section className="mt-6 rounded-2xl bg-white p-5 shadow">
          <h2 className="text-xl font-bold text-slate-900">
            Open Stress Test Detail Pages
          </h2>

          <p className="mt-2 text-slate-600">
            After adding stress properties, open these links and check the detail
            page behavior.
          </p>

          <div className="mt-5 grid gap-4 md:grid-cols-2">
            {stressProperties.map((property) => (
              <Link
                key={property.id}
                href={`/property/${property.id}`}
                className="rounded-xl border border-slate-200 bg-slate-50 p-4 hover:border-slate-900"
              >
                <p className="font-bold text-slate-900">{property.title}</p>
                <p className="mt-1 text-sm text-slate-600">
                  /property/{property.id}
                </p>
              </Link>
            ))}
          </div>
        </section>

        <section className="mt-6 rounded-2xl bg-white p-5 shadow">
          <h2 className="text-xl font-bold text-slate-900">
            Expected Results
          </h2>

          <div className="mt-4 space-y-2 text-slate-700">
            <p>âœ… Stress properties should open at /property/stress-001 etc.</p>
            <p>âœ… Balcony should be hidden because stress settings hide it.</p>
            <p>âœ… Status should be hidden because stress settings hide it.</p>
            <p>âœ… Garden should show with ðŸŒ¹.</p>
            <p>âœ… Custom fields should appear under More Details.</p>
            <p>âœ… False boolean fields should show as No.</p>
            <p>âœ… Empty values should show as Not specified or stay hidden.</p>
            <p>âœ… Owner Note should not appear because it is hidden.</p>
          </div>
        </section>
      </section>
    </main>
  );
}

"use client";

import Link from "next/link";
import { useEffect, useMemo, useRef, useState } from "react";
import PublicAIShell from "@/components/PublicAIShell";
import MobileListingJourneyTab from "@/components/journey/MobileListingJourneyTab";

type ListingDimension =
  | "Property"
  | "Build Project"
  | "Hotel"
  | "B&B"
  | "PG / Hostel"
  | "Service";

type VerificationStatus =
  | "Draft"
  | "Missing Required Info"
  | "Human Verification Pending";

type IconName =
  | "home"
  | "build"
  | "building"
  | "bed"
  | "service"
  | "map"
  | "tag"
  | "grid"
  | "image"
  | "text"
  | "shield"
  | "phone"
  | "check"
  | "auction";

type Option = {
  label: string;
  description: string;
  icon: IconName;
};

type IntakeListing = {
  id: string;
  createdAt: string;
  dimension: ListingDimension;
  city: string;
  purpose: string;
  subcategory: string;
  title: string;
  location: string;
  address: string;
  pinCode: string;
  googlePin: string;
  type: string;
  status: string;
  legalStatus: string;
  price: string;
  priceUnit: string;
  projectBudget: string;
  constructionType: string;
  projectStartDate: string;
  targetCompletionDate: string;
  landStatus: string;
  contactName: string;
  contactPhone: string;
  contactRole: string;
  description: string;
  localContext: string;
  legalNote: string;
  images: string[];
  counts: Record<string, number>;
  features: Record<string, boolean>;
  needsHumanAgentHelp: boolean;
  auctionRequested: boolean;
  verificationStatus: VerificationStatus;
  missingFields: string[];
};

const UNIVERSAL_LISTINGS_KEY = "stayfinder_universal_intake_listings";
const SUPPORT_TICKETS_KEY = "stayfinder_support_tickets";

const dimensions: Option[] = [
  {
    label: "Property",
    description: "Rent, sale, lease, flats, villas, land, commercial.",
    icon: "home",
  },
  {
    label: "Build Project",
    description: "Build a house, property, commercial space, or renovation.",
    icon: "build",
  },
  {
    label: "Hotel",
    description: "Hotels, lodges, resorts, room inventory.",
    icon: "building",
  },
  {
    label: "B&B",
    description: "Homestays, guest houses, holiday stays.",
    icon: "bed",
  },
  {
    label: "PG / Hostel",
    description: "PGs, hostels, student stays, co-living.",
    icon: "bed",
  },
  {
    label: "Service",
    description: "Repairs, travel, legal, rental, property support.",
    icon: "service",
  },
];

const purposeOptions: Record<ListingDimension, Option[]> = {
  Property: [
    { label: "Rent", description: "Monthly rental listing.", icon: "home" },
    { label: "Sale", description: "Property available for sale.", icon: "tag" },
    { label: "Lease", description: "Long-term lease listing.", icon: "shield" },
    { label: "Short Stay", description: "Short stay or vacation use.", icon: "bed" },
  ],
  "Build Project": [
    { label: "Build Home", description: "House, villa, bungalow, farmhouse.", icon: "build" },
    { label: "Commercial Build", description: "Shop, office, warehouse, business space.", icon: "building" },
    { label: "Renovation", description: "Repair, extension, remodeling, interiors.", icon: "service" },
    { label: "Land Development", description: "Plot preparation, boundary, services.", icon: "map" },
  ],
  Hotel: [
    { label: "Rooms", description: "Room booking inventory.", icon: "bed" },
    { label: "Seasonal Stay", description: "Holiday or seasonal availability.", icon: "building" },
    { label: "Corporate Stay", description: "Business guest availability.", icon: "shield" },
  ],
  "B&B": [
    { label: "Homestay", description: "Hosted stay with local context.", icon: "home" },
    { label: "Guest Stay", description: "Guest house or B&B rooms.", icon: "bed" },
    { label: "Holiday Stay", description: "Vacation-focused stay.", icon: "building" },
  ],
  "PG / Hostel": [
    { label: "Student Stay", description: "Student PG or hostel.", icon: "bed" },
    { label: "Working Professional", description: "PG for working adults.", icon: "building" },
    { label: "Co-living", description: "Managed shared living.", icon: "home" },
  ],
  Service: [
    { label: "Offer Service", description: "List a business service.", icon: "service" },
    { label: "Emergency Service", description: "Urgent support service.", icon: "shield" },
    { label: "Scheduled Service", description: "Appointment-based service.", icon: "check" },
  ],
};

const subcategoryOptions: Record<ListingDimension, Option[]> = {
  Property: [
    { label: "Residential", description: "Flat, villa, house, studio.", icon: "home" },
    { label: "Commercial", description: "Office, shop, showroom, warehouse.", icon: "building" },
    { label: "Land / Plot", description: "Residential, commercial, farm, industrial plot.", icon: "map" },
    { label: "Agricultural", description: "Farm land or agricultural property.", icon: "map" },
  ],
  "Build Project": [
    { label: "Independent House", description: "Single home construction.", icon: "home" },
    { label: "Villa / Bungalow", description: "Premium home build.", icon: "home" },
    { label: "Commercial Space", description: "Shop, office, warehouse construction.", icon: "building" },
    { label: "Renovation / Extension", description: "Upgrade or expand an existing property.", icon: "service" },
    { label: "Farmhouse / Land Build", description: "Construction on plot or farm land.", icon: "map" },
  ],
  Hotel: [
    { label: "Budget Hotel", description: "Affordable hotel inventory.", icon: "building" },
    { label: "Boutique Hotel", description: "Curated stay experience.", icon: "building" },
    { label: "Resort", description: "Resort or vacation property.", icon: "bed" },
    { label: "Lodge", description: "Basic stay or travel lodge.", icon: "home" },
  ],
  "B&B": [
    { label: "Homestay", description: "Owner/host-connected stay.", icon: "home" },
    { label: "Guest House", description: "Guest rooms and shared spaces.", icon: "bed" },
    { label: "Holiday Home", description: "Private holiday stay.", icon: "building" },
  ],
  "PG / Hostel": [
    { label: "Girls PG", description: "Women-only PG or hostel.", icon: "bed" },
    { label: "Boys PG", description: "Men-only PG or hostel.", icon: "bed" },
    { label: "Co-living", description: "Managed shared living.", icon: "home" },
    { label: "Student Hostel", description: "Student-focused accommodation.", icon: "building" },
  ],
  Service: [
    { label: "Home Maintenance", description: "Repairs, plumbing, electrical, cleaning.", icon: "service" },
    { label: "Property Management", description: "Owner support, visits, tenants.", icon: "shield" },
    { label: "Travel / Taxi", description: "Transport and travel assistance.", icon: "map" },
    { label: "Furniture / Rental", description: "Furniture, appliances, setup services.", icon: "building" },
    { label: "Legal / Documentation", description: "Property paperwork and compliance.", icon: "shield" },
  ],
};

const typeOptions: Record<ListingDimension, string[]> = {
  Property: [
    "Apartment / Flat",
    "Villa",
    "Independent House",
    "Bungalow",
    "Studio",
    "Office",
    "Shop",
    "Showroom",
    "Warehouse",
    "Plot",
    "Farm Land",
  ],
  "Build Project": [
    "New Construction",
    "Renovation",
    "Interior + Build",
    "Turnkey Project",
    "Boundary Wall",
    "Farmhouse Build",
    "Commercial Construction",
  ],
  Hotel: ["Budget Hotel", "Business Hotel", "Boutique Hotel", "Resort", "Lodge"],
  "B&B": ["Homestay", "Guest House", "Private Room", "Holiday Home"],
  "PG / Hostel": [
    "Girls PG",
    "Boys PG",
    "Co-living",
    "Student Hostel",
    "Working Professionals PG",
  ],
  Service: [
    "Plumbing",
    "Electrical",
    "Cleaning",
    "Appliance Repair",
    "Property Management",
    "Legal Help",
    "Taxi / Travel",
    "Furniture Rental",
  ],
};

const statusOptions: Record<ListingDimension, string[]> = {
  Property: [
    "Ready to move",
    "Under construction",
    "Furnished",
    "Semi-furnished",
    "Unfurnished",
    "Resale",
    "Newly built",
  ],
  "Build Project": [
    "Planning",
    "Land identified",
    "Design needed",
    "Permissions needed",
    "Ready to start",
    "Under construction",
  ],
  Hotel: ["Active", "Seasonal", "Limited inventory", "Under renovation"],
  "B&B": ["Active", "Seasonal", "Host available", "Limited availability"],
  "PG / Hostel": ["Active", "Beds available", "Full currently", "Available soon"],
  Service: ["Active", "Appointment based", "Emergency available", "Available on request"],
};

const priceUnits: Record<ListingDimension, string[]> = {
  Property: ["Total price", "Monthly rent", "Per night", "Per sq.ft", "Starting from"],
  "Build Project": ["Total budget", "Estimated budget", "Per sq.ft", "Phase-wise", "Starting from"],
  Hotel: ["Per night", "Per room", "Starting from", "Seasonal rate"],
  "B&B": ["Per night", "Per guest", "Per room", "Weekly", "Monthly"],
  "PG / Hostel": ["Per bed", "Per room", "Monthly", "Security deposit"],
  Service: ["Per visit", "Starting from", "Inspection charge", "Package price", "Hourly"],
};

const spatialFields: Record<ListingDimension, string[]> = {
  Property: [
    "Bedrooms",
    "Bathrooms",
    "Kitchen",
    "Living Room",
    "Balcony",
    "Garden",
    "Terrace",
    "Parking",
    "Floors",
    "Store Room",
  ],
  "Build Project": [
    "Bedrooms",
    "Bathrooms",
    "Floors",
    "Kitchen",
    "Parking",
    "Garden",
    "Terrace",
    "Units",
    "Rooms",
    "Work Zones",
  ],
  Hotel: [
    "Total Rooms",
    "Available Rooms",
    "Beds",
    "Attached Bathrooms",
    "Common Bathrooms",
    "AC Rooms",
    "Parking",
    "Dining Capacity",
  ],
  "B&B": [
    "Rooms",
    "Beds",
    "Bathrooms",
    "Shared Spaces",
    "Kitchen Access",
    "Parking",
    "Outdoor Area",
  ],
  "PG / Hostel": [
    "Beds",
    "Rooms",
    "Attached Bathrooms",
    "Common Bathrooms",
    "Study Area",
    "Parking",
    "Floors",
  ],
  Service: [
    "Team Size",
    "Service Radius",
    "Daily Capacity",
    "Vehicles",
    "Emergency Teams",
    "Support Areas",
  ],
};

const featureFields: Record<ListingDimension, string[]> = {
  Property: [
    "Parking",
    "Lift",
    "Power Backup",
    "Security",
    "CCTV",
    "Water Supply",
    "Wi-Fi",
    "Pet Friendly",
    "Kids Friendly",
    "Wheelchair Access",
    "AC",
    "Near School",
    "Near Hospital",
    "Public Transport",
  ],
  "Build Project": [
    "Architect Needed",
    "Contractor Needed",
    "Interior Needed",
    "Material Supply Needed",
    "Legal Permission Help",
    "Vastu Preference",
    "Eco Friendly",
    "Solar Ready",
    "Rainwater Harvesting",
    "Wheelchair Access",
    "Smart Home",
    "Project Management Needed",
  ],
  Hotel: [
    "Wi-Fi",
    "AC",
    "TV",
    "Housekeeping",
    "Laundry",
    "Meals",
    "Parking",
    "Hot Water",
    "CCTV",
    "Reception",
    "Family Friendly",
    "Pet Friendly",
  ],
  "B&B": [
    "Breakfast",
    "Wi-Fi",
    "Kitchen Access",
    "Private Room",
    "Shared Space",
    "Housekeeping",
    "Parking",
    "Pet Friendly",
    "Family Friendly",
    "Host On Property",
  ],
  "PG / Hostel": [
    "Wi-Fi",
    "Meals",
    "Laundry",
    "Housekeeping",
    "Warden",
    "CCTV",
    "Power Backup",
    "Hot Water",
    "Students Allowed",
    "Professionals Allowed",
    "Women Only",
    "Men Only",
  ],
  Service: [
    "24/7 Support",
    "Emergency Response",
    "Certified Staff",
    "GST Billing",
    "Home Visit",
    "Warranty",
    "Same Day Service",
    "Digital Payments",
    "On-call Consultation",
  ],
};

const mandatoryLabels = [
  "Agreement accepted",
  "City",
  "Listing type",
  "Purpose",
  "Subcategory",
  "Title",
  "Location",
  "Type",
  "Status",
  "Legal status",
  "Price",
  "Required count",
  "Google pin or help flag",
  "Minimum 2 images",
  "Contact name",
  "Contact phone",
];

const slabSteps = [
  { short: "Agreement", title: "Human Verification Agreement" },
  { short: "Type", title: "City and Listing Type" },
  { short: "Category", title: "Purpose and Subcategory" },
  { short: "Vital", title: "Vital Information" },
  { short: "Project", title: "Project / Category Details" },
  { short: "Space", title: "Spatial or Operational Counters" },
  { short: "Features", title: "Feature Switchboard" },
  { short: "Media", title: "Media and Visuals" },
  { short: "Context", title: "Description and Context" },
  { short: "Legal", title: "Legal and Local Formalities" },
  { short: "Contact", title: "Contact and Assistance" },
  { short: "Review", title: "Review and Verification" },
] as const;

function makeId(prefix: string) {
  return `${prefix}-${Date.now()}-${Math.random().toString(16).slice(2)}`;
}

function inputClass(extra = "") {
  return `w-full rounded-[1.35rem] border border-white/70 bg-white/75 px-4 py-3 text-sm font-semibold text-slate-950 outline-none transition placeholder:text-slate-400 focus:border-emerald-400 dark:border-white/10 dark:bg-slate-950/60 dark:text-white ${extra}`;
}

function labelClass() {
  return "mb-1.5 block text-xs font-black uppercase tracking-[0.14em] text-slate-500 dark:text-slate-400";
}

function readArray<T>(key: string): T[] {
  try {
    const raw = window.localStorage.getItem(key);
    const parsed = raw ? JSON.parse(raw) : [];
    return Array.isArray(parsed) ? parsed : [];
  } catch {
    return [];
  }
}

function writeArray<T>(key: string, value: T[]) {
  window.localStorage.setItem(key, JSON.stringify(value));
}

function LineIcon({ name, className = "h-6 w-6" }: { name: IconName; className?: string }) {
  const common = {
    stroke: "currentColor",
    strokeWidth: 1.8,
    fill: "none",
    strokeLinecap: "round" as const,
    strokeLinejoin: "round" as const,
  };

  return (
    <svg viewBox="0 0 24 24" className={className} aria-hidden="true">
      {name === "home" && (
        <>
          <path {...common} d="M3 11.5 12 4l9 7.5" />
          <path {...common} d="M5.5 10.5V20h13v-9.5" />
          <path {...common} d="M9.5 20v-5h5v5" />
        </>
      )}
      {name === "build" && (
        <>
          <path {...common} d="M4 20h16" />
          <path {...common} d="M6 20V9l6-5 6 5v11" />
          <path {...common} d="M9 20v-6h6v6" />
          <path {...common} d="m16 4 4 4" />
        </>
      )}
      {name === "building" && (
        <>
          <path {...common} d="M5 21V4h10v17" />
          <path {...common} d="M15 9h4v12" />
          <path {...common} d="M8 8h3M8 12h3M8 16h3" />
        </>
      )}
      {name === "bed" && (
        <>
          <path {...common} d="M4 12V6" />
          <path {...common} d="M20 18v-5a3 3 0 0 0-3-3H4v8" />
          <path {...common} d="M4 14h16" />
          <path {...common} d="M8 10V8h4v2" />
        </>
      )}
      {name === "service" && (
        <>
          <path {...common} d="M14 7 7 14" />
          <path {...common} d="M5 19l4-1 10-10-3-3L6 15l-1 4Z" />
          <path {...common} d="M15 5l3 3" />
        </>
      )}
      {name === "map" && (
        <>
          <path {...common} d="M9 18 3 21V6l6-3 6 3 6-3v15l-6 3-6-3Z" />
          <path {...common} d="M9 3v15M15 6v15" />
        </>
      )}
      {name === "tag" && (
        <>
          <path {...common} d="M4 12V5h7l9 9-7 7-9-9Z" />
          <path {...common} d="M8 8h.01" />
        </>
      )}
      {name === "grid" && (
        <path {...common} d="M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h6v6h-6z" />
      )}
      {name === "image" && (
        <>
          <path {...common} d="M4 5h16v14H4z" />
          <path {...common} d="m4 16 5-5 4 4 2-2 5 5" />
          <circle {...common} cx="15.5" cy="8.5" r="1.2" />
        </>
      )}
      {name === "text" && <path {...common} d="M5 6h14M5 11h14M5 16h9" />}
      {name === "shield" && (
        <>
          <path {...common} d="M12 22s7-3.5 7-10V5l-7-3-7 3v7c0 6.5 7 10 7 10Z" />
          <path {...common} d="m9.5 12 1.8 1.8 3.7-4" />
        </>
      )}
      {name === "phone" && (
        <>
          <path {...common} d="M7 4h10v16H7z" />
          <path {...common} d="M11 17h2" />
        </>
      )}
      {name === "check" && (
        <>
          <circle {...common} cx="12" cy="12" r="9" />
          <path {...common} d="m8.5 12 2.5 2.5 4.8-5" />
        </>
      )}
      {name === "auction" && (
        <>
          <path {...common} d="M14 4 6 12M16 6l-8 8" />
          <path {...common} d="m5 13 6 6" />
          <path {...common} d="M13 5l6 6" />
          <path {...common} d="M3 21h10" />
        </>
      )}
    </svg>
  );
}

function CrystalSlab({
  active,
  side,
  children,
}: {
  active: boolean;
  side: "left" | "right" | "center";
  children: React.ReactNode;
}) {
  const positionClass = active
    ? "relative z-20 translate-x-0 opacity-100 scale-100"
    : side === "left"
      ? "pointer-events-none absolute inset-0 -translate-x-[112%] opacity-0 scale-[0.94] z-0"
      : "pointer-events-none absolute inset-0 translate-x-[112%] opacity-0 scale-[0.94] z-0";

  // FORM JOURNEY SHELL V1:
  // Stable app-window height, like chatbot shell behavior, but for form journey.
  const frameHeight = "min(100%, clamp(27rem, calc(100svh - 12.75rem), 42rem))";

  return (
    <section
      className={`transition-all duration-500 ease-out ${positionClass}`}
      aria-hidden={!active}
      style={active ? { height: frameHeight, maxHeight: "100%" } : undefined}
    >
      <div className="relative flex h-full w-full items-end justify-center overflow-visible px-0 py-1 sm:px-2 md:px-6 lg:px-10 lg:py-2">
        {active && (
          <>
            <div
              className="pointer-events-none absolute left-2 top-[13%] hidden h-[74%] w-[22%] -rotate-3 rounded-[2.35rem] opacity-80 md:block"
              style={{
                background: "linear-gradient(135deg, rgba(16,185,129,0.30), rgba(14,165,233,0.17))",
                border: "1px solid rgba(16,185,129,0.36)",
                boxShadow: "0 20px 55px rgba(15,23,42,0.14)",
              }}
            />
            <div
              className="pointer-events-none absolute right-2 top-[13%] hidden h-[74%] w-[22%] rotate-3 rounded-[2.35rem] opacity-80 md:block"
              style={{
                background: "linear-gradient(135deg, rgba(14,165,233,0.26), rgba(168,85,247,0.20))",
                border: "1px solid rgba(14,165,233,0.34)",
                boxShadow: "0 20px 55px rgba(15,23,42,0.14)",
              }}
            />
          </>
        )}

        <div
          className="relative z-10 mx-auto flex h-full w-full max-w-5xl flex-col overflow-hidden rounded-[2.35rem]"
          style={{
            background: "linear-gradient(135deg, rgba(16,185,129,0.38), rgba(14,165,233,0.30) 48%, rgba(168,85,247,0.24))",
            border: "2px solid rgba(16,185,129,0.52)",
            borderRadius: "2.35rem",
            boxShadow: "0 30px 95px rgba(15,23,42,0.24), inset 0 1px 0 rgba(255,255,255,0.68)",
          }}
        >
          <div
            className="pointer-events-none absolute -left-20 -top-20 h-72 w-72 rounded-full"
            style={{ background: "rgba(16,185,129,0.40)", filter: "blur(44px)" }}
          />
          <div
            className="pointer-events-none absolute -right-24 top-20 h-72 w-72 rounded-full"
            style={{ background: "rgba(14,165,233,0.36)", filter: "blur(46px)" }}
          />
          <div
            className="pointer-events-none absolute bottom-[-6rem] left-1/3 h-72 w-72 rounded-full"
            style={{ background: "rgba(168,85,247,0.30)", filter: "blur(52px)" }}
          />

          <div className="relative h-full overflow-y-auto p-1 sm:p-2 md:p-4 lg:p-5">
            <div
              className="min-h-full rounded-[2.35rem] p-2 sm:p-3 md:p-5 lg:p-6"
              style={{
                background: "rgba(255,255,255,0.88)",
                border: "1px solid rgba(255,255,255,0.92)",
                borderRadius: "2.35rem",
                boxShadow: "0 18px 55px rgba(15,23,42,0.14), inset 0 1px 0 rgba(255,255,255,0.96)",
              }}
            >
              {children}
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
function OptionButton({
  option,
  selected,
  onClick,
  disabled,
}: {
  option: Option;
  selected: boolean;
  onClick: () => void;
  disabled?: boolean;
}) {
  return (
    <button
      type="button"
      disabled={disabled}
      onClick={onClick}
      className={`rounded-[2.35rem] border p-4 text-left transition ${
        selected
          ? "border-slate-950 bg-slate-950 text-white shadow-xl dark:border-white dark:bg-white dark:text-slate-950"
          : "border-white/70 bg-white/[0.58] text-slate-950 hover:-translate-y-0.5 hover:bg-white/[0.85] hover:shadow-lg dark:border-white/10 dark:bg-white/5 dark:text-white dark:hover:bg-white/10"
      } ${disabled ? "cursor-not-allowed opacity-45" : ""}`}
    >
      <div className="flex items-start gap-3">
        <span
          className={`grid h-11 w-11 shrink-0 place-items-center rounded-[1.35rem] ${
            selected
              ? "bg-white/15 text-current dark:bg-slate-950/10"
              : "bg-slate-950 text-white dark:bg-white dark:text-slate-950"
          }`}
        >
          <LineIcon name={option.icon} />
        </span>

        <span>
          <span className="block text-sm font-black">{option.label}</span>
          <span
            className={`mt-1 block text-xs font-semibold leading-5 ${
              selected ? "text-white/75 dark:text-slate-700" : "text-slate-500 dark:text-slate-400"
            }`}
          >
            {option.description}
          </span>
        </span>
      </div>
    </button>
  );
}

function CounterButton({
  label,
  value,
  onChange,
}: {
  label: string;
  value: number;
  onChange: (nextValue: number) => void;
}) {
  return (
    <div className="rounded-[2.35rem] border border-white/70 bg-white/[0.55] p-4 shadow-sm dark:border-white/10 dark:bg-white/5">
      <div className="flex items-start justify-between gap-3">
        <div className="relative grid h-14 w-14 place-items-center rounded-[1.35rem] bg-slate-950 text-white dark:bg-white dark:text-slate-950">
          <LineIcon name="grid" />
          {value > 0 && (
            <span className="absolute -right-1 -top-1 grid h-6 min-w-6 place-items-center rounded-full bg-emerald-500 px-1.5 text-[10px] font-black text-white shadow-lg">
              {value}
            </span>
          )}
        </div>

        <div className="flex gap-1">
          <button
            type="button"
            onClick={() => onChange(Math.max(0, value - 1))}
            className="grid h-8 w-8 place-items-center rounded-full bg-white/80 text-lg font-black text-slate-700 transition hover:bg-white dark:bg-white/10 dark:text-white"
          >
            -
          </button>

          <button
            type="button"
            onClick={() => onChange(value + 1)}
            className="grid h-8 w-8 place-items-center rounded-full bg-emerald-600 text-lg font-black text-white transition hover:bg-emerald-700"
          >
            +
          </button>
        </div>
      </div>

      <p className="mt-3 text-sm font-black text-slate-950 dark:text-white">{label}</p>
    </div>
  );
}
function SwitchPill({
  label,
  checked,
  onChange,
}: {
  label: string;
  checked: boolean;
  onChange: (nextValue: boolean) => void;
}) {
  return (
    <button
      type="button"
      onClick={() => onChange(!checked)}
      className={`flex items-center justify-between gap-3 rounded-[1.35rem] border px-4 py-3 text-left transition ${
        checked
          ? "border-emerald-300 bg-emerald-50/85 text-emerald-900 dark:border-emerald-400/20 dark:bg-emerald-400/10 dark:text-emerald-100"
          : "border-white/70 bg-white/[0.55] text-slate-700 hover:bg-white/80 dark:border-white/10 dark:bg-white/5 dark:text-slate-300"
      }`}
    >
      <span className="text-sm font-black">{label}</span>
      <span
        className={`relative h-6 w-11 rounded-full transition ${
          checked ? "bg-emerald-500" : "bg-slate-300 dark:bg-white/20"
        }`}
      >
        <span
          className={`absolute top-1 h-4 w-4 rounded-full bg-white transition ${
            checked ? "left-6" : "left-1"
          }`}
        />
      </span>
    </button>
  );
}

export default function ListPropertyPage() {
  const [activeStep, setActiveStep] = useState(0);
  const stagePillRefs = useRef<Array<HTMLElement | null>>([]);
  const [agreementAccepted, setAgreementAccepted] = useState(false);
  const [showAgreementDetails, setShowAgreementDetails] = useState(false);

  const [city, setCity] = useState("");
  const [dimension, setDimension] = useState<ListingDimension>("Property");
  const [purpose, setPurpose] = useState("");
  const [subcategory, setSubcategory] = useState("");

  const [title, setTitle] = useState("");
  const [location, setLocation] = useState("");
  const [address, setAddress] = useState("");
  const [pinCode, setPinCode] = useState("");
  const [googlePin, setGooglePin] = useState("");
  const [googlePinNeedsHelp, setGooglePinNeedsHelp] = useState(false);
  const [type, setType] = useState("");
  const [status, setStatus] = useState("");
  const [legalStatus, setLegalStatus] = useState("");
  const [price, setPrice] = useState("");
  const [priceUnit, setPriceUnit] = useState("");

  const [projectBudget, setProjectBudget] = useState("");
  const [constructionType, setConstructionType] = useState("");
  const [projectStartDate, setProjectStartDate] = useState("");
  const [targetCompletionDate, setTargetCompletionDate] = useState("");
  const [landStatus, setLandStatus] = useState("");

  const [counts, setCounts] = useState<Record<string, number>>({});
  const [features, setFeatures] = useState<Record<string, boolean>>({});

  const [coverImage, setCoverImage] = useState("");
  const [secondImage, setSecondImage] = useState("");
  const [description, setDescription] = useState("");
  const [localContext, setLocalContext] = useState("");
  const [legalNote, setLegalNote] = useState("");

  const [contactName, setContactName] = useState("");
  const [contactPhone, setContactPhone] = useState("");
  const [contactRole, setContactRole] = useState("Owner");
  const [needsHumanAgentHelp, setNeedsHumanAgentHelp] = useState(false);
  const [auctionRequested, setAuctionRequested] = useState(false);

  const [verificationStatus, setVerificationStatus] =
    useState<VerificationStatus>("Draft");
  const [missingFields, setMissingFields] = useState<string[]>([]);
  const [submittedId, setSubmittedId] = useState("");
  const [supportTicketMessage, setSupportTicketMessage] = useState("");

  const currentPurposeOptions = purposeOptions[dimension];
  const currentSubcategoryOptions = subcategoryOptions[dimension];
  const currentTypeOptions = typeOptions[dimension];
  const currentStatusOptions = statusOptions[dimension];
  const currentPriceUnits = priceUnits[dimension];
  const currentSpatialFields = spatialFields[dimension];
  const currentFeatureFields = featureFields[dimension];

  const imageCount = [coverImage, secondImage].filter((item) => item.trim()).length;
  const requiredCountLabel = dimension === "Property" || dimension === "Build Project"
    ? "Bedrooms"
    : currentSpatialFields[0];
  const requiredCountValue = counts[requiredCountLabel] || 0;

  const missingRequiredFields = useMemo(() => {
    const missing: string[] = [];

    if (!agreementAccepted) missing.push("Agreement accepted");
    if (!city.trim()) missing.push("City");
    if (!dimension) missing.push("Listing type");
    if (!purpose.trim()) missing.push("Purpose");
    if (!subcategory.trim()) missing.push("Subcategory");
    if (!title.trim()) missing.push("Title");
    if (!location.trim()) missing.push("Location / locality");
    if (!type.trim()) missing.push("Type");
    if (!status.trim()) missing.push("Status");
    if (!legalStatus.trim()) missing.push("Legal status");
    if (!price.trim()) missing.push("Price");
    if (requiredCountValue <= 0) missing.push(requiredCountLabel);
    if (!googlePin.trim() && !googlePinNeedsHelp) missing.push("Google pin or location-help flag");
    if (imageCount < 2) missing.push("Minimum 2 images");
    if (!contactName.trim()) missing.push("Contact name");
    if (!contactPhone.trim()) missing.push("Contact phone / WhatsApp");

    return missing;
  }, [
    agreementAccepted,
    city,
    dimension,
    purpose,
    subcategory,
    title,
    location,
    type,
    status,
    legalStatus,
    price,
    requiredCountLabel,
    requiredCountValue,
    googlePin,
    googlePinNeedsHelp,
    imageCount,
    contactName,
    contactPhone,
  ]);

  const stageChecks = [
    agreementAccepted,
    Boolean(city && dimension),
    Boolean(purpose && subcategory),
    Boolean(title && location && type && status && price),
    Boolean(projectBudget || dimension !== "Build Project"),
    requiredCountValue > 0,
    Object.values(features).some(Boolean),
    imageCount >= 2,
    Boolean(description || localContext),
    Boolean(legalStatus || legalNote),
    Boolean(contactName && contactPhone),
    verificationStatus !== "Draft",
  ];

  const progressPercent = Math.round(
    (stageChecks.filter(Boolean).length / stageChecks.length) * 100
  );

  function updateCount(label: string, value: number) {
    setCounts((current) => ({ ...current, [label]: value }));
  }

  function updateFeature(label: string, value: boolean) {
    setFeatures((current) => ({ ...current, [label]: value }));
  }

  function handleDimensionChange(nextDimension: ListingDimension) {
    setDimension(nextDimension);
    setPurpose("");
    setSubcategory("");
    setType("");
    setStatus("");
    setPriceUnit("");
    setCounts({});
    setFeatures({});
  }
useEffect(() => {
    stagePillRefs.current[activeStep]?.scrollIntoView({
      behavior: "smooth",
      block: "nearest",
      inline: "center",
    });
  }, [activeStep]);
  function goToStep(index: number) {
    setActiveStep(Math.max(0, Math.min(slabSteps.length - 1, index)));
  }


  function goToNextStepSoon(delay = 180) {
    window.setTimeout(() => {
      goToStep(activeStep + 1);
    }, delay);
  }
  function createListingRecord(statusValue: VerificationStatus, missing: string[]) {
    const id = submittedId || makeId("listing");

    const record: IntakeListing = {
      id,
      createdAt: new Date().toISOString(),
      dimension,
      city,
      purpose,
      subcategory,
      title,
      location,
      address,
      pinCode,
      googlePin,
      type,
      status,
      legalStatus,
      price,
      priceUnit,
      projectBudget,
      constructionType,
      projectStartDate,
      targetCompletionDate,
      landStatus,
      contactName,
      contactPhone,
      contactRole,
      description,
      localContext,
      legalNote,
      images: [coverImage, secondImage].filter(Boolean),
      counts,
      features,
      needsHumanAgentHelp,
      auctionRequested,
      verificationStatus: statusValue,
      missingFields: missing,
    };

    const previousListings = readArray<IntakeListing>(UNIVERSAL_LISTINGS_KEY);
    const nextListings = [record, ...previousListings.filter((item) => item.id !== id)];

    writeArray(UNIVERSAL_LISTINGS_KEY, nextListings);
    setSubmittedId(id);

    return record;
  }

  function saveDraft() {
    const record = createListingRecord("Draft", missingRequiredFields);
    setVerificationStatus("Draft");
    setMissingFields(missingRequiredFields);
    setSupportTicketMessage(`Draft saved: ${record.id}`);
  }

  function submitForVerification() {
    const missing = missingRequiredFields;
    const nextStatus: VerificationStatus =
      missing.length > 0 ? "Missing Required Info" : "Human Verification Pending";

    createListingRecord(nextStatus, missing);
    setVerificationStatus(nextStatus);
    setMissingFields(missing);
    setSupportTicketMessage("");
    goToStep(slabSteps.length - 1);
  }

  function createSupportTicket() {
    const ticket = {
      id: makeId("support"),
      listingId: submittedId || "not-submitted-yet",
      createdAt: new Date().toISOString(),
      status: "Open",
      reason: "Listing intake / verification help requested",
      dimension,
      title,
      contactName,
      contactPhone,
      missingFields,
    };

    const previousTickets = readArray<typeof ticket>(SUPPORT_TICKETS_KEY);
    writeArray(SUPPORT_TICKETS_KEY, [ticket, ...previousTickets]);

    setSupportTicketMessage("Support ticket created. Admin/HumanAgent follow-up can be connected later.");
  }

  return (
    <>
            <PublicAIShell
        placeholder="Ask for listing help, legal guidance, media standards, or HumanAgent support..."
        compactLabel="SF"
        defaultOpen
        listingJourney={<MobileListingJourneyTab />}
        listingJourneyLabel="Listing Form"
      />
      <main className="hidden fixed inset-x-0 bottom-[3.35rem] top-[9.15rem] overflow-hidden bg-[#f8fafc] px-2 text-slate-950 dark:bg-slate-950 dark:text-white sm:px-3 sm:top-[9.45rem] md:bottom-[3.45rem] md:px-4 md:top-[9.75rem] lg:static lg:min-h-screen lg:overflow-visible lg:px-6 lg:pb-44 lg:pt-24">
        <section className="mx-auto flex h-full max-w-7xl flex-col justify-end gap-3 overflow-hidden pb-0 lg:h-auto lg:min-h-[calc(100vh-13rem)] lg:justify-center lg:overflow-visible lg:pb-0">
<section className="order-1 relative flex h-full w-full items-end overflow-visible pb-0 lg:block lg:h-auto lg:pb-6">
            {slabSteps.map((step, index) => (
              <CrystalSlab
                key={step.short}
                active={activeStep === index}
                side={index < activeStep ? "left" : index > activeStep ? "right" : "center"}
              >                <div className="relative mb-4 overflow-hidden rounded-[2.35rem] border border-emerald-200/85 bg-white/82 px-3 py-2.5 shadow-sm ring-1 ring-white/75 backdrop-blur-md dark:border-emerald-400/20 dark:bg-white/5 dark:ring-white/10 md:px-4 md:py-3"
                  style={{ borderRadius: "0.85rem" }}
                >
                  <div className="flex flex-col gap-2.5">
                    <div className="flex flex-col gap-2.5 md:flex-row md:items-center md:justify-between">
                      <div className="min-w-0">
                        <h2 className="truncate text-[1.65rem] font-black tracking-tight text-emerald-700 dark:text-emerald-300 md:text-[2.1rem]">
                          {step.title}
                        </h2>
                        <p className="mt-0.5 text-xs font-semibold text-slate-500 dark:text-slate-400">
                          Stage {activeStep + 1} of {slabSteps.length}
                        </p>
                      </div>

                      <div className="flex shrink-0 flex-wrap items-center gap-2">
                        <div
                          role="button"
                          tabIndex={activeStep === 0 ? -1 : 0}
                          onClick={() => activeStep > 0 && goToStep(activeStep - 1)}
                          onKeyDown={(event) => {
                            if ((event.key === "Enter" || event.key === " ") && activeStep > 0) {
                              goToStep(activeStep - 1);
                            }
                          }}
                          className={`rounded-full border border-emerald-200/80 bg-white/85 px-4 py-2 text-xs font-black text-slate-700 transition hover:bg-emerald-50 dark:border-white/10 dark:bg-white/5 dark:text-white dark:hover:bg-white/10 ${
                            activeStep === 0 ? "cursor-not-allowed opacity-40" : "cursor-pointer"
                          }`}
                        >
                          Previous
                        </div>

                        <div
                          role="button"
                          tabIndex={activeStep === slabSteps.length - 1 ? -1 : 0}
                          onClick={() => activeStep < slabSteps.length - 1 && goToStep(activeStep + 1)}
                          onKeyDown={(event) => {
                            if ((event.key === "Enter" || event.key === " ") && activeStep < slabSteps.length - 1) {
                              goToStep(activeStep + 1);
                            }
                          }}
                          className={`rounded-full bg-emerald-600 px-4 py-2 text-xs font-black text-white shadow-sm transition hover:bg-emerald-700 ${
                            activeStep === slabSteps.length - 1 ? "cursor-not-allowed opacity-40" : "cursor-pointer"
                          }`}
                        >
                          Next
                        </div>

                        <span className="px-1 text-base font-black text-emerald-700 dark:text-emerald-300 md:text-lg">
                          {progressPercent}%
                        </span>
                      </div>
                    </div>

                    <div className="h-1.5 overflow-hidden rounded-full bg-emerald-100 dark:bg-white/10">
                      <div
                        className="h-full rounded-full bg-emerald-600 transition-all duration-500"
                        style={{ width: `${progressPercent}%` }}
                      />
                    </div>

                    <div className="w-full overflow-x-auto pb-1">
                      <div className="flex min-w-max gap-1.5 pr-2">
                        {slabSteps.map((navStep, navIndex) => (
                          <span
                            key={navStep.short}
                            ref={(node) => {
                              stagePillRefs.current[navIndex] = node;
                            }}
                            role="button"
                            tabIndex={0}
                            onClick={() => goToStep(navIndex)}
                            onKeyDown={(event) => {
                              if (event.key === "Enter" || event.key === " ") {
                                goToStep(navIndex);
                              }
                            }}
                            className={`inline-flex h-9 w-[5.8rem] shrink-0 cursor-pointer items-center justify-center whitespace-nowrap rounded-full px-2 text-[10px] font-black transition ${
                              activeStep === navIndex
                                ? "text-emerald-700 dark:text-emerald-300"
                                : "text-slate-500 hover:text-emerald-600 dark:text-slate-300 dark:hover:text-emerald-300"
                            }`}
                            title={navStep.title}
                          >
                            {navIndex + 1}. {navStep.short}
                          </span>
                        ))}
                      </div>
                    </div>
                  </div>
                </div>
                {index === 0 && (
                  <div className="grid gap-5 lg:grid-cols-[1fr_auto] lg:items-center">
                    <div>
                      <h3 className="text-2xl font-black">
                        All listings will be approved only after Human Verification.
                      </h3>
                      <p className="mt-3 max-w-3xl text-sm font-semibold leading-6 text-slate-600 dark:text-slate-300">
                        This protects users, owners, agents, service providers, and the platform.
                        A future platform agreement / small contract provision will live here.
                      </p>

                      {showAgreementDetails && (
                        <div className="mt-4 rounded-[2.35rem] border border-amber-200 bg-amber-50/85 p-4 text-sm font-semibold leading-6 text-amber-900 dark:border-amber-400/20 dark:bg-amber-400/10 dark:text-amber-100">
                          Verification can include phone confirmation, map/location checks,
                          document review, HumanAgent follow-up, field visit, media standards,
                          and owner/platform agreement before public approval.
                        </div>
                      )}
                    </div>

                    <div className="flex flex-wrap gap-2">
                      <button
                        type="button"
                        onClick={() => {
                          setAgreementAccepted((current) => {
                            const nextValue = !current;
                            if (nextValue) {
                              goToNextStepSoon();
                            }
                            return nextValue;
                          });
                        }}
                        className={`rounded-full px-5 py-3 text-sm font-black transition ${
                          agreementAccepted
                            ? "bg-emerald-600 text-white"
                            : "bg-slate-950 text-white dark:bg-white dark:text-slate-950"
                        }`}
                      >
                        {agreementAccepted ? "Accepted" : "I accept"}
                      </button>
                      <button
                        type="button"
                        onClick={() => setShowAgreementDetails((current) => !current)}
                        className="rounded-full border border-white/70 bg-white/75 px-5 py-3 text-sm font-black text-slate-700 transition hover:bg-white dark:border-white/10 dark:bg-white/5 dark:text-white"
                      >
                        Tell me more
                      </button>
                    </div>
                  </div>
                )}

                {index === 1 && (
                  <div className="grid gap-4 lg:grid-cols-[0.62fr_1.38fr]">
                    <div>
                      <label className={labelClass()}>City</label>
                      <input
                        
                        value={city}
                        onChange={(event) => setCity(event.target.value)}
                        placeholder="Example: Goa, Mapusa, Panaji"
                        className={inputClass()}
                      />

                      <div className="mt-4 rounded-[2.35rem] border border-emerald-200 bg-emerald-50/85 p-4 dark:border-emerald-400/20 dark:bg-emerald-400/10">
                        <p className="text-sm font-black text-emerald-900 dark:text-emerald-100">
                          Need consultation?
                        </p>
                        <p className="mt-1 text-xs font-semibold leading-5 text-emerald-800 dark:text-emerald-200">
                          If you are unsure how to list, request HumanAgent or admin help.
                        </p>
                        <Link
                          href="/contact#consultation"
                          className="mt-3 inline-flex rounded-full bg-emerald-600 px-4 py-2 text-xs font-black text-white"
                        >
                          Book here
                        </Link>
                      </div>
                    </div>

                    <div className="grid gap-3 sm:grid-cols-2 xl:grid-cols-3">
                      {dimensions.map((option) => (
                        <OptionButton
                          key={option.label}
                          option={option}
                          selected={dimension === option.label}
                          
                          onClick={() => handleDimensionChange(option.label as ListingDimension)}
                        />
                      ))}
                    </div>
                  </div>
                )}

                {index === 2 && (
                  <div className="grid gap-6 lg:grid-cols-2">
                    <div>
                      <h3 className="mb-3 text-sm font-black uppercase tracking-[0.16em] text-slate-500">
                        Purpose
                      </h3>
                      <div className="grid gap-3 sm:grid-cols-2">
                        {currentPurposeOptions.map((option) => (
                          <OptionButton
                            key={option.label}
                            option={option}
                            selected={purpose === option.label}
                            
                            onClick={() => setPurpose(option.label)}
                          />
                        ))}
                      </div>
                    </div>

                    <div>
                      <h3 className="mb-3 text-sm font-black uppercase tracking-[0.16em] text-slate-500">
                        Subcategory
                      </h3>
                      <div className="grid gap-3 sm:grid-cols-2">
                        {currentSubcategoryOptions.map((option) => (
                          <OptionButton
                            key={option.label}
                            option={option}
                            selected={subcategory === option.label}
                            
                            onClick={() => setSubcategory(option.label)}
                          />
                        ))}
                      </div>

                      <div className="mt-4 rounded-[2.35rem] border border-white/70 bg-white/[0.55] p-4 dark:border-white/10 dark:bg-white/5">
                        <p className="text-sm font-black">Not on the list?</p>
                        <p className="mt-1 text-xs font-semibold text-slate-500 dark:text-slate-400">
                          Get in touch with us and we can add the right category.
                        </p>
                        <Link
                          href="/contact#consultation"
                          className="mt-3 inline-flex rounded-full bg-slate-950 px-4 py-2 text-xs font-black text-white dark:bg-white dark:text-slate-950"
                        >
                          Get in touch
                        </Link>
                      </div>
                    </div>
                  </div>
                )}

                {index === 3 && (
                  <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-3">
                    <div>
                      <label className={labelClass()}>Listing title</label>
                      <input value={title} onChange={(event) => setTitle(event.target.value)} placeholder="Example: 2BHK near school with parking" className={inputClass()} />
                    </div>
                    <div>
                      <label className={labelClass()}>Location / locality</label>
                      <input value={location} onChange={(event) => setLocation(event.target.value)} placeholder="Area, locality, landmark" className={inputClass()} />
                    </div>
                    <div>
                      <label className={labelClass()}>Pin code</label>
                      <input value={pinCode} onChange={(event) => setPinCode(event.target.value)} placeholder="Pin code" className={inputClass()} />
                    </div>
                    <div className="md:col-span-2">
                      <label className={labelClass()}>Address</label>
                      <input value={address} onChange={(event) => setAddress(event.target.value)} placeholder="Google autocomplete-ready address field" className={inputClass()} />
                    </div>
                    <div>
                      <label className={labelClass()}>Google pin / map link</label>
                      <input value={googlePin} onChange={(event) => setGooglePin(event.target.value)} placeholder="Paste map link or coordinates" className={inputClass()} />
                      <label className="mt-3 flex items-center gap-2 text-xs font-black text-slate-600 dark:text-slate-300">
                        <input type="checkbox" checked={googlePinNeedsHelp} onChange={(event) => setGooglePinNeedsHelp(event.target.checked)} />
                        HumanAgent / AI should help locate this
                      </label>
                    </div>
                    <div>
                      <label className={labelClass()}>Type</label>
                      <select value={type} onChange={(event) => setType(event.target.value)} className={inputClass()}>
                        <option value="">Select type</option>
                        {currentTypeOptions.map((item) => <option key={item} value={item}>{item}</option>)}
                      </select>
                    </div>
                    <div>
                      <label className={labelClass()}>Status</label>
                      <select value={status} onChange={(event) => setStatus(event.target.value)} className={inputClass()}>
                        <option value="">Select status</option>
                        {currentStatusOptions.map((item) => <option key={item} value={item}>{item}</option>)}
                      </select>
                    </div>
                    <div>
                      <label className={labelClass()}>Legal status</label>
                      <input value={legalStatus} onChange={(event) => setLegalStatus(event.target.value)} placeholder="Clear / unknown / needs review" className={inputClass()} />
                    </div>
                    <div>
                      <label className={labelClass()}>Price / estimated cost</label>
                      <input value={price} onChange={(event) => setPrice(event.target.value)} placeholder="Example: 25000, 1.2 Cr, 3500" className={inputClass()} />
                    </div>
                    <div>
                      <label className={labelClass()}>Price context</label>
                      <select value={priceUnit} onChange={(event) => setPriceUnit(event.target.value)} className={inputClass()}>
                        <option value="">Select context</option>
                        {currentPriceUnits.map((item) => <option key={item} value={item}>{item}</option>)}
                      </select>
                    </div>
                  </div>
                )}

                {index === 4 && (
                  <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-3">
                    {dimension === "Build Project" ? (
                      <>
                        <div>
                          <label className={labelClass()}>Construction type</label>
                          <input value={constructionType} onChange={(event) => setConstructionType(event.target.value)} placeholder="Turnkey, renovation, villa, commercial..." className={inputClass()} />
                        </div>
                        <div>
                          <label className={labelClass()}>Budget</label>
                          <input value={projectBudget} onChange={(event) => setProjectBudget(event.target.value)} placeholder="Example: 40L, 80L, 1.5Cr" className={inputClass()} />
                        </div>
                        <div>
                          <label className={labelClass()}>Land status</label>
                          <input value={landStatus} onChange={(event) => setLandStatus(event.target.value)} placeholder="Owned / searching / family land / needs verification" className={inputClass()} />
                        </div>
                        <div>
                          <label className={labelClass()}>Project start date</label>
                          <input type="date" value={projectStartDate} onChange={(event) => setProjectStartDate(event.target.value)} className={inputClass()} />
                        </div>
                        <div>
                          <label className={labelClass()}>Target completion date</label>
                          <input type="date" value={targetCompletionDate} onChange={(event) => setTargetCompletionDate(event.target.value)} className={inputClass()} />
                        </div>
                        <div className="rounded-[2.35rem] border border-amber-200 bg-amber-50/85 p-4 text-sm font-semibold leading-6 text-amber-900 dark:border-amber-400/20 dark:bg-amber-400/10 dark:text-amber-100">
                          Build projects should later connect to architects, contractors, legal permissions, project estimation, and HumanAgent/site verification.
                        </div>
                      </>
                    ) : (
                      <div className="rounded-[2.35rem] border border-white/70 bg-white/[0.55] p-5 text-sm font-semibold leading-6 text-slate-600 dark:border-white/10 dark:bg-white/5 dark:text-slate-300 md:col-span-2">
                        This slab will become the category-specific detail area. For now, continue to spatial counters and switches. The architecture already branches by {dimension}.
                      </div>
                    )}
                  </div>
                )}

                {index === 5 && (
                  <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-5">
                    {currentSpatialFields.map((field) => (
                      <CounterButton key={field} label={field} value={counts[field] || 0} onChange={(nextValue) => updateCount(field, nextValue)} />
                    ))}
                  </div>
                )}

                {index === 6 && (
                  <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
                    {currentFeatureFields.map((field) => (
                      <SwitchPill key={field} label={field} checked={Boolean(features[field])} onChange={(nextValue) => updateFeature(field, nextValue)} />
                    ))}
                  </div>
                )}

                {index === 7 && (
                  <div className="grid gap-4 md:grid-cols-2">
                    <div>
                      <label className={labelClass()}>Cover image path / URL</label>
                      <input value={coverImage} onChange={(event) => setCoverImage(event.target.value)} placeholder="/property1.jpg or uploaded URL" className={inputClass()} />
                    </div>
                    <div>
                      <label className={labelClass()}>Second image path / URL</label>
                      <input value={secondImage} onChange={(event) => setSecondImage(event.target.value)} placeholder="/property2.jpg or uploaded URL" className={inputClass()} />
                    </div>
                    <div className="rounded-[2.35rem] border border-white/70 bg-white/[0.55] p-4 dark:border-white/10 dark:bg-white/5 md:col-span-2">
                      <p className="text-sm font-black">Image readiness: {imageCount}/2 required images added</p>
                      <p className="mt-1 text-xs font-semibold text-slate-500 dark:text-slate-400">
                        Minimum 2 clear images are required. 5 images are highly recommended. Later: label each upload as exterior, entrance, bedroom, bathroom, kitchen, access road, service proof, or walkthrough video.
                      </p>
                    </div>
                  </div>
                )}

                {index === 8 && (
                  <div className="grid gap-4 lg:grid-cols-2">
                    <div>
                      <label className={labelClass()}>Description</label>
                      <textarea value={description} onChange={(event) => setDescription(event.target.value)} rows={6} placeholder="Describe the listing in normal language." className={inputClass()} />
                    </div>
                    <div>
                      <label className={labelClass()}>Local context / exception notes</label>
                      <textarea value={localContext} onChange={(event) => setLocalContext(event.target.value)} rows={6} placeholder="Road access, local situation, owner availability, special conditions..." className={inputClass()} />
                    </div>
                  </div>
                )}

                {index === 9 && (
                  <div>
                    <p className="mb-4 max-w-3xl text-sm font-semibold leading-6 text-slate-600 dark:text-slate-300">
                      AI assistance should be strongest here. Unknown answers can be marked for HumanAgent verification.
                    </p>
                    <textarea value={legalNote} onChange={(event) => setLegalNote(event.target.value)} rows={5} placeholder="Ownership, society, tax, license, local rule, dispute, registration, permission, or document context..." className={inputClass()} />
                  </div>
                )}

                {index === 10 && (
                  <div className="space-y-4">
                    <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-4">
                      <div>
                        <label className={labelClass()}>Contact name</label>
                        <input value={contactName} onChange={(event) => setContactName(event.target.value)} placeholder="Owner / manager / provider" className={inputClass()} />
                      </div>
                      <div>
                        <label className={labelClass()}>Phone / WhatsApp</label>
                        <input value={contactPhone} onChange={(event) => setContactPhone(event.target.value)} placeholder="Phone or WhatsApp" className={inputClass()} />
                      </div>
                      <div>
                        <label className={labelClass()}>Role</label>
                        <select value={contactRole} onChange={(event) => setContactRole(event.target.value)} className={inputClass()}>
                          <option>Owner</option>
                          <option>Agent</option>
                          <option>Manager</option>
                          <option>Service Provider</option>
                          <option>HumanAgent</option>
                          <option>Staff Admin</option>
                        </select>
                      </div>
                      <SwitchPill label="Need HumanAgent help" checked={needsHumanAgentHelp} onChange={setNeedsHumanAgentHelp} />
                    </div>

                    {(dimension === "Property" || dimension === "Build Project") && (
                      <div className="rounded-[2.35rem] border border-amber-200 bg-amber-50/85 p-4 dark:border-amber-400/20 dark:bg-amber-400/10">
                        <div className="flex flex-col gap-3 md:flex-row md:items-center md:justify-between">
                          <div>
                            <p className="text-sm font-black text-amber-900 dark:text-amber-100">Optional future auction feature</p>
                            <p className="mt-1 text-xs font-semibold leading-5 text-amber-800 dark:text-amber-200">
                              Auction mode requires admin approval/admin enablement.
                            </p>
                          </div>
                          <button type="button" onClick={() => setAuctionRequested((current) => !current)} className={`inline-flex items-center gap-2 rounded-full px-4 py-2 text-xs font-black ${auctionRequested ? "bg-amber-600 text-white" : "bg-white text-amber-900"}`}>
                            <LineIcon name="auction" className="h-4 w-4" />
                            {auctionRequested ? "Auction requested" : "Request auction"}
                          </button>
                        </div>
                      </div>
                    )}
                  </div>
                )}

                {index === 11 && (
                  <div className="grid gap-4 lg:grid-cols-[1fr_0.8fr]">
                    <div className="rounded-[2.35rem] border border-white/70 bg-white/[0.55] p-4 dark:border-white/10 dark:bg-white/5">
                      <h3 className="text-lg font-black">Verification checklist</h3>
                      <div className="mt-4 grid gap-2 sm:grid-cols-2">
                        {mandatoryLabels.map((label) => {
                          const isMissing =
                            missingRequiredFields.includes(label) ||
                            (label === "Required count" && missingRequiredFields.includes(requiredCountLabel));

                          return (
                            <div key={label} className={`rounded-[1.35rem] px-3 py-2 text-xs font-black ${isMissing ? "bg-amber-50 text-amber-800 dark:bg-amber-400/10 dark:text-amber-200" : "bg-emerald-50 text-emerald-800 dark:bg-emerald-400/10 dark:text-emerald-200"}`}>
                              {isMissing ? "Needs info: " : "Ready: "}{label}
                            </div>
                          );
                        })}
                      </div>
                    </div>

                    <div className="rounded-[2.35rem] bg-slate-950 p-5 text-white dark:bg-white dark:text-slate-950">
                      <p className="text-xs font-black uppercase tracking-[0.2em] opacity-70">Result</p>
                      <h3 className="mt-2 text-2xl font-black">{verificationStatus}</h3>
                      <p className="mt-3 text-sm font-semibold leading-6 opacity-75">
                        {verificationStatus === "Draft" && "Save a draft or submit the listing for verification."}
                        {verificationStatus === "Missing Required Info" && "The listing is not ready yet. AI/HumanAgent support can help complete missing items."}
                        {verificationStatus === "Human Verification Pending" && "The listing has enough minimum data and is waiting for Human Verification before public approval."}
                      </p>
                      <div className="mt-5 grid gap-2">
                        <button type="button" onClick={saveDraft} className="rounded-[1.35rem] bg-white/10 px-4 py-3 text-sm font-black ring-1 ring-white/10 transition hover:bg-white/20 dark:bg-slate-950/10 dark:ring-slate-950/10">Save draft</button>
                        <button type="button" onClick={submitForVerification} className="rounded-[1.35rem] bg-emerald-600 px-4 py-3 text-sm font-black text-white transition hover:bg-emerald-700">Submit for verification</button>
                        {verificationStatus === "Missing Required Info" && (
                          <button type="button" onClick={createSupportTicket} className="rounded-[1.35rem] bg-amber-300 px-4 py-3 text-sm font-black text-slate-950 transition hover:bg-amber-400">Contact support</button>
                        )}
                      </div>
                      {supportTicketMessage && (
                        <p className="mt-4 rounded-[1.35rem] bg-white/10 px-4 py-3 text-xs font-black ring-1 ring-white/10 dark:bg-slate-950/10 dark:ring-slate-950/10">{supportTicketMessage}</p>
                      )}
                    </div>
                  </div>
                )}
              </CrystalSlab>
            ))}
          </section>
        </section>
      </main>
    </>
  );
}

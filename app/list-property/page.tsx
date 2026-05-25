"use client";

import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { Suspense, useEffect, useMemo, useRef, useState } from "react";
import { getCurrentSessionUser } from "@/lib/accountProfileStore";
import DemoWorkspaceNav from "@/components/DemoWorkspaceNav";
import { saveCentralDemoLead } from "@/lib/demoLeadStore";
import { saveListing, getListing, updateListing } from "@/lib/listingStore";

type ListingDimension =
  | "Residential"
  | "Commercial"
  | "Property"
  | "Build Project"
  | "Hotel"
  | "B&B"
  | "PG / Hostel"
  | "Service";

const RESIDENTIAL_SUBCATEGORIES = [
  "Apartment",
  "Studio Apartment",
  "Penthouse",
  "Terrace Apartment",
  "Independent House",
  "Independent Building",
  "Villa",
  "Farmhouse",
  "Gated Society",
  "Residential Plot",
  "PG / Hostel",
  "Service Apartment",
  "Guest House",
  "Homestay",
];

const COMMERCIAL_SUBCATEGORIES = [
  "Office Space",
  "Shop",
  "Showroom",
  "Warehouse",
  "Factory",
  "Coaching / Teaching Space",
  "Clinic",
  "Restaurant / Cafe",
  "Commercial Building",
  "Co-working Space",
  "Industrial Space",
  "Commercial Plot",
  "School / Institute",
  "Storage Space",
];

const RESIDENTIAL_ICONS: Record<string, string> = {
  "Apartment": "🏢",
  "Studio Apartment": "🛋️",
  "Penthouse": "🌆",
  "Terrace Apartment": "🌇",
  "Independent House": "🏠",
  "Independent Building": "🏘️",
  "Villa": "🏡",
  "Farmhouse": "🌾",
  "Gated Society": "🛡️",
  "Residential Plot": "📍",
  "PG / Hostel": "🛏️",
  "Service Apartment": "🧳",
  "Guest House": "🛎️",
  "Homestay": "👨‍👩‍👧‍👦",
};

const COMMERCIAL_ICONS: Record<string, string> = {
  "Office Space": "💼",
  "Shop": "🛍️",
  "Showroom": "🪟",
  "Warehouse": "📦",
  "Factory": "🏭",
  "Coaching / Teaching Space": "🎓",
  "Clinic": "🏥",
  "Restaurant / Cafe": "☕",
  "Commercial Building": "🏬",
  "Co-working Space": "🧑‍💻",
  "Industrial Space": "⚙️",
  "Commercial Plot": "📌",
  "School / Institute": "🏫",
  "Storage Space": "🗄️",
};

type VerificationStatus =
  | "Draft"
  | "Missing Required Info"
  | "Consultant Verification Pending";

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
  | "auction"
  | "arrow-left"
  | "arrow-right"
  | "whatsapp"
  | "telegram"
  | "signal"
  | "sms";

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
  locality: string;
  address: string;
  landmark: string;
  pinCode: string;
  state: string;
  googlePin: string;
  type: string;
  status: string;
  legalStatus: string;
  propertyArea: string;
  areaAccuracy?: "exact" | "approx";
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
  descriptionHighlights?: Record<string, boolean>;
  contextSelections?: Record<string, string>;
  localRequirementSelections?: Record<string, boolean>;
  legalNote: string;
  isNegotiable?: boolean;
  leaseTenure?: string;
  images: string[];
  imagePreviews?: string[];
  video?: string;
  counts: Record<string, number>;
  features: Record<string, boolean>;
  needsConsultantHelp: boolean;
  auctionRequested: boolean;
  verificationStatus: VerificationStatus;
  missingFields: string[];
  ownershipDetails?: any;
  ownerTiming?: any;
  pocDetails?: any;
  authorityDetails?: any;
};

const UNIVERSAL_LISTINGS_KEY = "stayfinder_universal_intake_listings";

const dimensions: Option[] = [
  {
    label: "Property",
    description: "Rent, sale, lease, flats, villas, land, commercial",
    icon: "home",
  },
  {
    label: "Build Project",
    description: "Architecture, planning, construction, and renovations",
    icon: "build",
  },
  {
    label: "Hotel",
    description: "Hotels, resorts, lodges, and commercial stays",
    icon: "building",
  },
  {
    label: "B&B",
    description: "Homestays, guest houses, and vacation rentals",
    icon: "bed",
  },
  {
    label: "PG / Hostel",
    description: "Co-living, student housing, and shared stays",
    icon: "bed",
  },
  {
    label: "Service",
    description: "Maintenance, legal, repairs, and support",
    icon: "service",
  },
];

const purposeOptions: Record<ListingDimension, Option[]> = {
  Residential: [
    { label: "Rent", description: "Monthly rental listing.", icon: "home" },
    { label: "Sale", description: "Property available for sale.", icon: "tag" },
    { label: "Lease", description: "Long-term lease listing.", icon: "shield" },
    { label: "Short Stay", description: "Short stay or vacation use.", icon: "bed" },
  ],
  Commercial: [
    { label: "Rent", description: "Monthly rental listing.", icon: "home" },
    { label: "Sale", description: "Property available for sale.", icon: "tag" },
    { label: "Lease", description: "Long-term lease listing.", icon: "shield" },
  ],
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
  Residential: RESIDENTIAL_SUBCATEGORIES.map(sub => ({ label: sub, description: "", icon: "home" })),
  Commercial: COMMERCIAL_SUBCATEGORIES.map(sub => ({ label: sub, description: "", icon: "building" })),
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
  Residential: RESIDENTIAL_SUBCATEGORIES,
  Commercial: COMMERCIAL_SUBCATEGORIES,
  Property: [
    "Apartment",
    "Villa",
    "Commercial",
    "Land / Plot",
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
  Residential: [
    "Ready",
    "Under construction",
    "Available soon",
    "Occupied / enquire",
  ],
  Commercial: [
    "Ready",
    "Under construction",
    "Available soon",
    "Occupied / enquire",
  ],
  Property: [
    "Ready",
    "Under construction",
    "Available soon",
    "Occupied / enquire",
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

const legalStatusOptions = [
  "Clear title",
  "Loan active",
  "Documents pending",
  "Title under dispute",
];

const priceUnits: Record<ListingDimension, string[]> = {
  Residential: ["Total Price", "Starting From"],
  Commercial: ["Total Price", "Starting From"],
  Property: ["Total Price", "Starting From"],
  "Build Project": ["Total Price", "Starting From"],
  Hotel: ["Total Price", "Starting From"],
  "B&B": ["Total Price", "Starting From"],
  "PG / Hostel": ["Total Price", "Starting From"],
  Service: ["Total Price", "Starting From"],
};

const spatialFields: Record<string, string[]> = {
  Residential: ["Bedrooms", "Bathrooms", "Kitchen", "Living Room", "Balcony", "Parking", "Floors"],
  Commercial: ["Floors", "Units", "Work Zones", "Reception", "Washrooms", "Parking"],
  "Independent House": ["Bedrooms", "Bathrooms", "Kitchen", "Living Room", "Balcony", "Garden", "Parking", "Floors"],
  "Independent Building": ["Floors", "Units", "Rooms", "Washrooms", "Parking", "Terrace"],
  Villa: ["Bedrooms", "Bathrooms", "Kitchen", "Living Room", "Garden", "Parking", "Floors", "Terrace"],
  Farmhouse: ["Bedrooms", "Bathrooms", "Kitchen", "Living Room", "Garden", "Parking", "Outhouse"],
  "Residential Plot": ["Floors allowed", "Boundary wall", "Road width"],
  "Commercial Plot": ["Floors allowed", "Boundary wall", "Road width", "Loading zone"],
  "Office Space": ["Work Zones", "Reception", "Conference Room", "Pantry", "Washrooms", "Parking"],
  Shop: ["Floors", "Frontage", "Washrooms", "Storage"],
  Warehouse: ["Units", "Loading Dock", "Ceiling Height", "Washrooms", "Parking"],
  "Co-working Space": ["Desks", "Meeting Rooms", "Reception", "Pantry", "Washrooms"],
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

const featureFields: Record<string, string[]> = {
  Residential: ["Parking", "Lift", "Power Backup", "Security", "CCTV", "Water Supply", "Wi-Fi"],
  Commercial: ["Parking", "Lift", "Power Backup", "Security", "CCTV", "AC", "Loading Dock", "Fire Safety"],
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
  "Owner name",
  "Owner phone",
  "Contact name",
  "Contact phone",
];

const slabSteps = [
  { short: "Agreement", title: "Platform Agreement" },
  { short: "Type", title: "Domain & Category" },
  { short: "Basic Info", title: "Identity & Location" },
  { short: "Context", title: "Project details / Context" },
  { short: "Space", title: "Space Details" },
  { short: "Features", title: "Features & Amenities" },
  { short: "Media", title: "Media upload" },
  { short: "Description", title: "Highlights & Description" },
  { short: "Local", title: "Local Requirements" },
  { short: "Contact", title: "Ownership & contact" },
  { short: "Checklist", title: "Verification Checklist" },
] as const;

function makeId(prefix: string) {
  return `${prefix}-${Date.now()}-${Math.random().toString(16).slice(2)}`;
}

function inputClass(extra = "") {
  return `w-full rounded-[1.35rem] border border-white/70 bg-white/75 px-4 py-3 text-sm font-semibold text-slate-950 outline-none transition placeholder:text-slate-400 focus:border-emerald-400 dark:border-white/10 dark:bg-slate-950/60 dark:text-white ${extra}`;
}

function labelClass() {
  return "mb-1.5 block text-sm font-black uppercase tracking-[0.14em] text-slate-500 dark:text-slate-400";
}

function readArray<T>(key: string): T[] {
  try {
    if (typeof window === "undefined") return [];
    const raw = window.localStorage.getItem(key);
    if (!raw) return [];
    const parsed = JSON.parse(raw);
    return Array.isArray(parsed) ? parsed : [];
  } catch (err) {
    console.warn("Local storage read failed", key, err);
    return [];
  }
}

function writeArray<T>(key: string, value: T[]) {
  try {
    if (typeof window === "undefined") return;
    window.localStorage.setItem(key, JSON.stringify(value));
  } catch (err) {
    console.warn("Local storage write skipped", key, err);
  }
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
      {name === "arrow-left" && (
        <path {...common} d="M19 12H5m7-7-7 7 7 7" />
      )}
      {name === "arrow-right" && (
        <path {...common} d="M5 12h14m-7-7 7 7-7 7" />
      )}
      {name === "whatsapp" && (
        <path {...common} d="M21 11.5a8.38 8.38 0 0 1-.9 3.8 8.5 8.5 0 1 1-7.6-11.2A8.38 8.38 0 0 1 11.5 3H12a8.5 8.5 0 0 1 9 8.5v.5z" />
      )}
      {name === "telegram" && (
        <>
          <path {...common} d="m22 2-7 20-4-9-9-4Z" />
          <path {...common} d="M22 2 11 13" />
        </>
      )}
      {name === "signal" && (
        <path {...common} d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10" />
      )}
      {name === "sms" && (
        <>
          <path {...common} d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z" />
          <path {...common} d="m22 6-10 7L2 6" />
        </>
      )}
    </svg>
  );
}

function CrystalSlab({
  active,
  isFinal,
  header,
  children,
}: {
  active: boolean;
  isFinal?: boolean;
  header?: React.ReactNode;
  children: React.ReactNode;
}) {
  if (!active) return null;

  return (
    <section
      className="relative w-full"
      aria-hidden={!active}
    >
      <div className="relative flex w-full items-start justify-center overflow-visible px-0.5 py-0.5 min-[390px]:px-2 md:px-4 lg:px-6 lg:py-2">
        <div
          className="relative z-10 mx-auto flex w-full max-w-none flex-col overflow-hidden rounded-[2.35rem]"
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

          <div className={`relative flex flex-col p-1 min-[390px]:p-2 md:p-4 lg:p-5 ${!isFinal ? 'h-[500px] min-[390px]:h-[640px] sm:h-[740px]' : 'min-h-[500px] min-[390px]:min-h-[640px] sm:min-h-[740px]'}`}>
            <div
              className="flex-1 flex flex-col overflow-hidden rounded-[2.35rem]"
              style={{
                background: "rgba(255,255,255,0.88)",
                border: "1px solid rgba(255,255,255,0.92)",
                borderRadius: "2.35rem",
                boxShadow: "0 18px 55px rgba(15,23,42,0.14), inset 0 1px 0 rgba(255,255,255,0.96)",
              }}
            >
              {header}
              <div className="flex-1 overflow-y-auto overscroll-contain p-2 sm:p-4 md:p-6 lg:p-8">
                <div className="flex min-h-full flex-col">
                  {children}
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}

function CategoryIcon({ label, className = "h-7 w-7" }: { label: string; className?: string }) {
  if (label === "Property" || label === "Residential") {
    return (
      <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.15" strokeLinecap="round" strokeLinejoin="round">
        <path d="M5 21V7a2 2 0 0 1 2-2h7a2 2 0 0 1 2 2v14" />
        <path d="M16 10h3a1 1 0 0 1 1 1v10" />
        <path d="M8 9h.01" />
        <path d="M11 9h.01" />
        <path d="M8 12h.01" />
        <path d="M11 12h.01" />
        <path d="M10 21v-4h2v4" />
      </svg>
    );
  }
  if (label === "Commercial") {
    return (
      <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.1" strokeLinecap="round" strokeLinejoin="round">
        <path d="M3 21h18" />
        <path d="M5 21V7a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2v14" />
        <path d="M9 21v-4h6v4" />
        <path d="M8 9h2" />
        <path d="M14 9h2" />
        <path d="M8 13h2" />
        <path d="M14 13h2" />
      </svg>
    );
  }
  if (label === "Build Project") {
    return (
      <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.15" strokeLinecap="round" strokeLinejoin="round">
        <path d="M4 20h16" />
        <path d="M6 20V9l6-5 6 5v11" />
        <path d="M9 20v-6h6v6" />
        <path d="m16 4 4 4" />
      </svg>
    );
  }
  if (label === "Hotel") {
    return (
      <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.1" strokeLinecap="round" strokeLinejoin="round">
        <path d="M4 21V6a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2v15" />
        <path d="M16 10h3a1 1 0 0 1 1 1v10" />
        <path d="M8 8h.01" />
        <path d="M11 8h.01" />
        <path d="M8 11h.01" />
        <path d="M11 11h.01" />
        <path d="m18.5 4 .55 1.15L20.2 5.4l-.82.83.18 1.17-1.06-.58-1.06.58.18-1.17-.82-.83 1.15-.25Z" />
      </svg>
    );
  }
  if (label === "B&B") {
    return (
      <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.05" strokeLinecap="round" strokeLinejoin="round">
        <path d="M4.5 11.5 12 5.5l7.5 6" />
        <path d="M6.5 10.5V19h11V10.5" />
        <path d="M8.5 14h3.6v1.8a2.2 2.2 0 0 1-2.2 2.2H8.5Z" />
        <path d="M12.1 14h1a1.1 1.1 0 0 1 0 2.2h-1" />
        <path d="M9.3 12.2c0-.7.6-1 .6-1.6" />
        <path d="M11 12.2c0-.7.6-1 .6-1.6" />
      </svg>
    );
  }
  if (label === "PG / Hostel") {
    return (
      <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.1" strokeLinecap="round" strokeLinejoin="round">
        <path d="M5 10V7a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2v3" />
        <path d="M5 21v-8h14v8" />
        <path d="M5 17h14" />
        <path d="M8 13V9h8v4" />
        <path d="M7.5 7h.01" />
        <path d="M16.5 7h.01" />
      </svg>
    );
  }
  if (label === "Service") {
    return (
      <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.05" strokeLinecap="round" strokeLinejoin="round">
        <path d="M4 10.5h16v8a1.5 1.5 0 0 1-1.5 1.5h-13A1.5 1.5 0 0 1 4 18.5Z" />
        <path d="M9 10.5V8.8A1.8 1.8 0 0 1 10.8 7h2.4A1.8 1.8 0 0 1 15 8.8v1.7" />
        <path d="M9.3 14.2 11 15.9l3.7-3.7" />
      </svg>
    );
  }
  return null;
}

function DimensionCard({
  option,
  selected,
  onClick,
}: {
  option: Option;
  selected: boolean;
  onClick: () => void;
}) {
  const label = option.label;
  let gradient = "from-slate-400 to-slate-600";

  // Dimension gradients
  if (label === "Property") gradient = "from-emerald-400 via-teal-500 to-cyan-500";
  if (label === "Build Project") gradient = "from-indigo-500 via-blue-600 to-sky-600";
  if (label === "Hotel") gradient = "from-sky-400 via-blue-500 to-indigo-600";
  if (label === "B&B") gradient = "from-rose-400 via-orange-400 to-amber-400";
  if (label === "PG / Hostel") gradient = "from-violet-400 via-purple-500 to-fuchsia-500";
  if (label === "Service") gradient = "from-amber-300 via-orange-500 to-red-500";

  // Purpose gradients
  if (label === "Rent") gradient = "from-emerald-400 via-teal-500 to-cyan-500";
  if (label === "Sale") gradient = "from-indigo-500 via-blue-600 to-sky-600";
  if (label === "Lease") gradient = "from-violet-400 via-purple-500 to-fuchsia-500";
  if (label === "Short Stay") gradient = "from-rose-400 via-orange-400 to-amber-400";

  return (
    <button
      type="button"
      onClick={onClick}
      className={`group relative flex flex-col items-center justify-center rounded-[1.25rem] border px-2 py-3.5 text-center transition-all duration-300 ${
        selected
          ? "border-emerald-500/30 bg-emerald-50/40 shadow-sm ring-1 ring-emerald-500/10"
          : "border-transparent bg-white/5 hover:bg-white/40 hover:border-emerald-200/50"
      }`}
    >
      <div className={`grid h-11 w-11 shrink-0 place-items-center rounded-[0.9rem] bg-gradient-to-br ${gradient} text-white shadow-[0_8px_16px_rgba(15,23,42,0.12)] ring-1 ring-white/30 transition group-hover:scale-105`}>
        {["Property", "Build Project", "Hotel", "B&B", "PG / Hostel", "Service"].includes(label) ? (
          <CategoryIcon label={label} className="h-5 w-5" />
        ) : (
          <LineIcon name={option.icon} className="h-5 w-5" />
        )}
      </div>

      <div className="mt-2">
        <h4 className={`text-[13px] font-black tracking-tight leading-tight ${selected ? "text-emerald-900" : "text-slate-900"}`}>
          {option.label}
        </h4>
        <p className={`mt-1 text-[9px] font-bold leading-tight ${selected ? "text-emerald-700/80" : "text-slate-500"}`}>
          {option.description}
        </p>
      </div>

      {selected && (
        <div className="absolute right-1.5 top-1.5">
          <div className="flex h-4 w-4 items-center justify-center rounded-full bg-emerald-500 text-white shadow-sm ring-2 ring-white">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="4" strokeLinecap="round" strokeLinejoin="round" className="h-2 w-2">
              <polyline points="20 6 9 17 4 12" />
            </svg>
          </div>
        </div>
      )}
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
  const emojiMap: Record<string, string> = {
    // Residential / General
    Bedrooms: "🛏️",
    Bathrooms: "🚿",
    Balcony: "🌇",
    Floors: "🧱",
    "Total floors": "🏢",
    Parking: "🚗",
    Kitchen: "🥣",
    "Living Room": "🛋️",
    Garden: "🌹",
    Terrace: "☀️",
    "Store Room": "📦",
    
    // Build / Project
    Units: "🔢",
    Rooms: "🏠",
    "Work Zones": "💼",
    
    // Hotel / B&B
    "Total Rooms": "🏢",
    "Available Rooms": "🔑",
    Beds: "🛌",
    "Attached Bathrooms": "🚿",
    "Common Bathrooms": "🛁",
    "AC Rooms": "❄️",
    "Dining Capacity": "🍽️",
    "Shared Spaces": "🤝",
    "Kitchen Access": "👨‍🍳",
    "Outdoor Area": "🌲",
    
    // PG / Hostel
    "Study Area": "📚",
    
    // Service
    "Team Size": "👥",
    "Service Radius": "📍",
    "Daily Capacity": "⚡",
    Vehicles: "🚚",
    "Emergency Teams": "🆘",
    "Support Areas": "🛠️",
  };

  const emoji = emojiMap[label] || "🔢";
  const hasValue = value > 0;

  return (
    <div 
      className={`group relative flex aspect-square w-full flex-col justify-between overflow-hidden rounded-[1.75rem] transition-all duration-300 ${
        hasValue 
          ? "bg-emerald-400/10 ring-1 ring-emerald-500/20" 
          : "bg-white/40 hover:bg-white/60"
      }`}
    >
      {/* Main Hero Icon - Centered in the left/main area */}
      <div className="absolute inset-0 flex items-center justify-center pr-11 pb-6">
        <span className={`text-4xl min-[390px]:text-5xl transition-all duration-500 ${hasValue ? 'scale-110 opacity-100' : 'scale-100 opacity-80 grayscale-[0.2]'}`}>
          {emoji}
        </span>
      </div>

      {/* Value Badge */}
      {hasValue && (
        <div className="absolute left-3 top-3 animate-in zoom-in-50 duration-500">
          <span className="flex h-8 min-w-[32px] items-center justify-center rounded-full bg-white/70 border border-emerald-400/70 px-2 text-base font-semibold text-slate-900 shadow-md">
            {value}
          </span>
        </div>
      )}

      {/* Vertical Control Rail (Right Side) */}
      <div className="absolute bottom-1 right-1 top-1 flex w-10 flex-col gap-1 p-0.5">
        <button
          type="button"
          onClick={() => onChange(value + 1)}
          className="flex flex-1 items-center justify-center rounded-[1.1rem] bg-emerald-500 text-white shadow-sm transition-all hover:bg-emerald-600 active:scale-95"
        >
          <span className="text-2xl font-bold">+</span>
        </button>
        <button
          type="button"
          disabled={value === 0}
          onClick={() => onChange(Math.max(0, value - 1))}
          className={`flex flex-1 items-center justify-center rounded-[1.1rem] transition-all active:scale-95 ${
            value > 0 
              ? "bg-amber-300 text-amber-950 shadow-sm hover:bg-amber-400 border border-amber-400/60" 
              : "bg-slate-200/50 text-slate-400 opacity-40 cursor-not-allowed"
          }`}
        >
          <span className="text-2xl font-bold">−</span>
        </button>
      </div>

      {/* Label (Bottom Left) */}
      <div className="absolute bottom-2.5 left-3 right-12">
        <h4 className={`text-[11px] font-black uppercase tracking-wider leading-tight line-clamp-2 ${hasValue ? 'text-emerald-900' : 'text-slate-800'}`}>
          {label === "Living Room" ? "Living Room / Hall" : label}
        </h4>
      </div>
    </div>
  );
}
function SwitchPill({
  label,
  emoji,
  checked,
  onChange,
}: {
  label: string;
  emoji?: string;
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
      <div className="flex items-center gap-3 min-w-0">
        {emoji && <span className="text-xl shrink-0">{emoji}</span>}
        <span className="text-sm font-black min-w-0 break-words leading-tight">
          {label}
        </span>
      </div>
      <span
        className={`relative h-6 w-11 shrink-0 rounded-full transition ${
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

const featureEmojiMap: Record<string, string> = {
  // General & Property
  Parking: "🚗",
  Lift: "🛗",
  "Power Backup": "🔋",
  Security: "🛡️",
  CCTV: "📹",
  "Water Supply": "💧",
  "Wi-Fi": "📶",
  "Pet Friendly": "🐾",
  "Kids Friendly": "👶",
  "Wheelchair Access": "♿",
  AC: "❄️",
  "Near School": "🏫",
  "Near Hospital": "🏥",
  "Public Transport": "🚌",

  // Build Project
  "Architect Needed": "📐",
  "Contractor Needed": "👷",
  "Interior Needed": "🛋️",
  "Material Supply Needed": "🏗️",
  "Legal Permission Help": "⚖️",
  "Vastu Preference": "🧘",
  "Eco Friendly": "🌿",
  "Solar Ready": "☀️",
  "Rainwater Harvesting": "🌧️",
  "Smart Home": "🏠",
  "Project Management Needed": "📋",

  // Hotel / B&B
  TV: "📺",
  Housekeeping: "🧹",
  Laundry: "🧺",
  Meals: "🍽️",
  "Hot Water": "♨️",
  Reception: "🛎️",
  "Family Friendly": "👨‍👩‍👧‍👦",
  Breakfast: "🍳",
  "Kitchen Access": "👨‍🍳",
  "Private Room": "🔑",
  "Shared Space": "🤝",
  "Host On Property": "🏠",

  // PG / Hostel
  Warden: "👮",
  "Students Allowed": "🎓",
  "Professionals Allowed": "💼",
  "Women Only": "👩",
  "Men Only": "👨",

  // Service
  "24/7 Support": "📞",
  "Emergency Response": "🆘",
  "Certified Staff": "📜",
  "GST Billing": "🧾",
  "Home Visit": "🏠",
  Warranty: "🛡️",
  "Same Day Service": "⚡",
  "Digital Payments": "📱",
  "On-call Consultation": "📞",
};

const typeEmojiMap: Record<string, string> = {
  "Apartment": "🛋️ 🖥️ 🛏️",
  "Villa": "🏡 🌹 🌳",
  "Commercial": "🏢",
  "Land / Plot": "🌾 📍",
  "Ready": "✅",
  "Under construction": "🚧",
  "Available soon": "🔑",
  "Occupied / enquire": "📌",
  "Clear title": "📄",
  "Loan active": "🏦",
  "Documents pending": "🧾",
  "Title under dispute": "⚖️ ⚠️",
  "Total Price": "💰 🏷️",
  "Monthly rent": "📅 🏠",
  "Monthly lease": "📅 🏠",
  "Yearly lease": "📆 🏢",
  "Lease premium": "💰 📄",
  "Per day": "☀️ 📆",
  "Starting From": "₹ 🟢",
  "1 year": "1️⃣ 📆",
  "2 years": "2️⃣ 📆",
  "5 years": "5️⃣ 📆",
  "10 years": "🔟 📆",
  "Custom": "✍️ 📆",
  "New Construction": "🚧",
  "Renovation": "🛠️",
  "Interior + Build": "🛋️",
  "Turnkey Project": "🔑",
  "Boundary Wall": "🧱",
  "Farmhouse Build": "🏡",
  "Commercial Construction": "🏢",
  "Budget Hotel": "🏨",
  "Business Hotel": "🏢",
  "Boutique Hotel": "✨",
  "Resort": "🏖️",
  "Lodge": "🏡",
  "Homestay": "🏡",
  "Guest House": "🛌",
  "Private Room": "🔑",
  "Holiday Home": "🏖️",
  "Girls PG": "👩",
  "Boys PG": "👨",
  "Co-living": "🤝",
  "Student Hostel": "🎓",
  "Working Professionals PG": "💼",
  "Plumbing": "🪠",
  "Electrical": "⚡",
  "Cleaning": "🧹",
  "Appliance Repair": "🛠️",
  "Property Management": "📋",
  "Legal Help": "⚖️",
  "Taxi / Travel": "🚕",
  "Furniture Rental": "🛋️",
};

function VisualChoiceCard({
  label,
  emoji,
  selected,
  onClick,
}: {
  label: string;
  emoji: string;
  selected: boolean;
  onClick: () => void;
}) {
  return (
    <button
      type="button"
      onClick={onClick}
      className={`group relative flex flex-col items-center justify-center rounded-[1.25rem] border px-2 py-3 text-center transition-all duration-300 min-h-[80px] ${
        selected
          ? "border-emerald-500/40 bg-emerald-50/70 shadow-sm ring-1 ring-emerald-500/10"
          : "border-slate-200/60 bg-white/60 hover:border-emerald-200/50 hover:bg-white/90"
      }`}
    >
      <div className="mb-1.5 flex items-center justify-center whitespace-nowrap transition-transform duration-300 group-hover:scale-110">
        <span className="text-lg leading-none">{emoji}</span>
      </div>
      <div className="w-full">
        <h4 className={`text-[10px] font-black uppercase tracking-wider leading-tight ${selected ? "text-emerald-900" : "text-slate-800"}`}>
          {label}
        </h4>
      </div>
      {selected && (
        <div className="absolute right-2 top-2">
          <div className="flex h-4 w-4 items-center justify-center rounded-full bg-emerald-500 text-white shadow-sm ring-2 ring-white">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="4" strokeLinecap="round" strokeLinejoin="round" className="h-2 w-2">
              <polyline points="20 6 9 17 4 12" />
            </svg>
          </div>
        </div>
      )}
    </button>
  );
}

const saleContextGroups = [
  {
    label: "Possession",
    options: [
      { label: "Immediate", emoji: "⚡🔑🏠" },
      { label: "Soon", emoji: "⏳🔑🏠" },
      { label: "Under construction", emoji: "🚧🏗️🏠" },
      { label: "Discuss", emoji: "💬📅🤝" },
    ],
  },
  {
    label: "Condition",
    options: [
      { label: "New", emoji: "✨🏠🎆" },
      { label: "Well kept", emoji: "🧹🏠✨" },
      { label: "Needs work", emoji: "🔧🏠🧱" },
      { label: "As-is", emoji: "📌🏠📝" },
    ],
  },
  {
    label: "Sale reason",
    options: [
      { label: "Relocating", emoji: "📦🚚🏠" },
      { label: "Upgrading", emoji: "⬆️🏠✨" },
      { label: "Investment exit", emoji: "📈💼🚪" },
      { label: "Other", emoji: "✍️💬🏠" },
    ],
  },
  {
    label: "Visit readiness",
    options: [
      { label: "Ready for visit", emoji: "✅🚪🏠" },
      { label: "By appointment", emoji: "📞📅🚪" },
      { label: "After discussion", emoji: "💬🤝🚪" },
    ],
  },
];

const rentContextGroups = [
  {
    label: "Available from",
    options: [
      { label: "Immediate", emoji: "⚡🟢🏠" },
      { label: "This month", emoji: "📅🟢🏠" },
      { label: "Next month", emoji: "📅➡️🏠" },
      { label: "Flexible", emoji: "🔄📅🤝" },
    ],
  },
  {
    label: "Furnishing status",
    options: [
      { label: "Unfurnished", emoji: "🏠⬜🧱" },
      { label: "Semi-furnished", emoji: "🛋️➕⬜" },
      { label: "Fully furnished", emoji: "🛋️🛏️🛁" },
    ],
  },
  {
    label: "Preferred stay",
    options: [
      { label: "Short term", emoji: "⏱️🏠📦" },
      { label: "Long term", emoji: "🗓️🏠🔒" },
      { label: "Flexible", emoji: "🔄🏠🤝" },
    ],
  },
  {
    label: "Visit preference",
    options: [
      { label: "Any day", emoji: "📅✅🚪" },
      { label: "Weekends", emoji: "🌤️📅🚪" },
      { label: "By appointment", emoji: "📞📅🚪" },
    ],
  },
  {
    label: "Owner availability",
    options: [
      { label: "Owner managed", emoji: "👤🏠🔑" },
      { label: "Navaxi managed", emoji: "👔🏠🔑" },
      { label: "Caretaker available", emoji: "🧑‍🔧🏠🔑" },
    ],
  },
];

const leaseContextGroups = [
  {
    label: "Renewal",
    options: [
      { label: "Possible", emoji: "🔁📄✅" },
      { label: "Not sure", emoji: "❔🔁📄" },
      { label: "No", emoji: "🚫🔁📄" },
    ],
  },
  {
    label: "Escalation",
    options: [
      { label: "Fixed", emoji: "📌₹📄" },
      { label: "Yearly increase", emoji: "📈₹📆" },
      { label: "Discuss", emoji: "💬₹🤝" },
    ],
  },
  {
    label: "Usage clarity",
    options: [
      { label: "Residential", emoji: "🏠👨‍👩‍👧‍👦✅" },
      { label: "Commercial", emoji: "🏢💼✅" },
      { label: "Storage", emoji: "📦🏠🔒" },
      { label: "Other", emoji: "✍️📄🤝" },
    ],
  },
];

const highlightOptions: Record<string, string[]> = {
  Sale: [
    "Ready possession",
    "Good investment potential",
    "Road access",
    "Peaceful area",
    "Near market",
    "Near school/college",
    "Renovation potential",
    "Documents ready",
    "Good ventilation",
    "Open view",
  ],
  Rent: [
    "Easy move-in",
    "Quiet area",
    "Good ventilation",
    "Near transport",
    "Near workplace area",
    "Near market",
    "Good for long stay",
    "Good for working professionals",
    "Family-sized space",
    "Low-maintenance living",
  ],
  Lease: [
    "Long-term use",
    "Business-friendly location",
    "Road access",
    "Suitable for office",
    "Suitable for storage",
    "Suitable for showroom",
    "Renewal possible",
    "Flexible discussion",
    "Stable location",
    "Good frontage",
  ],
};

const localRequirementOptions: Record<string, string[]> = {
  Sale: [
    "Property easy to locate",
    "Road access clear",
    "Documents available for review",
    "Owner/authorized person available",
    "Site visit by appointment",
    "Local approval may be needed",
    "Mutation/tax record check needed",
    "Loan/NOC discussion needed",
  ],
  Rent: [
    "Building/society rules apply",
    "Visit by appointment",
    "Owner approval needed",
    "Caretaker coordinates access",
    "Move-in timing to discuss",
    "Usage rules apply",
    "Quiet-hours/building rules",
    "Documents required before move-in",
  ],
  Lease: [
    "Usage must be discussed",
    "Local approval may be needed",
    "Signage/display rules may apply",
    "Loading/access timing applies",
    "Power/load requirements to discuss",
    "Long-term document review needed",
    "Renewal terms to discuss",
    "Site visit required",
  ],
};

function ListPropertyContent() {
  const searchParams = useSearchParams();
  const isRestore = searchParams.get("restore") === "1";

  const [activeStep, setActiveStep] = useState(0);
  const [submittedFinal, setSubmittedFinal] = useState(false);
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [submitError, setSubmitError] = useState<string | null>(null);
  const [showSubmissionRecord, setShowSubmissionRecord] = useState(false);

  const [isEditMode, setIsEditMode] = useState(false);
  const [editingListingId, setEditingListingId] = useState<string | null>(null);
  const [isFetchingListing, setIsFetchingListing] = useState(false);
  const [constructionPopup, setConstructionPopup] = useState<{
    show: boolean;
    type: "admin" | "account";
  }>({ show: false, type: "admin" });

  useEffect(() => {
    const editId = searchParams.get("editListingId");
    if (editId) {
      setIsEditMode(true);
      setEditingListingId(editId);
      loadListingForEdit(editId);
    }
  }, [searchParams]);

  async function loadListingForEdit(id: string) {
    setIsFetchingListing(true);
    try {
      const listing = await getListing(id);
      if (listing && listing.listing_snapshot) {
        prefillForm(listing.listing_snapshot as unknown as IntakeListing);
      }
    } catch (err) {
      console.error("Failed to fetch listing for edit", err);
    } finally {
      setIsFetchingListing(false);
    }
  }

  function prefillForm(data: IntakeListing) {
    if (!data) return;
    
    if (data.dimension) setDimension(data.dimension);
    if (data.city) setCity(data.city);
    if (data.purpose) setPurpose(data.purpose);
    if (data.subcategory) setSubcategory(data.subcategory);
    if (data.title) setTitle(data.title);
    if (data.locality) setLocation(data.locality);
    else if ((data as any).location) setLocation((data as any).location);
    if (data.address) setAddress(data.address);
    if (data.landmark) setLandmark(data.landmark);
    if (data.pinCode) setPinCode(data.pinCode);
    if (data.city) setCity(data.city);
    if (data.state) setState(data.state);
    if (data.googlePin) setGooglePin(data.googlePin);
    if (data.type) setType(data.type);
    if (data.status) setStatus(data.status);
    if (data.legalStatus) setLegalStatus(data.legalStatus);
    if (data.price) setPrice(data.price);
    if (data.priceUnit) setPriceUnit(data.priceUnit);
    if (data.isNegotiable !== undefined) setIsNegotiable(data.isNegotiable);
    if (data.propertyArea) setPropertyArea(data.propertyArea);
    if (data.areaAccuracy) setAreaAccuracy(data.areaAccuracy);
    
    if (data.leaseTenure) {
       const preDefined = ["1 year", "2 years", "5 years", "10 years"];
       if (preDefined.includes(data.leaseTenure)) {
         setLeaseTenure(data.leaseTenure);
       } else {
         setLeaseTenure("Custom");
         setCustomLeaseTenure(data.leaseTenure);
       }
    }

    if (data.projectBudget) setProjectBudget(data.projectBudget);
    if (data.constructionType) setConstructionType(data.constructionType);
    if (data.projectStartDate) setProjectStartDate(data.projectStartDate);
    if (data.targetCompletionDate) setTargetCompletionDate(data.targetCompletionDate);
    if (data.landStatus) setLandStatus(data.landStatus);

    if (data.counts) setCounts(data.counts);
    if (data.features) setFeatures(data.features);
    
    if (data.imagePreviews) setImagePreviews(data.imagePreviews);
    if (data.video && !data.video.startsWith("blob:")) setVideo(data.video);

    if (data.description) setDescription(data.description);
    if (data.descriptionHighlights) setDescriptionHighlights(data.descriptionHighlights);
    if (data.localRequirementSelections) setLocalRequirementSelections(data.localRequirementSelections);
    if (data.localContext) setLocalContext(data.localContext);
    if (data.contextSelections) setContextSelections(data.contextSelections);
    if (data.legalNote) setLegalNote(data.legalNote);

    if (data.ownershipDetails) setOwnershipDetails(data.ownershipDetails);
    if (data.ownerTiming) setOwnerTiming(data.ownerTiming);
    if (data.pocDetails) setPocDetails(data.pocDetails);
    if (data.authorityDetails) setAuthorityDetails(data.authorityDetails);
    
    if (data.needsConsultantHelp !== undefined) setNeedsConsultantHelp(data.needsConsultantHelp);
    if (data.auctionRequested !== undefined) setAuctionRequested(data.auctionRequested);
    
    setAgreementAccepted(true);
  }

  // Helpers
  const RecordSection = ({ title, children, className = "" }: { title: string; children: React.ReactNode; className?: string }) => (
    <div className={`mb-8 ${className}`}>
      {title && <h3 className="mb-4 border-b border-slate-50 pb-1.5 text-[10px] font-black uppercase tracking-[0.2em] text-slate-400">{title}</h3>}
      <div className="grid grid-cols-1 gap-x-8 gap-y-4 sm:grid-cols-2">
        {children}
      </div>
    </div>
  );

  const RecordRow = ({ label, value, isFullWidth = false }: { label: string; value: any; isFullWidth?: boolean }) => (
    <div className={`${isFullWidth ? "sm:col-span-2" : ""} flex flex-col gap-1`}>
      <span className="text-[9px] font-black uppercase tracking-widest text-slate-400">{label}</span>
      <div className="text-[12px] font-semibold leading-relaxed text-slate-900">
        <SafeDisplay value={value} />
      </div>
    </div>
  );

  const RecordMiniCard = ({ label, value }: { label: string; value: string }) => (
    <div className="flex flex-col justify-center rounded-xl border border-slate-100 bg-slate-50/80 p-3">
      <span className="mb-1 line-clamp-1 block text-[7px] font-black uppercase tracking-widest text-slate-400">{label}</span>
      <span className="text-lg font-black leading-none text-slate-900">{value}</span>
    </div>
  );

  const DeclarationBlock = ({ title, content }: { title: string; content: string }) => (
    <div className="rounded-2xl border border-slate-100 bg-slate-50/50 p-4">
      <h4 className="mb-1 text-[9px] font-black uppercase tracking-[0.2em] text-slate-900">{title}</h4>
      <p className="text-[10px] font-bold leading-relaxed text-slate-400">{content}</p>
    </div>
  );

  const SafeDisplay = ({ value, fallback = "Not provided" }: { value: any; fallback?: string }) => {
    if (value === undefined || value === null || value === "" || (Array.isArray(value) && value.length === 0) || (typeof value === "object" && Object.keys(value).length === 0)) {
      return <span className="italic text-slate-400 font-medium">{fallback}</span>;
    }
    if (typeof value === "boolean") {
      return <span>{value ? "Yes" : "No"}</span>;
    }
    return <span>{value}</span>;
  };

  const stagePillRefs = useRef<Array<HTMLElement | null>>([]);
  const [agreementAccepted, setAgreementAccepted] = useState(false);
  const [showAgreementDetails, setShowAgreementDetails] = useState(false);

  const [dimension, setDimension] = useState<ListingDimension>("Property");
  const [purpose, setPurpose] = useState("");
  const [subcategory, setSubcategory] = useState("");

  const [title, setTitle] = useState("");
  const [location, setLocation] = useState("");
  const [address, setAddress] = useState("");
  const [landmark, setLandmark] = useState("");
  const [pinCode, setPinCode] = useState("");
  const [city, setCity] = useState("");
  const [state, setState] = useState("");
  const [googlePin, setGooglePin] = useState("");
  const [googlePinNeedsHelp, setGooglePinNeedsHelp] = useState(false);
  const [type, setType] = useState("");
  const [status, setStatus] = useState("");
  const [legalStatus, setLegalStatus] = useState("");
  const [price, setPrice] = useState("");
  const [priceUnit, setPriceUnit] = useState("");
  const [isNegotiable, setIsNegotiable] = useState(false);
  const [leaseTenure, setLeaseTenure] = useState("");
  const [customLeaseTenure, setCustomLeaseTenure] = useState("");
  const [propertyArea, setPropertyArea] = useState("");
  const [areaAccuracy, setAreaAccuracy] = useState<"exact" | "approx">("exact");
  const [showVitalValidationMsg, setShowVitalValidationMsg] = useState(false);

  const isVitalInfoComplete = useMemo(() => {
    const hasStatus = status.trim().length > 0;
    const hasLegalStatus = legalStatus.trim().length > 0;
    const hasArea = propertyArea.trim().length > 0 && parseFloat(propertyArea) > 0;
    const hasPrice = price.trim().length > 0 && parseFloat(price.replace(/[^0-9.]/g, "")) > 0;
    const hasPinCode = pinCode.trim().length > 0;
    const hasGooglePin = googlePin.trim().length > 0 || googlePinNeedsHelp;
    return hasStatus && hasLegalStatus && hasArea && hasPrice && hasPinCode && hasGooglePin;
  }, [status, legalStatus, propertyArea, price, pinCode, googlePin, googlePinNeedsHelp]);

  const [areaPriceUnit, setAreaPriceUnit] = useState("Sq ft");
  const [otherAreaUnit, setOtherAreaUnit] = useState("");

  const [projectBudget, setProjectBudget] = useState("");
  const [constructionType, setConstructionType] = useState("");
  const [projectStartDate, setProjectStartDate] = useState("");
  const [targetCompletionDate, setTargetCompletionDate] = useState("");
  const [landStatus, setLandStatus] = useState("");

  const [counts, setCounts] = useState<Record<string, number>>({});
  const [features, setFeatures] = useState<Record<string, boolean>>({});

  const [images, setImages] = useState<string[]>([]);
  const [imagePreviews, setImagePreviews] = useState<string[]>([]);
  const [video, setVideo] = useState("");
  const [description, setDescription] = useState("");
  const [descriptionHighlights, setDescriptionHighlights] = useState<Record<string, boolean>>({});
  const [localRequirementSelections, setLocalRequirementSelections] = useState<Record<string, boolean>>({});
  const [localContext, setLocalContext] = useState("");
  const [contextSelections, setContextSelections] = useState<Record<string, string>>({});
  const [legalNote, setLegalNote] = useState("");

  const [contactName, setContactName] = useState("");
  const [contactPhone, setContactPhone] = useState("");
  const [contactRole, setContactRole] = useState("Owner");
  const [needsConsultantHelp, setNeedsConsultantHelp] = useState(false);
  const [auctionRequested, setAuctionRequested] = useState(false);

  const [ownershipDetails, setOwnershipDetails] = useState({
    listedUnder: "",
    ownerAddress: "",
    ownerPhone: "",
    channels: { whatsapp: false, telegram: false, signal: false, calls: false, sms: false },
    preference: "Official communication number" as "Official communication number" | "Do not contact owner directly",
  });
  const [activeContactTab, setActiveContactTab] = useState<"owner" | "poc">("owner");
  const [ownerTiming, setOwnerTiming] = useState({
    bestTime: { morning: false, afternoon: false, evening: false, night: false, businessHours: false, flexible: false },
    availableDays: { weekdays: false, weekends: false, anyDay: false },
    callbackDate: "",
    callbackTime: "",
    callbackDays: [] as string[],
    callbackTimeRange: { start: "09:00", end: "18:00" },
  });
  const [pocDetails, setPocDetails] = useState({
    isSameAsOwner: true,
    isSelf: false,
    channels: { whatsapp: false, telegram: false, signal: false, calls: false, sms: false },
    bestTime: { morning: false, afternoon: false, evening: false, night: false, businessHours: false, flexible: false },
    availableDays: { weekdays: false, weekends: false, anyDay: false },
    callbackDate: "",
    callbackTime: "",
    callbackDays: [] as string[],
    callbackTimeRange: { start: "09:00", end: "18:00" },
  });
  const [authorityDetails, setAuthorityDetails] = useState({
    onBehalfOfOwner: false,
    forOrganization: false,
    organizationName: "",
    needsInvestigation: false,
  });

  useEffect(() => {
    if (pocDetails.isSameAsOwner) {
      setContactName(ownershipDetails.listedUnder);
      setContactPhone(ownershipDetails.ownerPhone);
    }
  }, [pocDetails.isSameAsOwner, ownershipDetails.listedUnder, ownershipDetails.ownerPhone]);

  const [verificationStatus, setVerificationStatus] =
    useState<VerificationStatus>("Draft");
  const [missingFields, setMissingFields] = useState<string[]>([]);
  const [submittedId, setSubmittedId] = useState("");
  const [supportTicketMessage, setSupportTicketMessage] = useState("");
  const [isAuthReady, setIsAuthReady] = useState(false);
  const [isSignedIn, setIsSignedIn] = useState(false);

  const isSubmissionRecord = showSubmissionRecord;

  useEffect(() => {
    if (isSubmissionRecord) {
      document.body.style.overflow = "auto";
    } else {
      document.body.style.overflow = "hidden";
    }
    return () => {
      document.body.style.overflow = "";
    };
  }, [isSubmissionRecord]);

  useEffect(() => {
    if (isRestore && typeof window !== "undefined") {
      const saved = window.sessionStorage.getItem("navaxi_listing_restore_state");
      if (saved) {
        try {
          const parsed = JSON.parse(saved);
          if (parsed.activeStep !== undefined) setActiveStep(parsed.activeStep);
          if (parsed.dimension) setDimension(parsed.dimension);
          if (parsed.city) setCity(parsed.city);
          if (parsed.agreementAccepted !== undefined) setAgreementAccepted(parsed.agreementAccepted);
          if (parsed.propertyArea) setPropertyArea(parsed.propertyArea);
          if (parsed.contextSelections) setContextSelections(parsed.contextSelections);
          if (parsed.descriptionHighlights) setDescriptionHighlights(parsed.descriptionHighlights);
          if (parsed.localRequirementSelections) setLocalRequirementSelections(parsed.localRequirementSelections);
        } catch (e) {
          console.error("Failed to restore listing state", e);
        }
      }
    }
  }, [isRestore]);

  const currentPurposeOptions = purposeOptions[dimension];
  const currentSubcategoryOptions = subcategoryOptions[dimension];
  const currentTypeOptions = typeOptions[dimension];
  const currentStatusOptions = statusOptions[dimension];
  const currentPriceUnits = useMemo(() => {
    if (dimension === "Property" || dimension === "Residential" || dimension === "Commercial" || dimension === "Build Project" || dimension === "Hotel" || dimension === "B&B" || dimension === "PG / Hostel") {
      return ["Total Price", "Starting From"];
    }
    return priceUnits[dimension] || [];
  }, [dimension, purpose]);

  useEffect(() => {
    if ((dimension === "Property" || dimension === "Residential" || dimension === "Commercial") && purpose && currentPriceUnits.length > 0) {
      if (!currentPriceUnits.includes(priceUnit)) {
        setPriceUnit(currentPriceUnits[0]);
      }
    }
  }, [purpose, dimension, currentPriceUnits, priceUnit]);

  const UNIVERSAL_FEATURES = [
    "Parking", "Lift", "Power Backup", "Water Supply", "Security", "CCTV", "Wi-Fi",
    "Fire Safety", "Wheelchair Access", "Garden", "Balcony", "Pet Friendly", "Kids Friendly",
    "AC", "Public Transport", "Near School", "Near Hospital", "Solar Ready",
    "Rainwater Harvesting", "Smart Home", "Eco Friendly"
  ];

  const spatialFieldsBySubcategory: Record<string, string[]> = {
    "Apartment": ["Bedrooms", "Living Room", "Kitchen", "Bathrooms", "Balcony", "Parking", "Floor", "Total floors"],
    "Studio Apartment": ["Bedrooms", "Living Room", "Kitchen", "Bathrooms", "Balcony", "Parking", "Floor"],
    "Penthouse": ["Bedrooms", "Living Room", "Kitchen", "Bathrooms", "Balcony", "Terrace", "Parking", "Floor", "Total floors"],
    "Terrace Apartment": ["Bedrooms", "Living Room", "Kitchen", "Bathrooms", "Terrace", "Balcony", "Parking", "Floor"],
    "Independent House": ["Bedrooms", "Living Room", "Kitchen", "Bathrooms", "Balcony", "Garden", "Parking", "Floors"],
    "Independent Building": ["Units", "Bedrooms", "Living Room", "Kitchen", "Bathrooms", "Parking", "Floors", "Total floors"],
    "Villa": ["Bedrooms", "Living Room", "Kitchen", "Bathrooms", "Garden", "Parking", "Floors"],
    "Farmhouse": ["Bedrooms", "Living Room", "Kitchen", "Bathrooms", "Garden", "Outdoor Area", "Parking", "Floors"],
    "Gated Society": ["Bedrooms", "Living Room", "Kitchen", "Bathrooms", "Balcony", "Parking", "Floor", "Total floors"],
    "Residential Plot": ["Total area", "Plot frontage", "Road width"],
    "PG / Hostel": ["Total Rooms", "Available Rooms", "Beds", "Attached Bathrooms", "Common Bathrooms", "Kitchen Access", "Shared Spaces"],
    "Service Apartment": ["Bedrooms", "Living Room", "Kitchen", "Bathrooms", "Balcony", "Parking", "Floor"],
    "Guest House": ["Total Rooms", "Available Rooms", "Living Room", "Attached Bathrooms", "Common Bathrooms", "Dining Capacity", "Parking"],
    "Homestay": ["Bedrooms", "Living Room", "Kitchen Access", "Bathrooms", "Shared Spaces", "Outdoor Area", "Parking"],
    "Office Space": ["Work Zones", "Cabins", "Conference Rooms", "Reception", "Washrooms", "Pantry", "Parking", "Floor"],
    "Shop": ["Shop Area", "Frontage", "Washrooms", "Storage", "Parking", "Floor"],
    "Showroom": ["Showroom Area", "Frontage", "Display Zones", "Washrooms", "Storage", "Parking", "Floor"],
    "Warehouse": ["Total area", "Storage", "Loading Bays", "Washrooms", "Parking", "Ceiling Height"],
    "Factory": ["Total area", "Work Zones", "Storage", "Loading Bays", "Washrooms", "Parking", "Ceiling Height"],
    "Coaching / Teaching Space": ["Classrooms", "Reception", "Washrooms", "Staff Room", "Parking", "Floor"],
    "Clinic": ["Rooms", "Reception", "Washrooms", "Waiting Area", "Parking", "Floor"],
    "Restaurant / Cafe": ["Dining Capacity", "Kitchen", "Washrooms", "Storage", "Outdoor Area", "Parking"],
    "Commercial Building": ["Units", "Work Zones", "Washrooms", "Parking", "Floors", "Total floors"],
    "Co-working Space": ["Work Zones", "Cabins", "Conference Rooms", "Reception", "Washrooms", "Pantry", "Parking"],
    "Industrial Space": ["Total area", "Work Zones", "Storage", "Loading Bays", "Washrooms", "Parking", "Ceiling Height"],
    "Commercial Plot": ["Total area", "Plot frontage", "Road width"],
    "School / Institute": ["Classrooms", "Staff Room", "Reception", "Washrooms", "Outdoor Area", "Parking"],
    "Storage Space": ["Storage", "Loading Bays", "Total area", "Washrooms", "Parking"],
  };

  const currentSpatialFields = (subcategory && spatialFieldsBySubcategory[subcategory]) 
    ? spatialFieldsBySubcategory[subcategory] 
    : (spatialFields[dimension] || []);

  const currentFeatureFields = useMemo(() => {
    const domainFeatures = featureFields[dimension] || [];
    return Array.from(new Set([...UNIVERSAL_FEATURES, ...domainFeatures]));
  }, [dimension]);
  const imageCount = images.length;
  const requiredCountLabel = (dimension === "Property" || dimension === "Residential" || dimension === "Commercial" || dimension === "Build Project")
    ? "Bedrooms"
    : (currentSpatialFields[0] || "Units");
  const requiredCountValue = counts[requiredCountLabel] || 0;

  const missingRequiredFields = useMemo(() => {
    const missing: string[] = [];

    if (!purpose.trim()) missing.push("Purpose");
    if (!dimension) missing.push("Listing type");
    if (!subcategory.trim()) missing.push("Subcategory");
    if (!title.trim()) missing.push("Title");
    if (!city.trim()) missing.push("City");
    if (!pinCode.trim()) missing.push("Pin code");
    if (!price.trim()) missing.push("Price");

    return missing;
  }, [
    purpose,
    dimension,
    subcategory,
    title,
    city,
    pinCode,
    price,
  ]);

  const stageChecks = [
    agreementAccepted,
    Boolean(purpose && dimension && subcategory),
    Boolean(title && address && pinCode && city && state && status && legalStatus && propertyArea && price),
    Boolean(projectBudget || dimension !== "Build Project"),
    requiredCountValue > 0,
    Object.values(features).some(Boolean),
    imageCount >= 2,
    Boolean(description || localContext || Object.values(descriptionHighlights).some(Boolean)),
    Boolean(legalStatus || legalNote),
    Boolean(contactName && contactPhone),
    verificationStatus !== "Draft",
  ];

  const progressPercent = Math.round(
    (stageChecks.filter(Boolean).length / stageChecks.length) * 100
  );

  const stepTitle = useMemo(() => {
    const base = slabSteps[activeStep].title;
    if (activeStep === 7 && dimension === "Property") {
      if (purpose === "Sale") return "Sale highlights";
      if (purpose === "Rent") return "Rental highlights";
      if (purpose === "Lease") return "Lease highlights";
      return "Highlights";
    }
    return base;
  }, [activeStep, dimension, purpose]);

  function updateCount(label: string, value: number) {
    setCounts((current) => ({ ...current, [label]: value }));
  }

  function updateFeature(label: string, value: boolean) {
    setFeatures((current) => ({ ...current, [label]: value }));
  }

  function handleFileChange(e: React.ChangeEvent<HTMLInputElement>) {
    const files = e.target.files;
    if (!files) return;

    const newUrls = Array.from(files).map((file) => URL.createObjectURL(file));

    if (e.target.accept.includes("video")) {
      setVideo(newUrls[0]); // Keep blob URL for immediate preview
      
      const file = files[0];
      const reader = new FileReader();
      reader.onloadend = () => {
        setVideo(reader.result as string);
      };
      reader.readAsDataURL(file);
    } else {
      setImages((prev) => [...prev, ...newUrls].slice(0, 10));
      
      // Also generate data URLs for previews (max 5)
      Array.from(files).forEach((file) => {
        if (imagePreviews.length < 5) {
          const reader = new FileReader();
          reader.onloadend = () => {
            setImagePreviews((prev) => {
              if (prev.length >= 5) return prev;
              return [...prev, reader.result as string];
            });
          };
          reader.readAsDataURL(file);
        }
      });
    }
    
    e.target.value = "";
  }

  function removeImage(index: number) {
    setImages((prev) => prev.filter((_, i) => i !== index));
    setImagePreviews((prev) => prev.filter((_, i) => i !== index));
  }

  function removeVideo() {
    setVideo("");
  }

  function saveListingState() {
    if (typeof window === "undefined") return;
    const state = {
      activeStep,
      dimension,
      city,
      agreementAccepted,
      propertyArea,
      contextSelections,
      descriptionHighlights,
      localRequirementSelections,
    };
    window.sessionStorage.setItem("navaxi_listing_restore_state", JSON.stringify(state));
  }

  function handleDimensionChange(nextDimension: ListingDimension) {
    setDimension(nextDimension);
    
    // Only reset purpose if it's invalid for the new dimension
    const validPurposes = (purposeOptions[nextDimension] || purposeOptions.Property).map(o => o.label);
    if (purpose && !validPurposes.includes(purpose)) {
      setPurpose("");
    }

    setSubcategory("");
    setType("");
    setStatus("");
    setPriceUnit("");
    setCounts({});
    setFeatures({});

    if (nextDimension === "Build Project") {
      saveListingState();
      window.location.href = "/build-project?from=list-property";
    }
  }

  useEffect(() => {
    let active = true;

    getCurrentSessionUser()
      .then((user) => {
        if (!active) return;
        setIsSignedIn(Boolean(user));
        setIsAuthReady(true);
      })
      .catch(() => {
        if (!active) return;
        setIsSignedIn(false);
        setIsAuthReady(true);
      });

    return () => {
      active = false;
    };
  }, []);

  useEffect(() => {
    stagePillRefs.current[activeStep]?.scrollIntoView({
      behavior: "smooth",
      block: "nearest",
      inline: "center",
    });
  }, [activeStep]);

  function goToStep(index: number) {
    setShowVitalValidationMsg(false);
    setActiveStep(Math.max(0, Math.min(slabSteps.length - 1, index)));
    window.scrollTo({ top: 0, behavior: "smooth" });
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
      locality: location,
      address,
      landmark,
      pinCode,
      state,
      googlePin,
      type,
      status,
      legalStatus,
      propertyArea,
      areaAccuracy,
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
      descriptionHighlights,
      contextSelections,
      localRequirementSelections,
      legalNote,
      isNegotiable,
      leaseTenure: leaseTenure === "Custom" ? customLeaseTenure : leaseTenure,
      images,
      imagePreviews,
      video,
      counts,
      features,
      needsConsultantHelp,
      auctionRequested,
      verificationStatus: statusValue,
      missingFields: missing,
      ownershipDetails,
      ownerTiming,
      pocDetails,
      authorityDetails,
    };

    const previousListings = readArray<IntakeListing>(UNIVERSAL_LISTINGS_KEY);
    
    // Create a lightweight version for local storage cache to avoid QuotaExceededError
    // We strip base64/data:image strings and blob URLs.
    const lightweightRecord = {
      ...record,
      images: [],
      imagePreviews: (record.imagePreviews || []).filter(src => src && !src.startsWith("data:") && !src.startsWith("blob:")).slice(0, 1),
      video: (record.video && (record.video.startsWith("data:") || record.video.startsWith("blob:"))) ? "" : record.video,
    };

    const nextListings = [lightweightRecord, ...previousListings.filter((item) => item.id !== id)];

    writeArray(UNIVERSAL_LISTINGS_KEY, nextListings);
    setSubmittedId(id);

    return record;
  }

  async function uploadListingMedia(file: File, folder: string, listingId: string): Promise<{ storagePath: string; publicUrl: string }> {
    const { getSupabaseBrowserClient } = await import("@/lib/supabaseBrowserClient");
    const supabase = getSupabaseBrowserClient();
    const storagePath = `listings/${listingId}/${folder}/${Date.now()}-${file.name.replace(/[^a-zA-Z0-9.-]/g, "_")}`;
    
    const { data, error } = await supabase.storage
      .from("property-media")
      .upload(storagePath, file, {
        contentType: file.type,
        upsert: true,
      });

    if (error) throw error;
    
    const { data: publicUrlData } = supabase.storage
      .from("property-media")
      .getPublicUrl(storagePath);
      
    return { storagePath, publicUrl: publicUrlData.publicUrl };
  }

  async function saveDraft() {
    setIsSubmitting(true);
    setSupportTicketMessage("");
    try {
      const user = await getCurrentSessionUser();
      const record = createListingRecord("Draft", missingRequiredFields);
      const cleanImagePreviews = imagePreviews.filter(src => src && src.startsWith("data:image")).slice(0, 5);
      const cleanSnapshot = {
        ...record,
        media: { imagePreviews: cleanImagePreviews, video: video.startsWith("blob:") ? "" : video },
        images: [],
        imagePreviews: cleanImagePreviews,
      };

      const payload = {
        userId: user?.id,
        submitterEmail: user?.email || ownershipDetails.ownerPhone,
        title,
        category: dimension,
        purpose,
        city,
        locality: location,
        address,
        pinCode,
        price,
        snapshot: cleanSnapshot as unknown as Record<string, unknown>,
      };

      let savedId = editingListingId;
      if (isEditMode && savedId) {
        await updateListing(savedId, payload);
      } else {
        const saved = await saveListing(payload);
        savedId = saved.id;
        setEditingListingId(saved.id);
        setIsEditMode(true);
      }
      
      const { getSupabaseBrowserClient } = await import("@/lib/supabaseBrowserClient");
      const supabase = getSupabaseBrowserClient();
      await supabase.from("listings").update({
        listing_status: "draft",
        admin_verification_status: "pending",
        public_demo_visible: false
      }).eq("id", savedId);

      setVerificationStatus("Draft");
      setMissingFields(missingRequiredFields);
      setSupportTicketMessage("Draft saved.");
    } catch (err: any) {
      console.error("Failed to save draft", err);
      setSupportTicketMessage(err.message || "Failed to save draft.");
    } finally {
      setIsSubmitting(false);
    }
  }

  async function submitForVerification() {
    const missing = missingRequiredFields;
    const nextStatus: VerificationStatus =
      missing.length > 0 ? "Missing Required Info" : "Consultant Verification Pending";

    createListingRecord(nextStatus, missing);
    setVerificationStatus(nextStatus);
    setMissingFields(missing);
    setSupportTicketMessage("");

    if (missing.length === 0) {
      setShowSubmissionRecord(true);
    }
  }
  function describeError(err: unknown): string {
    if (err instanceof Error) {
        // @ts-ignore
        const details = [err.message, err.code, err.details, err.hint].filter(Boolean).join(" | ");
        return details || err.toString();
    }
    if (typeof err === 'object' && err !== null) {
        return JSON.stringify(err);
    }
    return String(err);
  }

  function sanitizeListingSnapshotForSubmit(snapshot: any) {
    const cleaned = { ...snapshot };
    if (cleaned.media) {
      // Remove raw video data: base64, data:video, etc.
      if (typeof cleaned.media.video === 'string' && cleaned.media.video.startsWith("data:video/")) {
        cleaned.media.video = ""; 
      }
    }
    // Remove raw video field if it exists directly on snapshot
    if (typeof cleaned.video === 'string' && cleaned.video.startsWith("data:video/")) {
        cleaned.video = "";
    }
    return cleaned;
  }

  async function handleFinalSubmit() {
    setIsSubmitting(true);
    setSubmitError(null);

    try {
      const user = await getCurrentSessionUser();
      const listingId = submittedId || makeId("listing");
      
      const uploadedMedia = [];
      // Upload Images
      for (const imgData of imagePreviews) {
        if (imgData.startsWith("data:")) {
           const blob = await fetch(imgData).then(res => res.blob());
           const file = new File([blob], `image-${Date.now()}.jpg`, { type: blob.type });
           const { storagePath, publicUrl } = await uploadListingMedia(file, "images", listingId);
           uploadedMedia.push({ type: "image", storagePath, publicUrl, mimeType: file.type, sizeBytes: file.size });
        } else {
           uploadedMedia.push({ type: "image", publicUrl: imgData, storagePath: "", mimeType: "image/jpeg", sizeBytes: 0 });
        }
      }
      
      // Upload Video
      if (video && video.startsWith("data:video/")) {
        const blob = await fetch(video).then(res => res.blob());
        const file = new File([blob], `video-${Date.now()}.mp4`, { type: blob.type });
        const { storagePath, publicUrl } = await uploadListingMedia(file, "videos", listingId);
        uploadedMedia.push({ type: "video", storagePath, publicUrl, mimeType: file.type, sizeBytes: file.size });
      } else if (video && !video.startsWith("blob:")) {
        uploadedMedia.push({ type: "video", publicUrl: video, storagePath: "", mimeType: "video/mp4", sizeBytes: 0 });
      }

      const record = createListingRecord("Consultant Verification Pending", []);
      
      const cleanSnapshot = {
        ...record,
        media: {
          items: uploadedMedia,
          imagePreviews: [], // Deprecated
          video: "",
        },
        images: [],
        imagePreviews: [],
      };

      const payload = {
        userId: user?.id,
        submitterEmail: user?.email || ownershipDetails.ownerPhone,
        title,
        category: dimension,
        purpose,
        city,
        locality: location,
        address,
        pinCode,
        price,
        snapshot: cleanSnapshot as unknown as Record<string, unknown>,
      };

      if (isEditMode && editingListingId) {
        await updateListing(editingListingId, payload);
      } else {
        await saveListing(payload);
      }

      setSubmittedFinal(true);
    } catch (err: any) {
      console.error("Failed to submit listing:", err);
      const msg = describeError(err);
      
      if (msg.includes("schema cache") || msg.includes("relation \"listings\" does not exist")) {
        setSubmitError("Database table is not ready. Please check the listings table configuration.");
      } else {
        setSubmitError(`Submit failed: ${msg.substring(0, 100)}...`);
      }
    } finally {
      setIsSubmitting(false);
    }
  }

  async function createSupportTicket() {
    try {
      await saveCentralDemoLead({
        customer_name: contactName || title || "Listing support request",
        phone: contactPhone,
        requirement: "Listing intake / verification help requested",
        preferred_location: location || city,
        status: "Raw",
        source: "list_property_support",
        notes: `Support request for listing ${submittedId || "not-submitted-yet"}`,
        payload: {
          listingId: submittedId || "not-submitted-yet",
          createdAt: new Date().toISOString(),
          dimension,
          title,
          contactName,
          contactPhone,
          missingFields,
          needsConsultantHelp,
          isNegotiable,
          leaseTenure: leaseTenure === "Custom" ? customLeaseTenure : leaseTenure,
        },
      });
      setSupportTicketMessage("Support request submitted. Admin/consultant follow-up has been routed to Raw Leads Desk.");
    } catch (error) {
      const message = error instanceof Error ? error.message : "Unknown error";
      setSupportTicketMessage(`Could not submit support request: ${message}`);
    }
  }

  return (
    <main className="min-h-screen bg-slate-100 py-1 min-[390px]:py-1.5 sm:py-3 text-slate-950 overflow-x-hidden">
      <div className="hidden"><DemoWorkspaceNav /></div>
      
      <section className="mx-auto mt-0.5 min-[390px]:mt-1 sm:mt-2 max-w-[1400px] px-2 md:px-4 lg:px-6">
        {isEditMode && (
          <div className="mx-auto mb-4 max-w-5xl rounded-[2.35rem] bg-amber-50 p-4 shadow-sm ring-1 ring-amber-200 flex items-center justify-between">
            <div className="flex items-center gap-3">
              <span className="flex h-8 w-8 items-center justify-center rounded-full bg-amber-100 text-amber-600">
                <LineIcon name="service" className="h-4 w-4" />
              </span>
              <div>
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-amber-600">
                  Editing existing listing
                </p>
                <p className="text-[11px] font-bold text-amber-800">
                  Changes will be submitted for admin verification again.
                </p>
              </div>
            </div>
            {isFetchingListing && (
              <span className="text-[10px] font-black uppercase tracking-widest text-amber-400 animate-pulse">
                Loading data...
              </span>
            )}
          </div>
        )}
        {/* Good Construction Notice */}
        <div className="mx-auto w-full max-w-7xl px-4 pt-0.5 sm:pt-2 sm:px-6 max-[389px]:hidden">
          <p className="text-center text-xs font-semibold text-slate-500 dark:text-slate-400">
            This website is under construction.
          </p>
        </div>

        {isAuthReady && !isSignedIn && (
          <div className="mx-auto mb-4 max-w-5xl rounded-[2.35rem] bg-white p-6 shadow-sm ring-1 ring-slate-200">
            <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
              Listing access
            </p>
            <h1 className="mt-2 text-2xl font-black">Sign in to save listing</h1>
            <p className="mt-3 text-sm font-semibold leading-6 text-slate-500">
              You can start filling the form now, but please sign in or create an account to save your progress and submit for verification.
            </p>
            <div className="mt-5 flex flex-wrap gap-2">
              <Link
                href="/demo-accounts?next=/list-property"
                className="rounded-full bg-slate-950 px-5 py-3 text-sm font-black text-white"
              >
                Sign in
              </Link>
              <button
                onClick={() => setConstructionPopup({ show: true, type: "account" })}
                className="rounded-full bg-emerald-400 px-5 py-3 text-sm font-black text-slate-950 transition active:scale-95"
              >
                Create account
              </button>
            </div>
          </div>
        )}

        <div className="relative w-full">
          {/* Locked Step Container */}
          <div className="w-full">
            {!showSubmissionRecord && slabSteps.map((step, index) => {
              const stepAny = step as { title?: string; label?: string; short?: string; name?: string };
              const stepTitle = stepAny.title ?? stepAny.label ?? stepAny.short ?? stepAny.name ?? "";
              const isVerificationChecklistStep =
                stepTitle === "Verification Checklist" ||
                stepTitle === "Verify" ||
                index === slabSteps.length - 1;
              // We want scenes 0-9 to render. Index 10 is Checklist. 
              // We'll render Checklist inside the loop.
              return (
                <CrystalSlab
                  key={step.short}
                  active={activeStep === index}
                  isFinal={false}
                  header={(
                    <>
                      {/* ... Header content ... */}
                      <div className="relative flex items-center justify-between border-b border-slate-100/50 bg-slate-50/50 px-3 py-2 sm:px-6 sm:py-3 overflow-hidden">
                      <div
                        className="absolute inset-y-0 left-0 bg-emerald-400/15 transition-all duration-700 ease-in-out"
                        style={{ width: `${progressPercent}%`, borderRight: '1px solid rgba(16, 185, 129, 0.1)' }}
                      />
                      
                      <button
                        type="button"
                        disabled={activeStep === 0}
                        onClick={() => activeStep > 0 && goToStep(activeStep - 1)}
                        className={`relative z-10 group flex h-9 w-9 items-center justify-center rounded-full transition sm:h-11 sm:w-11 ${
                          activeStep === 0 ? "cursor-not-allowed opacity-10" : "hover:bg-emerald-50 text-slate-600 hover:text-emerald-600"
                        }`}
                      >
                        <LineIcon name="arrow-left" className="h-4 w-4 sm:h-5 sm:w-5" />
                      </button>
                      
                      <div className="relative z-10 flex-1 px-1 min-[390px]:px-2 flex items-center justify-center min-w-0">
                        <div className="flex w-full items-center justify-center gap-1.5 min-[390px]:gap-2">
                          <span className="w-8 min-[390px]:w-10 shrink-0 text-[10px] font-black uppercase tracking-tight text-emerald-600 sm:text-xs text-left">
                            {activeStep + 1}/{slabSteps.length}
                          </span>
                          <h2 className="flex-1 text-center text-[10px] font-black uppercase tracking-[0.12em] text-slate-800 sm:text-xs leading-tight">
                            {activeStep === 10 && showVitalValidationMsg && !isVitalInfoComplete ? (
                              <span className="text-amber-600 animate-in fade-in duration-300">
                                Checklist requirements not met.
                              </span>
                            ) : (
                              stepTitle
                            )}
                          </h2>
                          <span className="w-8 min-[390px]:w-10 shrink-0 text-[10px] font-black uppercase tracking-tight text-emerald-600 sm:text-xs text-right">
                            {progressPercent}%
                          </span>
                        </div>
                      </div>

                      <button
                        type="button"
                        disabled={activeStep === slabSteps.length - 1}
                        onClick={() => {
                          if (activeStep === 10 && !isVitalInfoComplete) {
                            setShowVitalValidationMsg(true);
                            return;
                          }
                          if (activeStep < slabSteps.length - 1) goToStep(activeStep + 1);
                        }}
                        className={`relative z-10 group flex h-9 w-9 items-center justify-center rounded-full transition sm:h-11 sm:w-11 ${
                          activeStep === slabSteps.length - 1 
                            ? "cursor-not-allowed opacity-10" 
                            : (activeStep === 10 
                                ? (isVitalInfoComplete 
                                    ? "bg-emerald-500 text-white hover:bg-emerald-600 shadow-md" 
                                    : "bg-amber-100 text-amber-600 ring-2 ring-amber-400/50 animate-pulse")
                                : "hover:bg-emerald-50 text-slate-600 hover:text-emerald-600")
                        }`}
                      >
                        <LineIcon name="arrow-right" className="h-4 w-4 sm:h-5 sm:w-5" />
                      </button>
                    </div>
                  </>
                )}
              >
                <div className="flex-1">
                  {index === 0 && (
                    <div className="flex flex-col items-center justify-center min-h-[280px] min-[390px]:min-h-[360px]">
                      <div className="text-center">
                        <h3 className="text-xl min-[390px]:text-2xl font-black">
                          All listings will be approved after ground-level verification.
                        </h3>
                        <p className="mx-auto mt-2 min-[390px]:mt-3 max-w-3xl text-xs min-[390px]:text-sm font-semibold leading-5 min-[390px]:leading-6 text-slate-600 dark:text-slate-300">
                          This protects users, owners, agents, service providers, and the platform.
                          A future platform agreement / small contract provision will live here.
                        </p>

                        {showAgreementDetails && (
                          <div className="mx-auto mt-3 min-[390px]:mt-4 max-w-2xl rounded-[2.35rem] border border-amber-200 bg-amber-50/85 p-3 min-[390px]:p-4 text-xs min-[390px]:text-sm font-semibold leading-5 min-[390px]:leading-6 text-amber-900 dark:border-amber-400/20 dark:bg-amber-400/10 dark:text-amber-100">
                            Verification can include phone confirmation, map/location checks,
                            document review, consultant follow-up, field visit, media standards,
                            and owner/platform agreement before public approval.
                          </div>
                        )}
                      </div>

                      <div className="mt-6 min-[390px]:mt-8 flex flex-wrap justify-center gap-2">
                        <button
                          type="button"
                          onClick={() => setAgreementAccepted((current) => !current)}
                          className={`rounded-full px-5 py-2.5 min-[390px]:py-3 text-xs min-[390px]:text-sm font-black transition ${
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
                          className="rounded-full border border-white/70 bg-white/75 px-5 py-2.5 min-[390px]:py-3 text-xs min-[390px]:text-sm font-black text-slate-700 transition hover:bg-white dark:border-white/10 dark:bg-white/5 dark:text-white"
                        >
                          Tell me more
                        </button>
                      </div>

                      {agreementAccepted && (
                        <div className="mt-8 flex justify-center pb-2">
                          <button
                            type="button"
                            onClick={() => goToStep(activeStep + 1)}
                            className="rounded-full bg-emerald-600 px-10 py-3 text-[12px] font-black uppercase tracking-wider text-white shadow-lg transition hover:bg-emerald-700"
                          >
                            Continue to Listing
                          </button>
                        </div>
                      )}
                    </div>
                  )}

                  {index === 1 && (
                    <div className="space-y-4">
                      <div className="space-y-3">
                        <h3 className="text-xs font-black uppercase tracking-[0.14em] text-slate-500 dark:text-slate-400">
                          Purpose
                        </h3>
                        <div className="grid grid-cols-2 gap-x-2 gap-y-1.5 sm:gap-4 md:grid-cols-4">
                          {currentPurposeOptions.map((option) => (
                            <DimensionCard
                              key={option.label}
                              option={option}
                              selected={purpose === option.label}
                              onClick={() => {
                                setPurpose(option.label);
                              }}
                            />
                          ))}
                        </div>
                      </div>

                      {purpose && (
                        <div className="space-y-3 animate-in fade-in slide-in-from-top-2 duration-300">
                          <h3 className="text-xs font-black uppercase tracking-[0.14em] text-slate-500 dark:text-slate-400">
                            Category
                          </h3>
                          <div className="grid grid-cols-2 gap-3 max-w-2xl">
                            <DimensionCard
                              option={{ label: "Residential", description: "Flats, houses, villas, plots", icon: "home" }}
                              selected={dimension === "Residential"}
                              onClick={() => {
                                if (dimension !== "Residential") {
                                  handleDimensionChange("Residential");
                                }
                              }}
                            />
                            <DimensionCard
                              option={{ label: "Commercial", description: "Offices, shops, warehouses", icon: "building" }}
                              selected={dimension === "Commercial"}
                              onClick={() => {
                                if (dimension !== "Commercial") {
                                  handleDimensionChange("Commercial");
                                }
                              }}
                            />
                          </div>
                        </div>
                      )}

                      {purpose && (dimension === "Residential" || dimension === "Commercial") && (
                        <div className="mt-6 animate-in fade-in slide-in-from-top-2 duration-300">
                          <label className={labelClass()}>{dimension} Type</label>
                          <div className="grid grid-cols-3 gap-2">
                            {(dimension === "Residential" ? RESIDENTIAL_SUBCATEGORIES : COMMERCIAL_SUBCATEGORIES).map((sub) => (
                              <button
                                key={sub}
                                onClick={() => {
                                  setSubcategory(sub);
                                  setType(sub);
                                }}
                                className={`group relative flex flex-col items-center justify-center rounded-2xl border p-2 text-center transition-all duration-300 min-h-[72px] ${
                                  subcategory === sub
                                    ? "border-emerald-500 bg-emerald-50 shadow-sm ring-1 ring-emerald-500/20"
                                    : "border-slate-100 bg-white/50 text-slate-600 hover:border-emerald-200 hover:bg-white"
                                }`}
                              >
                                <span className="mb-1 text-xl transition-transform group-hover:scale-110">
                                  {(dimension === "Residential" ? RESIDENTIAL_ICONS : COMMERCIAL_ICONS)[sub] || "🏢"}
                                </span>
                                <span className={`text-[9px] font-black uppercase tracking-tight leading-tight ${subcategory === sub ? "text-emerald-900" : "text-slate-800"}`}>
                                  {sub}
                                </span>
                                {subcategory === sub && (
                                  <div className="absolute right-1.5 top-1.5">
                                    <div className="flex h-3 w-3 items-center justify-center rounded-full bg-emerald-500 text-white shadow-sm ring-1 ring-white">
                                      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="4" strokeLinecap="round" strokeLinejoin="round" className="h-1.5 w-1.5">
                                        <polyline points="20 6 9 17 4 12" />
                                      </svg>
                                    </div>
                                  </div>
                                )}
                              </button>
                            ))}
                          </div>
                        </div>
                      )}

                      {purpose === "Short Stay" && (
                        <div className="mt-4 rounded-[2.35rem] border border-amber-200 bg-amber-50/85 p-4 text-center text-sm font-semibold leading-6 text-amber-900 dark:border-amber-400/20 dark:bg-amber-400/10 dark:text-amber-100">
                          Coming soon. This section is under construction.
                        </div>
                      )}
                    </div>
                  )}

                  {index === 2 && (
                    <div className="space-y-6">
                      <div className="grid gap-x-6 gap-y-3 md:grid-cols-2">
                        <div className="md:col-span-2">
                          <div className="flex items-center justify-between mb-1.5">
                            <label className={labelClass()}>Listing title</label>
                            <Link
                              href="/contact#consultation"
                              className="rounded-full bg-emerald-600 px-3 py-1.5 text-[10px] font-black uppercase tracking-wider text-white shadow-sm transition hover:bg-emerald-700"
                            >
                              Need consultation
                            </Link>
                          </div>
                          <input value={title} onChange={(event) => setTitle(event.target.value)} placeholder="Example: 2BHK near school with parking" className={inputClass()} />
                          <p className="mt-1 text-[10px] font-bold text-slate-400">For your reference.</p>
                        </div>
                        <div className="md:col-span-2">
                          <label className={labelClass()}>Full Address</label>
                          <input value={address} onChange={(event) => setAddress(event.target.value)} placeholder="House/Plot no, Apartment, Street" className={inputClass()} />
                        </div>
                        <div>
                          <label className={labelClass()}>Landmark</label>
                          <input value={landmark} onChange={(event) => setLandmark(event.target.value)} placeholder="Near XYZ School" className={inputClass()} />
                        </div>
                        <div>
                          <label className={labelClass()}>Locality / Area</label>
                          <input value={location} onChange={(event) => setLocation(event.target.value)} placeholder="Area, sector, or colony" className={inputClass()} />
                        </div>
                        <div>
                          <label className={labelClass()}>Pin code</label>
                          <input value={pinCode} onChange={(event) => setPinCode(event.target.value)} placeholder="6-digit PIN code" className={inputClass()} />
                        </div>
                        <div>
                          <label className={labelClass()}>City</label>
                          <div className="flex gap-2">
                            <input value={city} onChange={(event) => setCity(event.target.value)} placeholder="City name" className={inputClass()} />
                          </div>
                        </div>
                        <div>
                          <label className={labelClass()}>State</label>
                          <input value={state} onChange={(event) => setState(event.target.value)} placeholder="State / Province" className={inputClass()} />
                        </div>
                        <div className="md:col-span-2">
                          <label className={labelClass()}>Google Maps link or location pin</label>
                          <input value={googlePin} onChange={(event) => setGooglePin(event.target.value)} placeholder="Paste map link or dropped pin" className={inputClass()} />
                          <label className="mt-2 flex items-center gap-2 text-xs font-black text-slate-600 dark:text-slate-300">
                            <input type="checkbox" checked={googlePinNeedsHelp} onChange={(event) => setGooglePinNeedsHelp(event.target.checked)} />
                            Consultant / AI should help locate this
                          </label>
                        </div>
                      </div>

                      <div className="grid gap-x-6 gap-y-4 md:grid-cols-2 xl:grid-cols-3 pt-4 border-t border-slate-100">
                        <div>
                          <label className={labelClass()}>Status</label>
                          <div className="grid grid-cols-2 gap-2">
                            {currentStatusOptions.map((item) => (
                              <VisualChoiceCard
                                key={item}
                                label={item}
                                emoji={typeEmojiMap[item] || "✨"}
                                selected={status === item}
                                onClick={() => setStatus(item)}
                              />
                            ))}
                          </div>
                        </div>

                        <div>
                          <label className={labelClass()}>Legal status</label>
                          <div className="grid grid-cols-2 gap-2">
                            {legalStatusOptions.map((item) => (
                              <VisualChoiceCard
                                key={item}
                                label={item}
                                emoji={typeEmojiMap[item] || "📄"}
                                selected={legalStatus === item}
                                onClick={() => setLegalStatus(item)}
                              />
                            ))}
                          </div>
                        </div>

                        <div className="md:col-span-2 xl:col-span-1">
                          <div className="mb-4">
                            <label className={labelClass()}>Property Area</label>
                            <input 
                              type="number"
                              value={propertyArea} 
                              onChange={(e) => setPropertyArea(e.target.value)}
                              placeholder="Area value"
                              className={inputClass()} 
                            />
                          </div>
                          <div className="mb-4">
                            <label className={labelClass()}>Area accuracy</label>
                            <div className="flex gap-2">
                              {["exact", "approx"].map((acc) => (
                                <button
                                  key={acc}
                                  type="button"
                                  onClick={() => setAreaAccuracy(acc as "exact" | "approx")}
                                  className={`flex-1 rounded-full py-2 text-xs font-black uppercase tracking-wider transition ${
                                    areaAccuracy === acc
                                      ? "bg-emerald-600 text-white shadow-sm"
                                      : "bg-white text-slate-700 border border-slate-200 hover:border-emerald-200"
                                  }`}
                                >
                                  {acc === "exact" ? "Exact" : "Approx."}
                                </button>
                              ))}
                            </div>
                          </div>
                          <label className={labelClass()}>Area unit</label>
                          <div className="mb-3 flex flex-wrap gap-2">
                            {["Sq ft", "Sq m", "Acre", "Cent", "Other"].map((u) => (
                              <button
                                key={u}
                                type="button"
                                onClick={() => setAreaPriceUnit(u)}
                                className={`rounded-full px-4 py-1.5 text-xs font-black transition ${
                                  areaPriceUnit === u
                                    ? "bg-emerald-600 text-white shadow-sm"
                                    : "bg-white text-slate-700 border border-slate-200 hover:border-emerald-200"
                                }`}
                              >
                                {u}
                              </button>
                            ))}
                          </div>
                        </div>

                        <div>
                          <div className="mb-1.5 flex items-center justify-between">
                            <label className={labelClass()}>Price context</label>
                            {(purpose === "Rent" || purpose === "Sale" || purpose === "Lease") && (
                              <button
                                type="button"
                                onClick={() => setIsNegotiable(!isNegotiable)}
                                className={`flex items-center gap-1.5 rounded-full px-2.5 py-1 text-[10px] font-black uppercase transition-all ${
                                  isNegotiable
                                    ? "bg-emerald-100 text-emerald-700 ring-1 ring-emerald-500/20"
                                    : "bg-slate-100 text-slate-500 hover:bg-slate-200"
                                }`}
                              >
                                <span>🤝</span>
                                <span>Negotiable</span>
                              </button>
                            )}
                          </div>
                          <div className="grid grid-cols-2 gap-2">
                            {currentPriceUnits.map((item) => (
                              <VisualChoiceCard
                                key={item}
                                label={item}
                                emoji={typeEmojiMap[item] || "🏷️"}
                                selected={priceUnit === item}
                                onClick={() => setPriceUnit(item)}
                              />
                            ))}
                          </div>
                        </div>

                        <div className="mt-4 flex flex-col md:col-span-2">
                          <label className={`${labelClass()} font-black text-slate-900`}>
                            Price / estimated cost
                          </label>
                          <input 
                            value={price} 
                            onChange={(event) => setPrice(event.target.value)} 
                            placeholder="Example: 25000, 1.2 Cr, 3500" 
                            className={inputClass("bg-slate-50 border-slate-200 text-slate-950 font-black text-4xl tabular-nums py-6 shadow-sm placeholder:text-slate-300")} 
                          />
                        </div>
                      </div>
                    </div>
                  )}
                  {index === 3 && (
                    <div className="flex flex-col gap-6">
                      {dimension === "Build Project" ? (
                        <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-3">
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
                            Build projects should later connect to architects, contractors, legal permissions, project estimation, and consultant/site verification.
                          </div>
                        </div>
                      ) : (
                        <div className="space-y-6">
                          {(purpose === "Sale" || purpose === "Rent" || purpose === "Lease") ? (
                            <div className="grid gap-6">
                              <div className="grid gap-6 sm:grid-cols-2">
                                {purpose === "Lease" && (
                                  <div className="space-y-2">
                                    <div className="mb-1.5">
                                      <label className={`${labelClass()} !mb-0 !inline`}>
                                        Lock-in period:{" "}
                                        <span className="text-[15px] font-black normal-case tracking-normal text-emerald-600">
                                          {contextSelections["Lock-in period"] || "1 year"}
                                        </span>
                                      </label>
                                    </div>
                                    <div className="grid grid-cols-2 gap-2">
                                      <div className="flex items-center justify-center rounded-[1.25rem] border border-slate-200/60 bg-white/60 px-3 py-3 min-h-[80px]">
                                        <input
                                          type="range"
                                          min="1"
                                          max="25"
                                          disabled={contextSelections["Lock-in period"] === "Discuss"}
                                          value={contextSelections["Lock-in period"] === "Discuss" ? 1 : parseInt(contextSelections["Lock-in period"]) || 1}
                                          onChange={(e) => {
                                            const val = e.target.value;
                                            setContextSelections(prev => ({ ...prev, "Lock-in period": `${val} ${val === "1" ? "year" : "years"}` }));
                                          }}
                                          className={`h-1.5 w-full cursor-pointer appearance-none rounded-full bg-slate-200 accent-emerald-500 transition-opacity ${contextSelections["Lock-in period"] === "Discuss" ? "opacity-30" : ""}`}
                                        />
                                      </div>
                                      <VisualChoiceCard
                                        label="Discuss"
                                        emoji="💬🤝"
                                        selected={contextSelections["Lock-in period"] === "Discuss"}
                                        onClick={() => setContextSelections(prev => ({ ...prev, "Lock-in period": "Discuss" }))}
                                      />
                                    </div>
                                  </div>
                                )}
                                {(purpose === "Sale" ? saleContextGroups : purpose === "Rent" ? rentContextGroups : leaseContextGroups).map((group) => (
                                  <div key={group.label} className="space-y-2">
                                    <label className={labelClass()}>{group.label}</label>
                                    <div className="grid grid-cols-2 gap-2">
                                      {group.options.map((opt) => (
                                        <VisualChoiceCard
                                          key={opt.label}
                                          label={opt.label}
                                          emoji={opt.emoji}
                                          selected={contextSelections[group.label] === opt.label}
                                          onClick={() => setContextSelections((prev) => ({ ...prev, [group.label]: opt.label }))}
                                        />
                                      ))}
                                    </div>
                                  </div>
                                ))}
                              </div>

                              <div className="w-full">
                                <label className={labelClass()}>
                                  {purpose === "Sale" ? "Anything important about this sale?" : purpose === "Rent" ? "Anything important for the tenant?" : "Add any important lease terms."}
                                </label>
                                <textarea
                                  value={localContext}
                                  onChange={(event) => setLocalContext(event.target.value)}
                                  rows={4}
                                  placeholder="Add specific details, conditions, or context..."
                                  className={inputClass()}
                                />
                              </div>

                              <div className="rounded-[1.35rem] bg-emerald-50/60 p-3 text-center text-[10px] font-black uppercase tracking-wider text-emerald-800 border border-emerald-100">
                                Next, you can add rooms, features, amenities, parking, furnishing, and other details.
                              </div>
                            </div>
                          ) : (
                            <div className="rounded-[2.35rem] border border-white/70 bg-white/[0.55] p-5 text-sm font-semibold leading-6 text-slate-600 dark:border-white/10 dark:bg-white/5 dark:text-slate-300">
                              {purpose === "Short Stay" ? "Coming soon. This section is under construction." : "This slab will become the category-specific detail area."}
                            </div>
                          )}
                        </div>
                      )}
                    </div>
                  )}

                  {index === 4 && (
                    <div className="space-y-4">
                      <p className="text-center text-xs font-black uppercase tracking-wider text-slate-400">
                        Add the basic countable spaces. Features and amenities come next.
                      </p>
                      <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-4 xl:grid-cols-5">
                        {currentSpatialFields.map((field) => (
                          <CounterButton key={field} label={field} value={counts[field] || 0} onChange={(nextValue) => updateCount(field, nextValue)} />
                        ))}
                      </div>
                    </div>
                  )}

                  {index === 5 && (
                    <div className="flex flex-col gap-2">
                      {currentFeatureFields.map((field) => (
                        <SwitchPill
                          key={field}
                          label={field}
                          emoji={featureEmojiMap[field] || "✨"}
                          checked={Boolean(features[field])}
                          onChange={(nextValue) =>
                            updateFeature(field, nextValue)
                          }
                        />
                      ))}
                    </div>
                  )}

                  {index === 6 && (
                    <div className="flex flex-col gap-6">
                      <div className="text-center">
                        <p className="text-sm font-black text-slate-800">
                          Add at least 2 photos. 3 or more is recommended.
                        </p>
                        <p className="mt-1 text-[11px] font-black uppercase tracking-wider text-slate-400">
                          Maximum 10 photos.
                        </p>
                      </div>

                      <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
                        <label className="group relative flex cursor-pointer flex-col items-center justify-center rounded-[1.75rem] border border-emerald-500/30 bg-emerald-50/50 p-5 text-center transition-all hover:bg-emerald-100/50 active:scale-[0.98]">
                          <div className="mb-2 flex h-12 w-12 items-center justify-center rounded-full bg-emerald-500 text-white shadow-md transition group-hover:scale-110">
                            <LineIcon name="image" className="h-6 w-6" />
                          </div>
                          <span className="text-sm font-black text-emerald-900">Take photo now</span>
                          <span className="mt-1 text-[10px] font-bold text-emerald-700/60">Using camera</span>
                          <input
                            type="file"
                            accept="image/*"
                            capture="environment"
                            className="hidden"
                            onChange={handleFileChange}
                          />
                        </label>

                        <label className="group relative flex cursor-pointer flex-col items-center justify-center rounded-[1.75rem] border border-slate-200 bg-white p-5 text-center transition-all hover:bg-slate-50 active:scale-[0.98]">
                          <div className="mb-2 flex h-12 w-12 items-center justify-center rounded-full bg-slate-900 text-white shadow-md transition group-hover:scale-110">
                            <LineIcon name="grid" className="h-6 w-6" />
                          </div>
                          <span className="text-sm font-black text-slate-900">Upload from gallery</span>
                          <span className="mt-1 text-[10px] font-bold text-slate-400">Select multiple</span>
                          <input
                            type="file"
                            accept="image/*"
                            multiple
                            className="hidden"
                            onChange={handleFileChange}
                          />
                        </label>
                      </div>

                      <div className="flex flex-col items-center gap-2">
                        <label className="group flex cursor-pointer items-center gap-3 rounded-full border border-dashed border-slate-300 bg-slate-50/50 px-5 py-2.5 text-xs font-black text-slate-600 transition hover:bg-slate-100">
                          <span className="flex h-5 w-5 items-center justify-center rounded-full bg-slate-200 text-slate-500">
                            +
                          </span>
                          <span>Optional: add short video walkthrough</span>
                          <input
                            type="file"
                            accept="video/*"
                            className="hidden"
                            onChange={handleFileChange}
                          />
                        </label>
                      </div>

                      {/* Preview Grid */}
                      {(images.length > 0 || video) && (
                        <div className="grid grid-cols-3 gap-2 sm:grid-cols-4 md:grid-cols-5">
                          {images.map((url, i) => (
                            <div key={url} className="group relative aspect-square overflow-hidden rounded-[1.25rem] border border-slate-200 bg-slate-100 shadow-sm">
                              <img src={url} alt={`Property ${i + 1}`} className="h-full w-full object-cover" />
                              <button
                                type="button"
                                onClick={() => removeImage(i)}
                                className="absolute right-1.5 top-1.5 flex h-6 w-6 items-center justify-center rounded-full bg-black/50 text-white backdrop-blur-md opacity-0 transition-opacity group-hover:opacity-100 md:opacity-100"
                              >
                                <span className="text-lg leading-none">×</span>
                              </button>
                            </div>
                          ))}
                          {video && (
                            <div className="group relative aspect-square overflow-hidden rounded-[1.25rem] border border-indigo-200 bg-indigo-50 shadow-sm">
                              <div className="flex h-full w-full flex-col items-center justify-center gap-1">
                                <span className="text-2xl">📹</span>
                                <span className="text-[9px] font-black uppercase tracking-wider text-indigo-700">Video</span>
                              </div>
                              <button
                                type="button"
                                onClick={removeVideo}
                                className="absolute right-1.5 top-1.5 flex h-6 w-6 items-center justify-center rounded-full bg-black/50 text-white backdrop-blur-md opacity-0 transition-opacity group-hover:opacity-100 md:opacity-100"
                              >
                                <span className="text-lg leading-none">×</span>
                              </button>
                            </div>
                          )}
                        </div>
                      )}

                      <div className="rounded-[1.75rem] border border-emerald-100 bg-emerald-50/40 p-4 text-center">
                        <p className="text-[11px] font-bold leading-relaxed text-emerald-800/80">
                          “Navaxi may improve image clarity and lighting for consistent display. Property features are not altered.”
                        </p>
                      </div>
                    </div>
                  )}

                  {index === 7 && (
                    <div className="space-y-6">
                      {purpose === "Short Stay" ? (
                        <div className="rounded-[2.35rem] border border-amber-200 bg-amber-50/85 p-4 text-center text-sm font-semibold leading-6 text-amber-900 dark:border-amber-400/20 dark:bg-amber-400/10 dark:text-amber-100">
                          Coming soon. This section is under construction.
                        </div>
                      ) : (
                        <>
                          {(purpose === "Sale" || purpose === "Rent" || purpose === "Lease") && (
                            <div className="space-y-4">
                              <div>
                                <h3 className="text-xs font-black uppercase tracking-[0.14em] text-slate-500 dark:text-slate-400">
                                  {purpose === "Sale" ? "Sale highlights" : 
                                   purpose === "Rent" ? "Rental highlights" : 
                                   purpose === "Lease" ? "Lease highlights" : "Highlights"}
                                </h3>
                                <p className="mt-1 text-[11px] font-bold text-slate-400">
                                  Choose a few points. Navaxi can help turn them into a clean description.
                                </p>
                              </div>

                              <div className="flex flex-wrap gap-2">
                                {(highlightOptions[purpose] || []).map((highlight) => (
                                  <button
                                    key={highlight}
                                    type="button"
                                    onClick={() => {
                                      setDescriptionHighlights(prev => ({
                                        ...prev,
                                        [highlight]: !prev[highlight]
                                      }));
                                    }}
                                    className={`rounded-[1.25rem] border px-4 py-3 text-left text-xs font-black transition-all duration-300 ${
                                      descriptionHighlights[highlight]
                                        ? "border-emerald-500/40 bg-emerald-50/70 text-emerald-900 shadow-sm ring-1 ring-emerald-500/10"
                                        : "border-slate-200/60 bg-white/60 text-slate-700 hover:border-emerald-200/50 hover:bg-white/90"
                                    }`}
                                  >
                                    {highlight}
                                  </button>
                                ))}
                              </div>
                            </div>
                          )}

                          <div className="w-full">
                            <label className={labelClass()}>
                              {purpose === "Sale" ? "Anything else to mention?" :
                               purpose === "Rent" ? "Anything else for the tenant to know?" :
                               purpose === "Lease" ? "Anything else about this lease?" :
                               "Description"}
                            </label>
                            <textarea 
                              value={description} 
                              onChange={(event) => setDescription(event.target.value)} 
                              rows={4} 
                              placeholder={
                                purpose === "Sale" || purpose === "Rent" || purpose === "Lease" 
                                ? "Optional notes or details..." 
                                : "Describe the listing in normal language."
                              } 
                              className={inputClass()} 
                            />
                          </div>

                          {dimension !== "Property" && (
                            <div className="mt-4">
                              <label className={labelClass()}>Local context / exception notes</label>
                              <textarea 
                                value={localContext} 
                                onChange={(event) => setLocalContext(event.target.value)} 
                                rows={4} 
                                placeholder="Road access, local situation, owner availability, special conditions..." 
                                className={inputClass()} 
                              />
                            </div>
                          )}
                        </>
                      )}
                    </div>
                  )}

                  {index === 8 && (
                    <div className="space-y-6">
                      {purpose === "Short Stay" ? (
                        <div className="rounded-[2.35rem] border border-amber-200 bg-amber-50/85 p-4 text-center text-sm font-semibold leading-6 text-amber-900 dark:border-amber-400/20 dark:bg-amber-400/10 dark:text-amber-100">
                          Coming soon. This section is under construction.
                        </div>
                      ) : (
                        <>
                          <div className="space-y-4">
                            <div>
                              <h3 className="text-xs font-black uppercase tracking-[0.14em] text-slate-500 dark:text-slate-400">
                                {purpose === "Sale" ? "Local checks" : 
                                 purpose === "Rent" ? "Local rules" : 
                                 purpose === "Lease" ? "Local terms" : "Local requirements"}
                              </h3>
                              <p className="mt-1 text-[11px] font-bold text-slate-400">
                                Add practical rules or checks people should know before moving forward.
                              </p>
                            </div>

                            <div className="grid grid-cols-2 gap-2 sm:grid-cols-3 lg:grid-cols-4">
                              {(localRequirementOptions[purpose] || []).map((req) => (
                                <button
                                  key={req}
                                  type="button"
                                  onClick={() => {
                                    setLocalRequirementSelections(prev => ({
                                      ...prev,
                                      [req]: !prev[req]
                                    }));
                                  }}
                                  className={`group relative flex flex-col items-center justify-center rounded-[1.25rem] border px-2 py-3 text-center transition-all duration-300 min-h-[80px] ${
                                    localRequirementSelections[req]
                                      ? "border-emerald-500/40 bg-emerald-50/70 shadow-sm ring-1 ring-emerald-500/10"
                                      : "border-slate-200/60 bg-white/60 hover:border-emerald-200/50 hover:bg-white/90"
                                  }`}
                                >
                                  <span className={`text-[10px] font-black uppercase tracking-wider leading-tight ${localRequirementSelections[req] ? "text-emerald-900" : "text-slate-800"}`}>
                                    {req}
                                  </span>
                                  {localRequirementSelections[req] && (
                                    <div className="absolute right-2 top-2">
                                      <div className="flex h-3 w-3 items-center justify-center rounded-full bg-emerald-500 text-white shadow-sm ring-1 ring-white">
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="4" strokeLinecap="round" strokeLinejoin="round" className="h-1.5 w-1.5">
                                          <polyline points="20 6 9 17 4 12" />
                                        </svg>
                                      </div>
                                    </div>
                                  )}
                                </button>
                              ))}
                            </div>
                          </div>

                          <div className="w-full">
                            <label className={labelClass()}>
                              {purpose === "Sale" ? "Any local check or condition to mention?" :
                               purpose === "Rent" ? "Any local rule or move-in condition?" :
                               purpose === "Lease" ? "Any local term or operational condition?" :
                               "Local requirements"}
                            </label>
                            <textarea 
                              value={legalNote} 
                              onChange={(event) => setLegalNote(event.target.value)} 
                              rows={4} 
                              placeholder="Ownership, society, tax, license, local rule, dispute, registration, permission, or document context..." 
                              className={inputClass()} 
                            />
                          </div>
                        </>
                      )}
                    </div>
                  )}

                  {index === 9 && (
                    <div className="space-y-5">
                      <div className="flex justify-center gap-1 p-1 bg-slate-100/50 rounded-[1.75rem] border border-slate-200/50">
                        <button
                          type="button"
                          onClick={() => setActiveContactTab("owner")}
                          className={`flex-1 py-3 text-xs font-black uppercase tracking-widest rounded-[1.35rem] transition ${
                            activeContactTab === "owner"
                              ? "bg-white text-slate-900 shadow-sm"
                              : "text-slate-500 hover:text-slate-700"
                          }`}
                        >
                          Ownership
                        </button>
                        <button
                          type="button"
                          onClick={() => setActiveContactTab("poc")}
                          className={`flex-1 py-3 text-xs font-black uppercase tracking-widest rounded-[1.35rem] transition ${
                            activeContactTab === "poc"
                              ? "bg-white text-slate-900 shadow-sm"
                              : "text-slate-500 hover:text-slate-700"
                          }`}
                        >
                          Contact
                        </button>
                      </div>

                      {activeContactTab === "owner" && (
                        <div className="space-y-3 animate-in fade-in slide-in-from-bottom-2 duration-300">
                          <h3 className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-400">Ownership details</h3>

                          <div className="grid gap-3 md:grid-cols-2">
                            <div>
                              <label className={labelClass()}>Property listed under</label>
                              <input
                                value={ownershipDetails.listedUnder}
                                onChange={(e) => setOwnershipDetails(prev => ({ ...prev, listedUnder: e.target.value }))}
                                placeholder="Owner name or legal entity"
                                className={inputClass()}
                              />
                            </div>
                            <div>
                              <label className={labelClass()}>Owner current address</label>
                              <input
                                value={ownershipDetails.ownerAddress}
                                onChange={(e) => setOwnershipDetails(prev => ({ ...prev, ownerAddress: e.target.value }))}
                                placeholder="City, area"
                                className={inputClass()}
                              />
                            </div>
                            <div className="md:col-span-2">
                              <label className={labelClass()}>Owner phone number</label>
                              <input
                                value={ownershipDetails.ownerPhone}
                                onChange={(e) => setOwnershipDetails(prev => ({ ...prev, ownerPhone: e.target.value }))}
                                placeholder="Number for Navaxi officials"
                                className={inputClass()}
                              />
                              <div className="mt-2 flex flex-wrap items-center gap-1.5">
                                {[
                                  { id: 'whatsapp', icon: 'whatsapp' as IconName },
                                  { id: 'telegram', icon: 'telegram' as IconName },
                                  { id: 'signal', icon: 'signal' as IconName },
                                  { id: 'calls', icon: 'phone' as IconName },
                                  { id: 'sms', icon: 'sms' as IconName }
                                ].map(ch => (
                                  <button
                                    key={ch.id}
                                    type="button"
                                    onClick={() => setOwnershipDetails(prev => ({
                                      ...prev,
                                      channels: { ...prev.channels, [ch.id]: !prev.channels[ch.id as keyof typeof prev.channels] }
                                    }))}
                                    className={`flex h-9 w-9 items-center justify-center rounded-xl border transition ${
                                      ownershipDetails.channels[ch.id as keyof typeof ownershipDetails.channels]
                                        ? "border-emerald-500 bg-emerald-50 text-emerald-700 shadow-sm"
                                        : "border-slate-200 bg-white text-slate-400 hover:border-emerald-200 hover:text-emerald-500"
                                    }`}
                                  >
                                    <LineIcon name={ch.icon} className="h-4.5 w-4.5" />
                                  </button>
                                ))}
                              </div>
                              <p className="mt-2 text-[10px] font-semibold text-slate-400">Choose when Navaxi can contact you at a convenient hour.</p>
                            </div>
                          </div>

                          <div className="space-y-2">
                            <div className="grid gap-2 sm:grid-cols-2">
                              {[
                                "Official communication number",
                                "Do not contact owner directly"
                              ].map(pref => (
                                <button
                                  key={pref}
                                  type="button"
                                  onClick={() => {
                                    setOwnershipDetails(prev => ({ ...prev, preference: pref as any }));
                                    if (pref === "Do not contact owner directly") {
                                      setActiveContactTab("poc");
                                    }
                                  }}
                                  className={`rounded-[1.35rem] border p-3 text-left transition ${
                                    ownershipDetails.preference === pref
                                      ? "border-emerald-500 bg-emerald-50 text-emerald-900 shadow-sm"
                                      : "border-slate-100 bg-white text-slate-600 hover:border-emerald-200"
                                  }`}
                                >
                                  <p className="text-[10px] font-black leading-tight uppercase tracking-wider">{pref}</p>
                                </button>
                              ))}
                            </div>                            {ownershipDetails.preference === "Do not contact owner directly" && (
                              <p className="px-4 text-[10px] font-semibold text-amber-600 animate-in fade-in slide-in-from-top-1">
                                Please provide an authorized point of contact for this listing.
                              </p>
                            )}
                          </div>

                          <div className="space-y-4 rounded-[2rem] border border-slate-100 bg-slate-50/50 p-4 min-[390px]:p-5">
                            <h3 className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-400">Callback availability</h3>
                            
                            <div className="flex flex-col gap-4">
                              <div className="space-y-2">
                                <span className="text-[9px] font-black uppercase tracking-[0.15em] text-slate-400">Days</span>
                                <div className="flex justify-between gap-1.5">
                                  {["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"].map(day => (
                                    <button
                                      key={day}
                                      type="button"
                                      onClick={() => {
                                        setOwnerTiming(prev => {
                                          const current = prev.callbackDays || [];
                                          const next = current.includes(day) 
                                            ? current.filter(d => d !== day) 
                                            : [...current, day];
                                          return { ...prev, callbackDays: next };
                                        });
                                      }}
                                      className={`flex-1 rounded-lg py-2.5 text-[10px] font-black uppercase transition ${
                                        (ownerTiming.callbackDays || []).includes(day)
                                          ? "bg-emerald-500 text-white shadow-sm ring-1 ring-emerald-500/20"
                                          : "bg-white text-slate-400 border border-slate-200 hover:border-emerald-200"
                                      }`}
                                    >
                                      {day}
                                    </button>
                                  ))}
                                </div>
                              </div>

                              <div className="space-y-3">
                                <div className="flex items-center justify-between">
                                  <span className="text-[9px] font-black uppercase tracking-[0.15em] text-slate-400">Call window</span>
                                  <span className="text-xs font-black text-emerald-600">
                                    {(() => {
                                      const s = parseInt(ownerTiming.callbackTimeRange.start);
                                      const e = parseInt(ownerTiming.callbackTimeRange.end);
                                      const f = (h: number) => `${h % 12 || 12} ${h >= 12 ? "PM" : "AM"}`;
                                      return `${f(s)} – ${f(e)}`;
                                    })()}
                                  </span>
                                </div>
                                <div className="relative flex h-6 w-full items-center px-1">
                                  <div className="absolute left-1 right-1 h-0.5 rounded-full bg-slate-200" />
                                  <div 
                                    className="absolute h-0.5 rounded-full bg-emerald-500"
                                    style={{
                                      left: `${((parseInt(ownerTiming.callbackTimeRange.start) - 9) / 10) * 100}%`,
                                      width: `${((parseInt(ownerTiming.callbackTimeRange.end) - parseInt(ownerTiming.callbackTimeRange.start)) / 10) * 100}%`
                                    }}
                                  />
                                  <input 
                                    type="range" min="9" max="19" step="1"
                                    value={parseInt(ownerTiming.callbackTimeRange.start)}
                                    onChange={(e) => {
                                      const val = Math.min(parseInt(e.target.value), parseInt(ownerTiming.callbackTimeRange.end) - 1);
                                      const ts = val.toString().padStart(2, '0') + ":00";
                                      setOwnerTiming(prev => ({ ...prev, callbackTimeRange: { ...prev.callbackTimeRange, start: ts } }));
                                    }}
                                    className="absolute z-30 w-full cursor-pointer appearance-none bg-transparent pointer-events-none [&::-webkit-slider-thumb]:pointer-events-auto [&::-webkit-slider-thumb]:h-3 [&::-webkit-slider-thumb]:w-3 [&::-webkit-slider-thumb]:rounded-full [&::-webkit-slider-thumb]:bg-emerald-600 [&::-webkit-slider-thumb]:appearance-none [&::-moz-range-thumb]:h-3 [&::-moz-range-thumb]:w-3 [&::-moz-range-thumb]:rounded-full [&::-moz-range-thumb]:bg-emerald-600 [&::-moz-range-thumb]:border-none"
                                  />
                                  <input 
                                    type="range" min="9" max="19" step="1"
                                    value={parseInt(ownerTiming.callbackTimeRange.end)}
                                    onChange={(e) => {
                                      const val = Math.max(parseInt(e.target.value), parseInt(ownerTiming.callbackTimeRange.start) + 1);
                                      const ts = val.toString().padStart(2, '0') + ":00";
                                      setOwnerTiming(prev => ({ ...prev, callbackTimeRange: { ...prev.callbackTimeRange, end: ts } }));
                                    }}
                                    className="absolute z-30 w-full cursor-pointer appearance-none bg-transparent pointer-events-none [&::-webkit-slider-thumb]:pointer-events-auto [&::-webkit-slider-thumb]:h-3 [&::-webkit-slider-thumb]:w-3 [&::-webkit-slider-thumb]:rounded-full [&::-webkit-slider-thumb]:bg-emerald-600 [&::-webkit-slider-thumb]:appearance-none [&::-moz-range-thumb]:h-3 [&::-moz-range-thumb]:w-3 [&::-moz-range-thumb]:rounded-full [&::-moz-range-thumb]:bg-emerald-600 [&::-moz-range-thumb]:border-none"
                                  />
                                </div>
                              </div>
                            </div>
                          </div>
                        </div>
                      )}

                      {activeContactTab === "poc" && (
                        <div className="space-y-3 animate-in fade-in slide-in-from-bottom-2 duration-300">
                          <div className="flex items-center justify-between">
                            <h3 className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-400">Point of contact</h3>
                            {pocDetails.isSameAsOwner && (
                              <span className="text-[10px] font-bold text-emerald-600 animate-in fade-in slide-in-from-right-1">Linked to owner</span>
                            )}
                          </div>
                          
                          <div className="flex flex-wrap gap-2">
                            <button
                              type="button"
                              onClick={() => {
                                setPocDetails(prev => ({ ...prev, isSameAsOwner: true, isSelf: false }));
                                setActiveContactTab("owner");
                              }}
                              className={`rounded-xl border px-4 py-2 text-[10px] font-black uppercase tracking-wider transition ${
                                pocDetails.isSameAsOwner
                                  ? "border-emerald-500 bg-emerald-50 text-emerald-700 shadow-sm"
                                  : "border-slate-200 bg-white text-slate-500 hover:border-emerald-200"
                              }`}
                            >
                              Same as owner
                            </button>
                            <button
                              type="button"
                              onClick={() => setPocDetails(prev => ({ ...prev, isSameAsOwner: false, isSelf: true }))}
                              className={`rounded-xl border px-4 py-2 text-[10px] font-black uppercase tracking-wider transition ${
                                pocDetails.isSelf
                                  ? "border-emerald-500 bg-emerald-50 text-emerald-700 shadow-sm"
                                  : "border-slate-200 bg-white text-slate-500 hover:border-emerald-200"
                              }`}
                            >
                              I am the contact
                            </button>
                            <button
                              type="button"
                              onClick={() => {
                                setPocDetails(prev => ({ ...prev, isSameAsOwner: false, isSelf: false }));
                                setContactRole("");
                              }}
                              className={`rounded-xl border px-4 py-2 text-[10px] font-black uppercase tracking-wider transition ${
                                !pocDetails.isSameAsOwner && !pocDetails.isSelf
                                  ? "border-emerald-500 bg-emerald-50 text-emerald-700 shadow-sm"
                                  : "border-slate-200 bg-white text-slate-500 hover:border-emerald-200"
                              }`}
                            >
                              Other
                            </button>
                          </div>

                          {!pocDetails.isSameAsOwner && !pocDetails.isSelf && (
                            <div className="animate-in fade-in slide-in-from-top-1">
                              <label className={labelClass()}>Specify role</label>
                              <input 
                                value={contactRole} 
                                onChange={(e) => setContactRole(e.target.value)} 
                                placeholder="Example: Relative, Agent, Manager" 
                                className={inputClass()} 
                              />
                            </div>
                          )}

                          <div className={`grid gap-3 md:grid-cols-2 transition-opacity duration-300 ${pocDetails.isSameAsOwner ? "opacity-40" : ""}`}>
                            <div>
                              <label className={labelClass()}>Full name</label>
                              <input 
                                value={contactName} 
                                onChange={(e) => setContactName(e.target.value)} 
                                placeholder="Name" 
                                disabled={pocDetails.isSameAsOwner}
                                className={inputClass()} 
                              />
                            </div>
                            <div>
                              <label className={labelClass()}>Phone number</label>
                              <input 
                                value={contactPhone} 
                                onChange={(e) => setContactPhone(e.target.value)} 
                                placeholder="Phone" 
                                disabled={pocDetails.isSameAsOwner}
                                className={inputClass()} 
                              />
                              <div className="mt-2.5 flex flex-wrap items-center gap-2">
                                {[
                                  { id: 'whatsapp', icon: 'whatsapp' as IconName },
                                  { id: 'telegram', icon: 'telegram' as IconName },
                                  { id: 'signal', icon: 'signal' as IconName },
                                  { id: 'calls', icon: 'phone' as IconName },
                                  { id: 'sms', icon: 'sms' as IconName }
                                ].map(ch => (
                                  <button
                                    key={ch.id}
                                    type="button"
                                    onClick={() => setPocDetails(prev => ({
                                      ...prev,
                                      channels: { ...prev.channels, [ch.id]: !prev.channels[ch.id as keyof typeof prev.channels] }
                                    }))}
                                    className={`flex h-10 w-10 items-center justify-center rounded-xl border transition ${
                                      pocDetails.channels[ch.id as keyof typeof pocDetails.channels]
                                        ? "border-emerald-500 bg-emerald-50 text-emerald-700 shadow-sm"
                                        : "border-slate-200 bg-white text-slate-400 hover:border-emerald-200 hover:text-emerald-500"
                                    }`}
                                  >
                                    <LineIcon name={ch.icon} className="h-5 w-5" />
                                  </button>
                                ))}
                              </div>
                              <p className="mt-2 text-[10px] font-semibold text-slate-400">Choose when Navaxi can contact you at a convenient hour.</p>
                            </div>
                          </div>

                          <div className={`space-y-4 rounded-[2rem] border border-slate-100 bg-slate-50/50 p-4 min-[390px]:p-5 transition-opacity duration-300 ${pocDetails.isSameAsOwner ? "opacity-40 pointer-events-none" : ""}`}>
                            <h3 className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-400">Callback availability</h3>
                            
                            <div className="flex flex-col gap-4">
                              <div className="space-y-2">
                                <span className="text-[9px] font-black uppercase tracking-[0.15em] text-slate-400">Days</span>
                                <div className="flex justify-between gap-1.5">
                                  {["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"].map(day => (
                                    <button
                                      key={day}
                                      type="button"
                                      onClick={() => {
                                        setPocDetails(prev => {
                                          const current = prev.callbackDays || [];
                                          const next = current.includes(day) 
                                            ? current.filter(d => d !== day) 
                                            : [...current, day];
                                          return { ...prev, callbackDays: next };
                                        });
                                      }}
                                      className={`flex-1 rounded-lg py-2.5 text-[10px] font-black uppercase transition ${
                                        (pocDetails.callbackDays || []).includes(day)
                                          ? "bg-emerald-500 text-white shadow-sm ring-1 ring-emerald-500/20"
                                          : "bg-white text-slate-400 border border-slate-200 hover:border-emerald-200"
                                      }`}
                                    >
                                      {day}
                                    </button>
                                  ))}
                                </div>
                              </div>

                              <div className="space-y-3">
                                <div className="flex items-center justify-between">
                                  <span className="text-[9px] font-black uppercase tracking-[0.15em] text-slate-400">Call window</span>
                                  <span className="text-xs font-black text-emerald-600">
                                    {(() => {
                                      const s = parseInt(pocDetails.callbackTimeRange.start);
                                      const e = parseInt(pocDetails.callbackTimeRange.end);
                                      const f = (h: number) => `${h % 12 || 12} ${h >= 12 ? "PM" : "AM"}`;
                                      return `${f(s)} – ${f(e)}`;
                                    })()}
                                  </span>
                                </div>
                                <div className="relative flex h-6 w-full items-center px-1">
                                  <div className="absolute left-1 right-1 h-0.5 rounded-full bg-slate-200" />
                                  <div 
                                    className="absolute h-0.5 rounded-full bg-emerald-500"
                                    style={{
                                      left: `${((parseInt(pocDetails.callbackTimeRange.start) - 9) / 10) * 100}%`,
                                      width: `${((parseInt(pocDetails.callbackTimeRange.end) - parseInt(pocDetails.callbackTimeRange.start)) / 10) * 100}%`
                                    }}
                                  />
                                  <input 
                                    type="range" min="9" max="19" step="1"
                                    value={parseInt(pocDetails.callbackTimeRange.start)}
                                    onChange={(e) => {
                                      const val = Math.min(parseInt(e.target.value), parseInt(pocDetails.callbackTimeRange.end) - 1);
                                      const ts = val.toString().padStart(2, '0') + ":00";
                                      setPocDetails(prev => ({ ...prev, callbackTimeRange: { ...prev.callbackTimeRange, start: ts } }));
                                    }}
                                    className="absolute z-30 w-full cursor-pointer appearance-none bg-transparent pointer-events-none [&::-webkit-slider-thumb]:pointer-events-auto [&::-webkit-slider-thumb]:h-3 [&::-webkit-slider-thumb]:w-3 [&::-webkit-slider-thumb]:rounded-full [&::-webkit-slider-thumb]:bg-emerald-600 [&::-webkit-slider-thumb]:appearance-none [&::-moz-range-thumb]:h-3 [&::-moz-range-thumb]:w-3 [&::-moz-range-thumb]:rounded-full [&::-moz-range-thumb]:bg-emerald-600 [&::-moz-range-thumb]:border-none"
                                  />
                                  <input 
                                    type="range" min="9" max="19" step="1"
                                    value={parseInt(pocDetails.callbackTimeRange.end)}
                                    onChange={(e) => {
                                      const val = Math.max(parseInt(e.target.value), parseInt(pocDetails.callbackTimeRange.start) + 1);
                                      const ts = val.toString().padStart(2, '0') + ":00";
                                      setPocDetails(prev => ({ ...prev, callbackTimeRange: { ...prev.callbackTimeRange, end: ts } }));
                                    }}
                                    className="absolute z-30 w-full cursor-pointer appearance-none bg-transparent pointer-events-none [&::-webkit-slider-thumb]:pointer-events-auto [&::-webkit-slider-thumb]:h-3 [&::-webkit-slider-thumb]:w-3 [&::-webkit-slider-thumb]:rounded-full [&::-webkit-slider-thumb]:bg-emerald-600 [&::-webkit-slider-thumb]:appearance-none [&::-moz-range-thumb]:h-3 [&::-moz-range-thumb]:w-3 [&::-moz-range-thumb]:rounded-full [&::-moz-range-thumb]:bg-emerald-600 [&::-moz-range-thumb]:border-none"
                                  />
                                </div>
                              </div>
                            </div>
                          </div>
                        </div>
                      )}

                      <div className="pt-4 border-t border-slate-100">
                        <h3 className="text-[11px] font-black uppercase tracking-[0.2em] text-slate-400 mb-4">Authority & status</h3>
                        <div className="space-y-3">
                          <SwitchPill 
                            label="I am listing this property on behalf of the owner."
                            checked={authorityDetails.onBehalfOfOwner}
                            onChange={(val) => setAuthorityDetails(prev => ({ ...prev, onBehalfOfOwner: val }))}
                          />
                          {authorityDetails.onBehalfOfOwner && (
                            <p className="px-4 text-[10px] font-semibold text-emerald-600 animate-in fade-in slide-in-from-top-1">
                              Navaxi may confirm this authorization during official communication.
                            </p>
                          )}

                          <SwitchPill 
                            label="This listing is being submitted for an organization/company."
                            checked={authorityDetails.forOrganization}
                            onChange={(val) => setAuthorityDetails(prev => ({ ...prev, forOrganization: val }))}
                          />
                          {authorityDetails.forOrganization && (
                            <div className="px-4 animate-in fade-in slide-in-from-top-1">
                              <label className={labelClass()}>Organization / company name</label>
                              <input 
                                value={authorityDetails.organizationName}
                                onChange={(e) => setAuthorityDetails(prev => ({ ...prev, organizationName: e.target.value }))}
                                placeholder="Name"
                                className={inputClass()}
                              />
                            </div>
                          )}

                          <SwitchPill 
                            label="This listing may need further investigation or clarification."
                            checked={authorityDetails.needsInvestigation}
                            onChange={(val) => setAuthorityDetails(prev => ({ ...prev, needsInvestigation: val }))}
                          />
                        </div>
                      </div>

                      <div className="pt-2">
                        <h3 className="text-[11px] font-black uppercase tracking-[0.2em] text-slate-400 mb-4">Optional support</h3>
                        <div className="grid gap-3">
                          <SwitchPill
                            label="Request Navaxi consultant support"
                            emoji="📞"
                            checked={needsConsultantHelp}
                            onChange={setNeedsConsultantHelp}
                          />
                          {(dimension === "Property" || dimension === "Build Project") && (
                            <div className="rounded-[1.35rem] border border-slate-100 bg-white/50 p-4">
                              <div className="flex flex-col gap-3 md:flex-row md:items-center md:justify-between">
                                <div className="min-w-0">
                                  <p className="text-sm font-black text-slate-800">Open to auction listing</p>
                                  <p className="mt-1 text-[10px] font-semibold leading-tight text-slate-500">
                                    Optional. Navaxi will review eligibility before showing auction interest.
                                  </p>
                                </div>
                                <button 
                                  type="button" 
                                  onClick={() => setAuctionRequested((current) => !current)} 
                                  className={`shrink-0 inline-flex items-center gap-2 rounded-full px-4 py-2 text-[10px] font-black uppercase tracking-wider transition ${
                                    auctionRequested ? "bg-amber-500 text-white shadow-md" : "bg-white text-slate-600 border border-slate-200 hover:bg-slate-50"
                                  }`}
                                >
                                  <LineIcon name="auction" className="h-4 w-4" />
                                  {auctionRequested ? "Auction requested" : "Request auction"}
                                </button>
                              </div>
                            </div>
                          )}
                        </div>
                      </div>
                    </div>
                  )}

                  {index === 10 && (
                    <div className="flex-1 flex flex-col min-h-0 space-y-6">
                      {isVerificationChecklistStep && (() => {
                        const sectionReadiness = slabSteps.slice(0, 11).map((step, idx) => {
                          let isComplete = false;
                          let isOptional = false;

                          if (idx === 0) isComplete = agreementAccepted;
                          else if (idx === 1) isComplete = Boolean(purpose && dimension && subcategory);
                          else if (idx === 2) isComplete = Boolean(title && address && pinCode && city && state && status && legalStatus && propertyArea && price);
                          else if (idx === 3) {
                            if (dimension === "Build Project") isComplete = Boolean(projectBudget);
                            else isComplete = (contextSelections && Object.keys(contextSelections).length > 0) || Boolean(localContext);
                            isOptional = dimension !== "Build Project" && !isComplete;
                          }
                          else if (idx === 4) isComplete = requiredCountValue > 0;
                          else if (idx === 5) {
                            isComplete = Object.values(features).some(Boolean);
                            isOptional = true;
                          }
                          else if (idx === 6) isComplete = imageCount >= 2;
                          else if (idx === 7) {
                            isComplete = Boolean(description || Object.values(descriptionHighlights).some(Boolean));
                            isOptional = true;
                          }
                          else if (idx === 8) {
                            isComplete = Boolean(legalNote || Object.values(localRequirementSelections).some(Boolean));
                            isOptional = true;
                          }
                          else if (idx === 9) isComplete = Boolean(contactName && contactPhone);

                          return {
                            name: step.title,
                            isComplete,
                            isOptional,
                            status: isComplete ? "Complete" : (isOptional ? "Optional" : "Needs attention")
                          };
                        });

                        return (
                          <>
                            {/* Overall Summary */}
                            <div className="text-center">
                              <h3 className="text-xl font-black">Verification checklist</h3>
                              <p className="mt-1 text-sm font-semibold text-slate-500">
                                Review what is ready and what still needs attention before submitting.
                              </p>
                            </div>

                            <div className="grid grid-cols-2 gap-3 sm:grid-cols-3">
                              <div className="rounded-[1.75rem] bg-white p-4 shadow-sm ring-1 ring-slate-100">
                                <p className="text-[10px] font-black uppercase tracking-wider text-slate-400">Sections</p>
                                <p className="mt-1 text-xl font-black text-emerald-600">
                                  {sectionReadiness.filter(s => s.isComplete).length} / {sectionReadiness.length}
                                </p>
                              </div>
                              <div className="rounded-[1.75rem] bg-white p-4 shadow-sm ring-1 ring-slate-100">
                                <p className="text-[10px] font-black uppercase tracking-wider text-slate-400">Missing Required</p>
                                <p className="mt-1 text-xl font-black text-amber-600">
                                  {missingRequiredFields.length}
                                </p>
                              </div>
                              <div className="col-span-2 sm:col-span-1 rounded-[1.75rem] bg-white p-4 shadow-sm ring-1 ring-slate-100 flex flex-col justify-center">
                                <p className="text-[10px] font-black uppercase tracking-wider text-slate-400">Status</p>
                                <p className={`mt-1 text-[11px] font-black uppercase tracking-tight ${missingRequiredFields.length === 0 ? "text-emerald-600" : "text-amber-600"}`}>
                                  {missingRequiredFields.length === 0 ? "Ready to submit" : "Needs attention"}
                                </p>
                              </div>
                            </div>

                            {/* Section-wise Readiness Cards */}
                            <div className="grid gap-2 sm:grid-cols-2 lg:grid-cols-3">
                              {sectionReadiness.map((section) => (
                                <div key={section.name} className="flex items-center justify-between gap-3 rounded-[1.35rem] border border-slate-100 bg-white/60 p-3 shadow-sm">
                                  <span className="text-[10px] font-black uppercase tracking-tight text-slate-700 line-clamp-1">{section.name}</span>
                                  <span className={`shrink-0 rounded-full px-2 py-0.5 text-[8px] font-black uppercase ${
                                    section.isComplete 
                                      ? "bg-emerald-100 text-emerald-700" 
                                      : (section.isOptional ? "bg-slate-100 text-slate-500" : "bg-amber-100 text-amber-700")
                                  }`}>
                                    {section.status}
                                  </span>
                                </div>
                              ))}
                            </div>

                            {/* Missing Required Info List */}
                            {missingRequiredFields.length > 0 && (
                              <div className="rounded-[2rem] bg-amber-50/50 p-5 ring-1 ring-amber-200/50">
                                <h4 className="text-[11px] font-black uppercase tracking-widest text-amber-700">Missing Required Info</h4>
                                <ul className="mt-3 space-y-1.5">
                                  {missingRequiredFields.map((field) => (
                                    <li key={field} className="flex items-start gap-2 text-[11px] font-bold text-amber-900 leading-tight">
                                      <span className="mt-1 h-1 w-1 shrink-0 rounded-full bg-amber-500" />
                                      {field}
                                    </li>
                                  ))}
                                </ul>
                              </div>
                            )}

                            {/* Submit Action Panel */}
                            <div className={`rounded-[2.35rem] p-6 text-center shadow-lg transition-all ${
                              missingRequiredFields.length === 0 ? "bg-emerald-600 text-white" : "bg-slate-900 text-white"
                            }`}>
                              <h4 className="text-lg font-black">
                                {missingRequiredFields.length === 0 ? "Ready to submit!" : "Information missing"}
                              </h4>
                              <p className="mt-2 text-xs font-semibold opacity-80 leading-relaxed">
                                {missingRequiredFields.length === 0 
                                  ? "Your listing has enough information to be reviewed by our consultants."
                                  : "Please go back and fill in the required fields highlighted in amber."}
                              </p>
                              <div className="mt-6 flex flex-col gap-3">
                                <button 
                                  type="button" 
                                  onClick={submitForVerification}
                                  className={`rounded-full px-8 py-4 text-xs font-black uppercase tracking-widest transition shadow-md active:scale-95 ${
                                    missingRequiredFields.length === 0 
                                      ? "bg-white text-emerald-600 hover:bg-emerald-50" 
                                      : "bg-emerald-600 text-white hover:bg-emerald-700"
                                  }`}
                                >
                                  Submit for verification
                                </button>
                                <button 
                                  type="button" 
                                  onClick={saveDraft}
                                  className="text-[10px] font-black uppercase tracking-widest opacity-60 hover:opacity-100"
                                >
                                  Save as draft
                                </button>
                              </div>
                            </div>

                            {supportTicketMessage && (
                              <div className="rounded-[1.35rem] bg-emerald-50 text-emerald-900 p-4 text-center text-[10px] font-black uppercase tracking-wider border border-emerald-100 shadow-sm animate-in fade-in zoom-in-95 duration-300">
                                {supportTicketMessage}
                              </div>
                            )}
                          </>
                        );
                      })()}
                    </div>
                  )}
                  </div>
                  </CrystalSlab>            );
          })}

            {showSubmissionRecord && (
              <div className="mx-auto w-full max-w-4xl animate-in fade-in slide-in-from-bottom-4 duration-700 pb-20 pt-4 px-2">
                <div className="mb-6 flex justify-between items-center px-4">
                  <button 
                    onClick={() => setShowSubmissionRecord(false)} 
                    className="flex items-center gap-2 text-[10px] font-black uppercase tracking-widest text-emerald-600 hover:text-emerald-700 transition"
                  >
                    <LineIcon name="arrow-left" className="h-3 w-3" />
                    Back to form
                  </button>
                  <div className="flex gap-4">
                     <span className="text-[10px] font-black uppercase tracking-widest text-slate-300">Preview Mode</span>
                  </div>
                </div>

                <div className="bg-white p-5 sm:p-10 rounded-[2rem] shadow-xl border border-slate-100">
                  {/* Document Header */}
                  <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 border-b border-slate-50 pb-6 mb-8">
                    <div>
                      <div className="flex items-center gap-2 mb-1">
                        <span className="h-1.5 w-1.5 rounded-full bg-emerald-500 animate-pulse" />
                        <span className="text-[9px] font-black uppercase tracking-[0.2em] text-emerald-600">Navaxi Intake Record</span>
                      </div>
                      <h1 className="text-xl sm:text-2xl font-black text-slate-900 leading-tight">Listing Submission Record</h1>
                      <div className="flex flex-wrap items-center gap-x-4 gap-y-1 mt-1.5">
                        <p className="text-[9px] font-bold text-slate-400 uppercase tracking-[0.2em]">Ref: NAX-{submittedId.slice(-6).toUpperCase() || "DEMO"}</p>
                        <div className={`px-3 py-1 rounded-full text-[8px] font-black uppercase tracking-[0.2em] border transition-colors ${missingRequiredFields.length === 0 ? "bg-emerald-50 text-emerald-700 border-emerald-100" : "bg-amber-50 text-amber-700 border-amber-100"}`}>
                          {missingRequiredFields.length === 0 ? "Ready for verification" : "Needs attention"}
                        </div>
                      </div>
                    </div>
                  </div>

                  {/* Completion Summary */}
                  <div className="grid grid-cols-2 gap-3 mb-8">
                    <div className="bg-slate-50/50 p-4 rounded-2xl border border-slate-100">
                      <h4 className="text-[8px] font-black uppercase tracking-widest text-slate-400 mb-1">Journey Completion</h4>
                      <div className="flex items-end gap-1.5">
                        <span className="text-xl font-black text-slate-900 leading-none">{stageChecks.filter(Boolean).length}</span>
                        <span className="text-[10px] font-bold text-slate-400">/ {stageChecks.length}</span>
                      </div>
                    </div>
                    <div className="bg-slate-50/50 p-4 rounded-2xl border border-slate-100">
                      <h4 className="text-[8px] font-black uppercase tracking-widest text-slate-400 mb-1">Missing Required</h4>
                      <div className="flex items-end gap-1.5">
                        <span className={`text-xl font-black leading-none ${missingRequiredFields.length === 0 ? "text-emerald-600" : "text-amber-600"}`}>
                          {missingRequiredFields.length}
                        </span>
                        <span className="text-[10px] font-bold text-slate-400">fields</span>
                      </div>
                    </div>
                  </div>

                  {/* Primary reference image */}
                  <div className="mb-8">
                    <h3 className="mb-3 border-b border-slate-50 pb-1 text-[9px] font-black uppercase tracking-[0.2em] text-slate-400">Primary reference image</h3>
                    {images.length > 0 ? (
                      <div className="relative aspect-video w-full max-w-xl overflow-hidden rounded-2xl border border-slate-100 bg-slate-50">
                        <img src={images[0]} alt="Property Primary" className="w-full h-full object-cover" />
                        <div className="absolute bottom-3 left-3 bg-black/40 backdrop-blur-md text-white px-3 py-1 rounded-full text-[8px] font-black uppercase tracking-widest border border-white/10">
                          Main view
                        </div>
                      </div>
                    ) : (
                      <div className="bg-slate-50 border border-dashed border-slate-100 rounded-2xl p-6 text-center">
                        <span className="text-xl block mb-1">📸</span>
                        <span className="text-[10px] font-bold text-slate-400">No images provided.</span>
                      </div>
                    )}
                  </div>

                  {/* Record Content */}
                  <div className="space-y-4">
                    <RecordSection title="Property Identity">
                      <RecordRow label="City" value={city} />
                      <RecordRow label="Locality" value={location} />
                      <RecordRow label="Address" value={address} isFullWidth />
                      <RecordRow label="Pin code" value={pinCode} />
                      <RecordRow label="Location Marker" value={googlePin || (googlePinNeedsHelp ? "Help requested" : "")} />
                      <RecordRow label="Category" value={dimension} />
                      <RecordRow label="Purpose" value={purpose} />
                      <RecordRow label="Sub-category" value={subcategory} />
                      <RecordRow label="Title" value={title} isFullWidth />
                    </RecordSection>

                    <RecordSection title="Transaction Details">
                      <RecordRow label="Purpose" value={purpose} />
                      <RecordRow label="Price" value={price} />
                      <RecordRow label="Unit" value={priceUnit} />
                      <RecordRow label="Negotiable" value={isNegotiable} />
                      {propertyArea && <RecordRow label="Property Area" value={`${propertyArea} ${areaPriceUnit === "Other" ? otherAreaUnit : areaPriceUnit}${areaAccuracy === "approx" ? " (Approx.)" : ""}`} />}
                      {purpose === "Lease" && <RecordRow label="Lease tenure" value={leaseTenure === "Custom" ? customLeaseTenure : leaseTenure} />}                      <RecordRow label="Type" value={type} />
                      <RecordRow label="Status" value={status} />
                      <RecordRow label="Legal Status" value={legalStatus} />
                    </RecordSection>

                    {dimension === "Build Project" && (
                      <RecordSection title="Project Details">
                        <RecordRow label="Type" value={constructionType} />
                        <RecordRow label="Budget" value={projectBudget} />
                        <RecordRow label="Land" value={landStatus} />
                        <RecordRow label="Start" value={projectStartDate} />
                        <RecordRow label="Completion" value={targetCompletionDate} />
                      </RecordSection>
                    )}

                    <RecordSection title="Context">
                      {Object.entries(contextSelections).map(([k, v]) => (
                        <RecordRow key={k} label={k} value={v} />
                      ))}
                      <RecordRow label="Additional Context" value={localContext} isFullWidth />
                    </RecordSection>

                    <RecordSection title="Space Details">
                      <div className="grid grid-cols-2 sm:grid-cols-4 gap-2 sm:col-span-2">
                        {Object.entries(counts).map(([k, v]) => (
                          v > 0 && <RecordMiniCard key={k} label={k} value={v.toString()} />
                        ))}
                        {Object.values(counts).every(v => v === 0) && <div className="sm:col-span-2"><SafeDisplay value={null} fallback="No details provided." /></div>}
                      </div>
                    </RecordSection>

                    <RecordSection title="Features & Amenities">
                      <div className="flex flex-wrap gap-1.5 sm:col-span-2">
                        {Object.entries(features).filter(([k, v]) => v).map(([k]) => (
                          <span key={k} className="bg-emerald-50 text-emerald-700 px-3 py-1 rounded-full text-[9px] font-black uppercase tracking-wider border border-emerald-100">{k}</span>
                        ))}
                        {Object.values(features).every(v => !v) && <SafeDisplay value={null} fallback="None selected." />}
                      </div>
                    </RecordSection>

                    <RecordSection title="Media Summary">
                      <RecordRow label="Total Images" value={`${imageCount} images`} />
                      <RecordRow label="Video" value={video ? "Submitted" : "Not provided"} />
                    </RecordSection>

                    <RecordSection title="Highlights & Description">
                      <div className="flex flex-wrap gap-1.5 sm:col-span-2 mb-2">
                        {Object.entries(descriptionHighlights).filter(([k, v]) => v).map(([k]) => (
                          <span key={k} className="bg-slate-50 text-slate-700 px-3 py-1 rounded-full text-[9px] font-black uppercase tracking-wider border border-slate-100">{k}</span>
                        ))}
                      </div>
                      <RecordRow label="Description" value={description} isFullWidth />
                    </RecordSection>

                    <RecordSection title="Local Requirements">
                      <div className="flex flex-wrap gap-1.5 sm:col-span-2 mb-2">
                        {Object.entries(localRequirementSelections).filter(([k, v]) => v).map(([k]) => (
                          <span key={k} className="bg-amber-50 text-amber-700 px-3 py-1 rounded-full text-[9px] font-black uppercase tracking-wider border border-amber-100">{k}</span>
                        ))}
                      </div>
                      <RecordRow label="Notes" value={legalNote} isFullWidth />
                    </RecordSection>

                    <RecordSection title="Ownership & Contact">
                      <RecordRow label="Owner Name" value={ownershipDetails.listedUnder} />
                      <RecordRow label="Owner Phone" value={ownershipDetails.ownerPhone} />
                      <RecordRow label="Contact Person" value={pocDetails.isSameAsOwner ? "Owner" : (pocDetails.isSelf ? "Self" : contactRole)} />
                      {!pocDetails.isSameAsOwner && (
                        <>
                          <RecordRow label="POC Name" value={contactName} />
                          <RecordRow label="POC Phone" value={contactPhone} />
                        </>
                      )}
                      <RecordRow label="Communication" value={ownershipDetails.preference} />
                      <RecordRow 
                        label="Channels" 
                        value={Object.entries(ownershipDetails.channels).filter(([k, v]) => v).map(([k]) => k.charAt(0).toUpperCase() + k.slice(1)).join(", ")} 
                      />
                      <RecordRow 
                        label="Callback Window" 
                        value={`${ownerTiming.callbackDays?.join(", ") || ""} (${ownerTiming.callbackTimeRange.start}-${ownerTiming.callbackTimeRange.end})`} 
                      />
                      <RecordRow label="Authorization" value={authorityDetails.onBehalfOfOwner ? "Representing owner" : "Direct owner"} />
                      {authorityDetails.forOrganization && <RecordRow label="Organization" value={authorityDetails.organizationName} />}
                      <RecordSection title="" className="!mb-0 sm:col-span-2">
                        <RecordRow label="Auction interest" value={auctionRequested} />
                        <RecordRow label="Consultant support" value={needsConsultantHelp} />
                      </RecordSection>
                    </RecordSection>

                    {/* Image Appendix */}
                    <div className="pt-8 mt-8 border-t border-slate-50">
                      <h3 className="mb-6 border-b border-slate-50 pb-1 text-[9px] font-black uppercase tracking-[0.2em] text-slate-400">Image Appendix</h3>
                      {images.length > 0 ? (
                        <div className="grid grid-cols-2 sm:grid-cols-4 gap-4">
                          {images.map((url, i) => (
                            <div key={i} className="space-y-2">
                              <div className="aspect-square overflow-hidden rounded-xl border border-slate-100 shadow-sm">
                                <img src={url} alt={`Attachment ${i+1}`} className="w-full h-full object-cover" />
                              </div>
                              <p className="text-[8px] font-black uppercase tracking-widest text-slate-400 text-center">Image {i+1}</p>
                            </div>
                          ))}
                        </div>
                      ) : (
                        <p className="text-[10px] font-bold text-slate-400">No images archived.</p>
                      )}
                    </div>

                    {/* Declarations */}
                    <div className="pt-10 mt-10 space-y-3">
                      <DeclarationBlock 
                        title="Accuracy" 
                        content="Submitter confirms information provided is accurate and represents the current state." 
                      />
                      <DeclarationBlock 
                        title="Authorization" 
                        content="Submitter confirms they are the legal owner or explicitly authorized to list this property." 
                      />
                      <DeclarationBlock 
                        title="Consent" 
                        content="Submitter agrees to listing-related communication and verification by Navaxi." 
                      />
                    </div>

                    {/* Final Action */}
                    <div className="pt-12 mt-12 border-t border-slate-50 flex flex-col items-center gap-6">
                      {submittedFinal ? (
                        <div className="w-full bg-emerald-600 text-white p-8 rounded-3xl shadow-xl text-center animate-in zoom-in duration-500">
                           <div className="flex justify-center mb-3">
                             <div className="h-12 w-12 bg-white/20 rounded-full flex items-center justify-center">
                               <LineIcon name="check" className="h-6 w-6 text-white" />
                             </div>
                           </div>
                           <h4 className="text-xl font-black mb-2">Listing submitted for admin verification</h4>
                           <div className="mb-4 inline-flex items-center gap-2 bg-white/20 px-4 py-1.5 rounded-full">
                              <span className="h-1.5 w-1.5 rounded-full bg-white animate-pulse" />
                              <span className="text-[10px] font-black uppercase tracking-widest">Admin verification pending</span>
                           </div>
                           <p className="text-[11px] font-bold opacity-90 max-w-xs mx-auto leading-relaxed mb-4">
                             Usually, Navaxi sends a submission record to your registered email. 
                             Email delivery is being set up for this demo, so you may not receive an email yet.
                           </p>
                           <div className="mt-6 flex flex-wrap justify-center gap-2">
                             <button 
                               onClick={() => window.location.href = "/"} 
                               className="bg-white text-emerald-700 px-6 py-2.5 rounded-full text-[9px] font-black uppercase tracking-widest shadow-md"
                             >
                               Back to Home
                             </button>
                             <button 
                               onClick={() => window.location.href = "/demo-accounts"} 
                               className="bg-emerald-700/30 text-white border border-white/20 px-6 py-2.5 rounded-full text-[9px] font-black uppercase tracking-widest"
                             >
                               Workspace
                             </button>
                           </div>
                        </div>
                      ) : (
                        <div className="w-full flex flex-col items-center gap-4">
                          <button
                            onClick={handleFinalSubmit}
                            disabled={isSubmitting}
                            className={`w-full sm:w-auto min-w-[280px] bg-slate-950 text-white px-10 py-5 rounded-full text-[10px] font-black uppercase tracking-[0.2em] shadow-xl hover:bg-slate-800 transition-all active:scale-95 ${isSubmitting ? "opacity-50 cursor-not-allowed" : ""}`}
                          >
                            {isSubmitting ? "Submitting..." : "Submit final submission for verification"}
                          </button>
                          {submitError && (
                            <p className="text-[10px] font-bold text-red-500 mt-2">{submitError}</p>
                          )}
                          <button 
                            onClick={() => setShowSubmissionRecord(false)} 
                            className="text-[9px] font-black uppercase tracking-widest text-slate-400 hover:text-slate-600 transition"
                          >
                            Return to checklist
                          </button>
                        </div>
                      )}
                    </div>
                  </div>
                </div>
                
                <div className="mt-10 text-center">
                   <p className="text-[9px] font-black uppercase tracking-[0.3em] text-slate-300">End of Record</p>
                </div>
              </div>
            )}
          </div>
        </div>
      </section>

      {/* Under Construction Popup */}
      {constructionPopup.show && (
        <div className="fixed inset-0 z-[2000] flex items-center justify-center bg-slate-900/20 backdrop-blur-sm px-4">
          <div className="w-full max-w-sm rounded-[1.5rem] bg-white p-6 shadow-2xl ring-1 ring-slate-200 animate-in fade-in zoom-in-95 duration-200">
            <h3 className="text-lg font-black tracking-tight text-slate-950">This page is under construction.</h3>
            <p className="mt-2 text-sm font-semibold text-slate-500">
              {constructionPopup.type === "admin" ? "Admin access will be enabled soon." : "Account creation will be enabled soon."}
            </p>
            <button
              onClick={() => setConstructionPopup({ ...constructionPopup, show: false })}
              className="mt-6 w-full rounded-xl bg-slate-950 py-3 text-sm font-black text-white transition active:scale-95 shadow-lg shadow-slate-900/10"
            >
              Understood
            </button>
          </div>
        </div>
      )}
    </main>
  );
}

export default function ListPropertyPage() {
  return (
    <Suspense fallback={<div className="min-h-screen bg-slate-100" />}>
      <ListPropertyContent />
    </Suspense>
  );
}



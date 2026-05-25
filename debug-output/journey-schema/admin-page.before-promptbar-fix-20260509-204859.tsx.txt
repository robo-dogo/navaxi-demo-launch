"use client";

import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { properties } from "@/data/properties";

type PropertySource = "starter" | "user" | "stress";

type Property = {
  id: string | number;
  title?: string;
  location?: string;
  city?: string;
  price?: string | number;
  type?: string;
  status?: string;
  bedrooms?: string | number;
  bathrooms?: string | number;
  area?: string | number;
  lat?: string | number;
  lng?: string | number;
  ownerName?: string;
  ownerEmail?: string;
  ownerPhone?: string;
  contactName?: string;
  contactEmail?: string;
  contactPhone?: string;
  description?: string;
  image?: string;
  landmark?: string;
  nearbySchool?: string;
  waterSupply?: string;
  propertyAge?: string | number;
  age?: string | number;
  [key: string]: unknown;
};

type AdminProperty = Property & {
  __source: PropertySource;
};

type Enquiry = {
  id?: string;
  propertyId?: string | number;
  propertyTitle?: string;
  name?: string;
  phone?: string;
  email?: string;
  message?: string;
  createdAt?: string;
  [key: string]: unknown;
};

type FieldSetting = {
  id?: string;
  key: string;
  fieldKey?: string;
  name?: string;
  label: string;
  visible?: boolean;
  isVisible?: boolean;
  hidden?: boolean;
  isCore?: boolean;
  type?: "text" | "number" | "boolean" | "select" | string;
  inputType?: string;
  options?: string[];
  [key: string]: unknown;
};

type BlacklistRecord = {
  id: string;
  propertyId: string | number;
  propertyTitle: string;
  reason: string;
  notes: string;
  lat: string;
  lng: string;
  createdAt: string;
};

type AdminMessage = {
  id: string;
  targetType: "property_owner" | "enquiry_user" | "general_user";
  propertyId?: string | number;
  propertyTitle?: string;
  recipientName: string;
  recipientEmail: string;
  recipientPhone: string;
  subject: string;
  message: string;
  createdAt: string;
  status: "stored_local_only";
};

type FilterOption = {
  value: string;
  label: string;
};

const STORAGE_KEYS = {
  savedProperties: "stayfinder_saved_properties",
  fieldSettings: "stayfinder_property_fields",
  stressTestProperties: "stayfinder_stress_test_properties",
  stressBackupFields: "stayfinder_backup_property_fields_before_stress",
  enquiries: "stayfinder_property_enquiries",
  favoriteIds: "stayfinder_favorite_property_ids",
  blacklist: "stayfinder_blacklisted_properties",
  adminMessages: "stayfinder_admin_messages",
};

const PRICE_MIN_LIMIT = 1000;
const PRICE_MAX_LIMIT = 10000000;
const ROOM_MAX_LIMIT = 27;
const PROPERTY_AGE_MAX_LIMIT = 100;
const FALLBACK_AREA_MAX = 50000;

const defaultSelectFields: FieldSetting[] = [
  { key: "houseType", label: "House Type", type: "select", visible: true, isCore: false },
  { key: "waterSupply", label: "Water Supply", type: "select", visible: true, isCore: false },
  { key: "landmark", label: "Landmark", type: "text", visible: true, isCore: false },
];

const defaultBooleanFields: FieldSetting[] = [
  { key: "wifi", label: "Wi-Fi", type: "boolean", visible: true, isCore: false },
  { key: "parking", label: "Parking", type: "boolean", visible: true, isCore: false },
  { key: "furnished", label: "Furnished", type: "boolean", visible: true, isCore: false },
  { key: "petFriendly", label: "Pet Friendly", type: "boolean", visible: true, isCore: false },
  { key: "balcony", label: "Balcony", type: "boolean", visible: true, isCore: true },
  { key: "gardenArea", label: "Garden", type: "boolean", visible: true, isCore: true },
  { key: "terraceArea", label: "Terrace", type: "boolean", visible: true, isCore: true },
  { key: "lift", label: "Lift", type: "boolean", visible: true, isCore: false },
  { key: "powerBackup", label: "Power Backup", type: "boolean", visible: true, isCore: false },
  { key: "gatedSociety", label: "Gated Society", type: "boolean", visible: true, isCore: false },
  { key: "solarPowered", label: "Solar Powered", type: "boolean", visible: true, isCore: false },
  { key: "coWorkingSpace", label: "Co-working", type: "boolean", visible: true, isCore: false },
  { key: "hotelStay", label: "Hotel Stay", type: "boolean", visible: true, isCore: false },
  { key: "sublettingAllowed", label: "Subletting", type: "boolean", visible: true, isCore: false },
  { key: "roommateFriendly", label: "Roommate", type: "boolean", visible: true, isCore: false },
];

const emptyEditForm: Partial<Property> = {
  title: "",
  location: "",
  city: "",
  price: "",
  type: "",
  status: "",
  bedrooms: "",
  bathrooms: "",
  area: "",
  lat: "",
  lng: "",
  landmark: "",
  waterSupply: "",
  propertyAge: "",
  ownerName: "",
  ownerEmail: "",
  ownerPhone: "",
  description: "",
};

const emptyGeneralMessage: AdminMessage = {
  id: "",
  targetType: "general_user",
  recipientName: "",
  recipientEmail: "",
  recipientPhone: "",
  subject: "",
  message: "",
  createdAt: "",
  status: "stored_local_only",
};

function safeText(value: unknown): string {
  if (value === null || value === undefined) return "";
  if (typeof value === "boolean") return value ? "Yes" : "No";
  return String(value);
}

function normalizeValue(value: unknown): string {
  return safeText(value).trim().toLowerCase().replace(/\s+/g, " ");
}

function slugifyFieldKey(label: string): string {
  return label
    .trim()
    .toLowerCase()
    .replace(/[^a-z0-9\s-]/g, "")
    .replace(/[\s-]+(.)/g, (_, char: string) => char.toUpperCase())
    .replace(/^[A-Z]/, (char) => char.toLowerCase());
}

function getFieldKey(field: FieldSetting): string {
  return safeText(field.key || field.fieldKey || field.id);
}

function getFieldLabel(field: FieldSetting): string {
  return safeText(field.label || field.name || field.key || field.fieldKey || field.id);
}

function parseNumber(value: unknown): number | null {
  const text = safeText(value).trim();
  if (!text) return null;

  const cleaned = text.replace(/[^\d.-]/g, "");
  if (!cleaned) return null;

  const parsed = Number(cleaned);
  return Number.isFinite(parsed) ? parsed : null;
}

function truthyFeature(value: unknown): boolean {
  const normalized = normalizeValue(value);
  if (!normalized) return false;

  return !["no", "false", "0", "none", "not available", "na", "n/a"].includes(normalized);
}

function readArrayFromStorage<T>(key: string): T[] {
  try {
    const raw = localStorage.getItem(key);
    const parsed = raw ? JSON.parse(raw) : [];
    return Array.isArray(parsed) ? parsed : [];
  } catch {
    return [];
  }
}

function writeArrayToStorage<T>(key: string, value: T[]) {
  localStorage.setItem(key, JSON.stringify(value));
}

function makeId(prefix: string) {
  return `${prefix}-${Date.now()}-${Math.random().toString(16).slice(2)}`;
}

function formatDate(value?: string) {
  if (!value) return "No date";
  const date = new Date(value);
  return Number.isNaN(date.getTime()) ? value : date.toLocaleString();
}

function formatMoney(value: number) {
  return `â‚¹${value.toLocaleString("en-IN")}`;
}

function downloadJson(filename: string, data: unknown) {
  const json = JSON.stringify(data, null, 2);
  const blob = new Blob([json], { type: "application/json" });
  const url = URL.createObjectURL(blob);

  const anchor = document.createElement("a");
  anchor.href = url;
  anchor.download = filename;
  anchor.click();

  URL.revokeObjectURL(url);
}

function buildCleanOptions(values: unknown[]): FilterOption[] {
  const blocked = new Set(["", "undefined", "null", "nan", "yes", "no"]);
  const map = new Map<string, string>();

  values.forEach((value) => {
    const label = safeText(value).trim();
    const normalized = normalizeValue(label);

    if (blocked.has(normalized)) return;

    if (!map.has(normalized)) {
      map.set(normalized, label);
    }
  });

  return Array.from(map.entries())
    .map(([value, label]) => ({ value, label }))
    .sort((a, b) => a.label.localeCompare(b.label));
}

function searchablePropertyText(property: AdminProperty) {
  return Object.entries(property)
    .filter(([key]) => key !== "__source")
    .map(([, value]) => safeText(value))
    .join(" ")
    .concat(` ${property.__source}`)
    .toLowerCase();
}

function getOwnerName(property: Property) {
  return safeText(property.ownerName) || safeText(property.contactName) || "Property Owner";
}

function getOwnerEmail(property: Property) {
  return safeText(property.ownerEmail) || safeText(property.contactEmail);
}

function getOwnerPhone(property: Property) {
  return safeText(property.ownerPhone) || safeText(property.contactPhone);
}

function getLandmark(property: Property) {
  return safeText(property.landmark) || safeText(property.nearbySchool);
}

function getPropertyAge(property: Property) {
  return parseNumber(property.propertyAge) ?? parseNumber(property.age);
}

function hasCoordinates(property: Property) {
  return safeText(property.lat).trim() !== "" && safeText(property.lng).trim() !== "";
}

function compactInputClass() {
  return "h-10 rounded-lg border border-slate-200 bg-white px-3 text-sm outline-none focus:border-emerald-500";
}

function StatCard({
  title,
  value,
  note,
}: {
  title: string;
  value: string | number;
  note: string;
}) {
  return (
    <div className="rounded-2xl border border-slate-200 bg-white p-4 shadow-sm">
      <p className="text-xs font-semibold uppercase tracking-wide text-slate-500">{title}</p>
      <p className="mt-1 text-2xl font-black text-slate-900">{value}</p>
      <p className="mt-1 text-xs text-slate-600">{note}</p>
    </div>
  );
}

function CompactFilterBox({
  title,
  children,
}: {
  title: string;
  children: React.ReactNode;
}) {
  return (
    <div className="rounded-xl border border-slate-200 bg-slate-50 p-3">
      <h3 className="mb-2 text-xs font-black uppercase tracking-wide text-slate-600">
        {title}
      </h3>
      <div className="grid gap-2 sm:grid-cols-2 lg:grid-cols-4">{children}</div>
    </div>
  );
}

export default function AdminPage() {
  const [mounted, setMounted] = useState(false);

  const [savedProperties, setSavedProperties] = useState<Property[]>([]);
  const [stressProperties, setStressProperties] = useState<Property[]>([]);
  const [enquiries, setEnquiries] = useState<Enquiry[]>([]);
  const [favoriteIds, setFavoriteIds] = useState<Array<string | number>>([]);
  const [fieldSettings, setFieldSettings] = useState<FieldSetting[]>([]);
  const [blacklist, setBlacklist] = useState<BlacklistRecord[]>([]);
  const [adminMessages, setAdminMessages] = useState<AdminMessage[]>([]);
  const [hasStressBackup, setHasStressBackup] = useState(false);

  const [listingQuery, setListingQuery] = useState("");
  const [listingCity, setListingCity] = useState("all");
  const [listingType, setListingType] = useState("all");
  const [listingStatus, setListingStatus] = useState("all");
  const [listingSource, setListingSource] = useState<"all" | PropertySource>("all");
  const [coordinateFilter, setCoordinateFilter] = useState<"all" | "with" | "without">("all");
  const [favoriteFilter, setFavoriteFilter] = useState(false);
  const [blacklistFilter, setBlacklistFilter] = useState<"all" | "only" | "exclude">("all");

  const [priceMin, setPriceMin] = useState(PRICE_MIN_LIMIT);
  const [priceMax, setPriceMax] = useState(PRICE_MAX_LIMIT);
  const [areaMin, setAreaMin] = useState(0);
  const [areaMax, setAreaMax] = useState(FALLBACK_AREA_MAX);
  const [bedroomMin, setBedroomMin] = useState(0);
  const [bathroomMin, setBathroomMin] = useState(0);
  const [propertyAgeMax, setPropertyAgeMax] = useState(PROPERTY_AGE_MAX_LIMIT);
  const [waterSupplyFilter, setWaterSupplyFilter] = useState("all");
  const [landmarkFilter, setLandmarkFilter] = useState("all");

  const [fieldSelectFilters, setFieldSelectFilters] = useState<Record<string, string>>({});
  const [activeSwitchFilters, setActiveSwitchFilters] = useState<Record<string, boolean>>({});

  const [enquiryQuery, setEnquiryQuery] = useState("");
  const [favoriteQuery, setFavoriteQuery] = useState("");
  const [blacklistQuery, setBlacklistQuery] = useState("");

  const [editingProperty, setEditingProperty] = useState<AdminProperty | null>(null);
  const [editForm, setEditForm] = useState<Partial<Property>>(emptyEditForm);

  const [messageDraft, setMessageDraft] = useState<Partial<AdminMessage>>({});
  const [blacklistDraft, setBlacklistDraft] = useState<Partial<BlacklistRecord>>({});
  const [generalMessage, setGeneralMessage] = useState<AdminMessage>(emptyGeneralMessage);

  const [newDimensionLabel, setNewDimensionLabel] = useState("");
  const [newDimensionType, setNewDimensionType] = useState<
    "text" | "number" | "boolean" | "select"
  >("text");
  const [newDimensionOptions, setNewDimensionOptions] = useState("");

  function loadAdminData() {
    setSavedProperties(readArrayFromStorage<Property>(STORAGE_KEYS.savedProperties));
    setStressProperties(readArrayFromStorage<Property>(STORAGE_KEYS.stressTestProperties));
    setEnquiries(readArrayFromStorage<Enquiry>(STORAGE_KEYS.enquiries));
    setFavoriteIds(readArrayFromStorage<string | number>(STORAGE_KEYS.favoriteIds));
    setFieldSettings(readArrayFromStorage<FieldSetting>(STORAGE_KEYS.fieldSettings));
    setBlacklist(readArrayFromStorage<BlacklistRecord>(STORAGE_KEYS.blacklist));
    setAdminMessages(readArrayFromStorage<AdminMessage>(STORAGE_KEYS.adminMessages));
    setHasStressBackup(Boolean(localStorage.getItem(STORAGE_KEYS.stressBackupFields)));
  }

  useEffect(() => {
    setMounted(true);
    loadAdminData();
  }, []);

  const allProperties = useMemo<AdminProperty[]>(() => {
    const starter = (properties as Property[]).map((property) => ({
      ...property,
      __source: "starter" as const,
    }));

    const user = savedProperties.map((property) => ({
      ...property,
      __source: "user" as const,
    }));

    const stress = stressProperties.map((property) => ({
      ...property,
      __source: "stress" as const,
    }));

    return [...starter, ...user, ...stress];
  }, [savedProperties, stressProperties]);

  const areaBounds = useMemo(() => {
    const areas = allProperties
      .map((property) => parseNumber(property.area))
      .filter((area): area is number => area !== null);

    if (areas.length === 0) return { min: 0, max: FALLBACK_AREA_MAX };

    return {
      min: 0,
      max: Math.max(FALLBACK_AREA_MAX, Math.ceil(Math.max(...areas))),
    };
  }, [allProperties]);

  useEffect(() => {
    setAreaMin(areaBounds.min);
    setAreaMax(areaBounds.max);
  }, [areaBounds.min, areaBounds.max]);

  const mergedFields = useMemo(() => {
    const map = new Map<string, FieldSetting>();

    [...defaultSelectFields, ...defaultBooleanFields, ...fieldSettings].forEach((field) => {
      if (!getFieldKey(field) || !field.label) return;

      const label = field.label.toLowerCase().includes("nearby school")
        ? "Landmark"
        : field.label;

      map.set(getFieldKey(field), {
        ...field,
        label,
        visible: field.visible !== false,
      });
    });

    return Array.from(map.values()).filter((field) => field.visible !== false);
  }, [fieldSettings]);

  const switchFields = useMemo(() => {
    return mergedFields.filter((field) => field.type === "boolean");
  }, [mergedFields]);

  const selectFields = useMemo(() => {
    const blocked = new Set([
      "title",
      "location",
      "city",
      "price",
      "type",
      "status",
      "description",
      "image",
      "lat",
      "lng",
      "ownerName",
      "ownerEmail",
      "ownerPhone",
      "contactName",
      "contactEmail",
      "contactPhone",
      "bedrooms",
      "bathrooms",
      "area",
      "landmark",
      "nearbySchool",
      "waterSupply",
      "propertyAge",
      "age",
    ]);

    return mergedFields.filter((field) => {
      const fieldKey = getFieldKey(field);
      if (blocked.has(fieldKey)) return false;
      if (field.type === "boolean") return false;

      const optionsFromData = buildCleanOptions(allProperties.map((property) => property[fieldKey]));
      const optionsFromField = Array.isArray(field.options) ? field.options : [];

      return optionsFromData.length > 0 || optionsFromField.length > 0;
    });
  }, [mergedFields, allProperties]);

  const blacklistedIds = useMemo(() => {
    return new Set(blacklist.map((item) => String(item.propertyId)));
  }, [blacklist]);

  const favoriteIdSet = useMemo(() => {
    return new Set(favoriteIds.map((id) => String(id)));
  }, [favoriteIds]);

  const cityOptions = useMemo(() => {
    return buildCleanOptions(allProperties.map((property) => property.city));
  }, [allProperties]);

  const typeOptions = useMemo(() => {
    return buildCleanOptions(allProperties.map((property) => property.type));
  }, [allProperties]);

  const statusOptions = useMemo(() => {
    return buildCleanOptions(allProperties.map((property) => property.status));
  }, [allProperties]);

  const landmarkOptions = useMemo(() => {
    return buildCleanOptions(
      allProperties.flatMap((property) => [property.landmark, property.nearbySchool])
    );
  }, [allProperties]);

  const waterSupplyOptions = useMemo(() => {
    const dataOptions = buildCleanOptions(allProperties.map((property) => property.waterSupply));

    if (dataOptions.length > 0) return dataOptions;

    return buildCleanOptions(["24x7", "Municipal", "Borewell", "Tanker", "Limited"]);
  }, [allProperties]);

  const priceFilterActive = priceMin !== PRICE_MIN_LIMIT || priceMax !== PRICE_MAX_LIMIT;
  const areaFilterActive = areaMin !== areaBounds.min || areaMax !== areaBounds.max;
  const bedroomFilterActive = bedroomMin > 0;
  const bathroomFilterActive = bathroomMin > 0;
  const propertyAgeFilterActive = propertyAgeMax < PROPERTY_AGE_MAX_LIMIT;

  const filteredProperties = useMemo(() => {
    const query = listingQuery.trim().toLowerCase();

    return allProperties.filter((property) => {
      const propertyId = String(property.id);

      const propertyCity = normalizeValue(property.city);
      const propertyType = normalizeValue(property.type);
      const propertyStatus = normalizeValue(property.status);
      const propertyPrice = parseNumber(property.price);
      const propertyArea = parseNumber(property.area);
      const propertyBedrooms = parseNumber(property.bedrooms);
      const propertyBathrooms = parseNumber(property.bathrooms);
      const propertyAge = getPropertyAge(property);
      const propertyLandmark = normalizeValue(getLandmark(property));
      const propertyWaterSupply = normalizeValue(property.waterSupply);

      const propertyHasCoordinates = hasCoordinates(property);
      const propertyIsFavorite = favoriteIdSet.has(propertyId);
      const propertyIsBlacklisted = blacklistedIds.has(propertyId);

      if (query && !searchablePropertyText(property).includes(query)) return false;

      if (listingCity !== "all" && propertyCity !== listingCity) return false;
      if (listingType !== "all" && propertyType !== listingType) return false;
      if (listingStatus !== "all" && propertyStatus !== listingStatus) return false;
      if (listingSource !== "all" && property.__source !== listingSource) return false;

      if (priceFilterActive) {
        if (propertyPrice === null) return false;
        if (propertyPrice < priceMin || propertyPrice > priceMax) return false;
      }

      if (areaFilterActive) {
        if (propertyArea === null) return false;
        if (propertyArea < areaMin || propertyArea > areaMax) return false;
      }

      if (bedroomFilterActive && (propertyBedrooms === null || propertyBedrooms < bedroomMin)) {
        return false;
      }

      if (bathroomFilterActive && (propertyBathrooms === null || propertyBathrooms < bathroomMin)) {
        return false;
      }

      if (propertyAgeFilterActive && (propertyAge === null || propertyAge > propertyAgeMax)) {
        return false;
      }

      if (landmarkFilter !== "all" && propertyLandmark !== landmarkFilter) return false;
      if (waterSupplyFilter !== "all" && propertyWaterSupply !== waterSupplyFilter) return false;

      if (coordinateFilter === "with" && !propertyHasCoordinates) return false;
      if (coordinateFilter === "without" && propertyHasCoordinates) return false;

      if (favoriteFilter && !propertyIsFavorite) return false;

      if (blacklistFilter === "only" && !propertyIsBlacklisted) return false;
      if (blacklistFilter === "exclude" && propertyIsBlacklisted) return false;

      for (const [fieldKey, selectedValue] of Object.entries(fieldSelectFilters)) {
        if (!selectedValue || selectedValue === "all") continue;

        const propertyValue = normalizeValue(property[fieldKey]);

        if (propertyValue !== selectedValue) return false;
      }

      for (const [fieldKey, required] of Object.entries(activeSwitchFilters)) {
        if (!required) continue;

        if (!truthyFeature(property[fieldKey])) return false;
      }

      return true;
    });
  }, [
    allProperties,
    listingQuery,
    listingCity,
    listingType,
    listingStatus,
    listingSource,
    priceFilterActive,
    priceMin,
    priceMax,
    areaFilterActive,
    areaMin,
    areaMax,
    bedroomFilterActive,
    bedroomMin,
    bathroomFilterActive,
    bathroomMin,
    propertyAgeFilterActive,
    propertyAgeMax,
    landmarkFilter,
    waterSupplyFilter,
    coordinateFilter,
    favoriteFilter,
    blacklistFilter,
    fieldSelectFilters,
    activeSwitchFilters,
    favoriteIdSet,
    blacklistedIds,
  ]);

  const filteredEnquiries = useMemo(() => {
    const query = enquiryQuery.trim().toLowerCase();

    if (!query) return enquiries;

    return enquiries.filter((enquiry) =>
      Object.values(enquiry).map(safeText).join(" ").toLowerCase().includes(query)
    );
  }, [enquiries, enquiryQuery]);

  const filteredFavoriteIds = useMemo(() => {
    const query = favoriteQuery.trim().toLowerCase();

    if (!query) return favoriteIds;

    return favoriteIds.filter((id) => {
      const property = allProperties.find((item) => String(item.id) === String(id));
      const text = property ? searchablePropertyText(property) : safeText(id).toLowerCase();
      return text.includes(query);
    });
  }, [favoriteIds, favoriteQuery, allProperties]);

  const filteredBlacklist = useMemo(() => {
    const query = blacklistQuery.trim().toLowerCase();

    if (!query) return blacklist;

    return blacklist.filter((item) =>
      Object.values(item).map(safeText).join(" ").toLowerCase().includes(query)
    );
  }, [blacklist, blacklistQuery]);

  function resetListingFilters() {
    setListingQuery("");
    setListingCity("all");
    setListingType("all");
    setListingStatus("all");
    setListingSource("all");
    setCoordinateFilter("all");
    setFavoriteFilter(false);
    setBlacklistFilter("all");
    setPriceMin(PRICE_MIN_LIMIT);
    setPriceMax(PRICE_MAX_LIMIT);
    setAreaMin(areaBounds.min);
    setAreaMax(areaBounds.max);
    setBedroomMin(0);
    setBathroomMin(0);
    setPropertyAgeMax(PROPERTY_AGE_MAX_LIMIT);
    setLandmarkFilter("all");
    setWaterSupplyFilter("all");
    setFieldSelectFilters({});
    setActiveSwitchFilters({});
  }

  function saveFieldSettings(nextFields: FieldSetting[]) {
    writeArrayToStorage(STORAGE_KEYS.fieldSettings, nextFields);
    setFieldSettings(nextFields);
  }

  function addDimension() {
    const label = newDimensionLabel.trim();

    if (!label) {
      alert("Add a dimension name.");
      return;
    }

    const key = slugifyFieldKey(label);

    if (!key) {
      alert("Use a clearer dimension name.");
      return;
    }

    const alreadyExists = mergedFields.some((field) => getFieldKey(field) === key);

    if (alreadyExists) {
      alert("This dimension already exists.");
      return;
    }

    const options =
      newDimensionType === "select"
        ? newDimensionOptions
            .split(",")
            .map((option) => option.trim())
            .filter(Boolean)
        : [];

    const nextField: FieldSetting = {
      id: key,
      key,
      fieldKey: key,
      name: label,
      label,
      type: newDimensionType,
      inputType: newDimensionType,
      visible: true,
      isVisible: true,
      hidden: false,
      isCore: false,
      options,
      createdBy: "admin_quick_add",
      createdAt: new Date().toISOString(),
    };

    saveFieldSettings([...fieldSettings, nextField]);

    setNewDimensionLabel("");
    setNewDimensionType("text");
    setNewDimensionOptions("");
  }

  function toggleDimensionVisibility(key: string) {
    const nextFields = fieldSettings.map((field) => {
      const fieldKey = getFieldKey(field);

      if (fieldKey !== key) return field;

      const nextVisible = field.visible === false || field.hidden === true ? true : false;

      return {
        ...field,
        visible: nextVisible,
        isVisible: nextVisible,
        hidden: !nextVisible,
      };
    });

    saveFieldSettings(nextFields);
  }

  function removeDimension(key: string) {
    const confirmed = window.confirm("Delete this custom dimension permanently?");

    if (!confirmed) return;

    const nextFields = fieldSettings.filter((field) => getFieldKey(field) !== key);

    saveFieldSettings(nextFields);
  }

  function saveAdminMessage(message: Omit<AdminMessage, "id" | "createdAt" | "status">) {
    const nextMessage: AdminMessage = {
      ...message,
      id: makeId("msg"),
      createdAt: new Date().toISOString(),
      status: "stored_local_only",
    };

    const nextMessages = [nextMessage, ...adminMessages];

    writeArrayToStorage(STORAGE_KEYS.adminMessages, nextMessages);
    setAdminMessages(nextMessages);
  }

  function openEdit(property: AdminProperty) {
    setEditingProperty(property);

    setEditForm({
      title: property.title || "",
      location: property.location || "",
      city: property.city || "",
      price: property.price || "",
      type: property.type || "",
      status: property.status || "",
      bedrooms: property.bedrooms || "",
      bathrooms: property.bathrooms || "",
      area: property.area || "",
      lat: property.lat || "",
      lng: property.lng || "",
      landmark: getLandmark(property),
      waterSupply: property.waterSupply || "",
      propertyAge: property.propertyAge || property.age || "",
      ownerName: property.ownerName || property.contactName || "",
      ownerEmail: property.ownerEmail || property.contactEmail || "",
      ownerPhone: property.ownerPhone || property.contactPhone || "",
      description: property.description || "",
    });
  }

  function saveEditedProperty() {
    if (!editingProperty) return;

    if (editingProperty.__source === "starter") {
      alert("Starter properties are code data. Edit starter properties in data/properties.ts.");
      return;
    }

    const updatedProperty: Property = {
      ...editingProperty,
      ...editForm,
      id: editingProperty.id,
    };

    delete (updatedProperty as Record<string, unknown>).__source;

    if (editingProperty.__source === "user") {
      const next = savedProperties.map((property) =>
        String(property.id) === String(editingProperty.id) ? updatedProperty : property
      );

      writeArrayToStorage(STORAGE_KEYS.savedProperties, next);
      setSavedProperties(next);
    }

    if (editingProperty.__source === "stress") {
      const next = stressProperties.map((property) =>
        String(property.id) === String(editingProperty.id) ? updatedProperty : property
      );

      writeArrayToStorage(STORAGE_KEYS.stressTestProperties, next);
      setStressProperties(next);
    }

    saveAdminMessage({
      targetType: "property_owner",
      propertyId: editingProperty.id,
      propertyTitle: safeText(editingProperty.title),
      recipientName: getOwnerName(editingProperty),
      recipientEmail: getOwnerEmail(editingProperty),
      recipientPhone: getOwnerPhone(editingProperty),
      subject: "Your StayFinder listing was modified",
      message:
        "Your property listing was modified by the StayFinder admin team. Please contact support if you need clarification.",
    });

    setEditingProperty(null);
    setEditForm(emptyEditForm);
  }

  function deleteProperty(property: AdminProperty) {
    if (property.__source === "starter") {
      alert("Starter properties are code data. Blacklist them instead of deleting.");
      return;
    }

    const confirmed = window.confirm("Delete this property from local prototype storage?");

    if (!confirmed) return;

    if (property.__source === "user") {
      const next = savedProperties.filter((item) => String(item.id) !== String(property.id));
      writeArrayToStorage(STORAGE_KEYS.savedProperties, next);
      setSavedProperties(next);
    }

    if (property.__source === "stress") {
      const next = stressProperties.filter((item) => String(item.id) !== String(property.id));
      writeArrayToStorage(STORAGE_KEYS.stressTestProperties, next);
      setStressProperties(next);
    }

    saveAdminMessage({
      targetType: "property_owner",
      propertyId: property.id,
      propertyTitle: safeText(property.title),
      recipientName: getOwnerName(property),
      recipientEmail: getOwnerEmail(property),
      recipientPhone: getOwnerPhone(property),
      subject: "Your StayFinder listing was removed",
      message:
        "Your property listing was removed by the StayFinder admin team. This may happen if a listing is outdated, incorrect, duplicated, or against community guidelines.",
    });
  }

  function openOwnerMessage(property: AdminProperty, subject = "Message from StayFinder admin") {
    setMessageDraft({
      targetType: "property_owner",
      propertyId: property.id,
      propertyTitle: safeText(property.title),
      recipientName: getOwnerName(property),
      recipientEmail: getOwnerEmail(property),
      recipientPhone: getOwnerPhone(property),
      subject,
      message: "",
    });
  }

  function sendDraftMessage() {
    if (!messageDraft.recipientEmail && !messageDraft.recipientPhone) {
      alert("Add recipient email or phone before saving message.");
      return;
    }

    if (!messageDraft.subject || !messageDraft.message) {
      alert("Add subject and message.");
      return;
    }

    saveAdminMessage({
      targetType: messageDraft.targetType || "property_owner",
      propertyId: messageDraft.propertyId,
      propertyTitle: messageDraft.propertyTitle,
      recipientName: safeText(messageDraft.recipientName),
      recipientEmail: safeText(messageDraft.recipientEmail),
      recipientPhone: safeText(messageDraft.recipientPhone),
      subject: safeText(messageDraft.subject),
      message: safeText(messageDraft.message),
    });

    setMessageDraft({});
  }

  function openBlacklist(property: AdminProperty) {
    setBlacklistDraft({
      propertyId: property.id,
      propertyTitle: safeText(property.title),
      reason: "",
      notes: "",
      lat: safeText(property.lat),
      lng: safeText(property.lng),
    });
  }

  function saveBlacklistRecord() {
    if (!blacklistDraft.propertyId) return;

    if (!blacklistDraft.reason) {
      alert("Add blacklist reason.");
      return;
    }

    const property = allProperties.find(
      (item) => String(item.id) === String(blacklistDraft.propertyId)
    );

    const nextRecord: BlacklistRecord = {
      id: makeId("blacklist"),
      propertyId: blacklistDraft.propertyId,
      propertyTitle: safeText(blacklistDraft.propertyTitle),
      reason: safeText(blacklistDraft.reason),
      notes: safeText(blacklistDraft.notes),
      lat: safeText(blacklistDraft.lat),
      lng: safeText(blacklistDraft.lng),
      createdAt: new Date().toISOString(),
    };

    const nextBlacklist = [
      nextRecord,
      ...blacklist.filter(
        (item) => String(item.propertyId) !== String(blacklistDraft.propertyId)
      ),
    ];

    writeArrayToStorage(STORAGE_KEYS.blacklist, nextBlacklist);
    setBlacklist(nextBlacklist);

    if (property) {
      saveAdminMessage({
        targetType: "property_owner",
        propertyId: property.id,
        propertyTitle: safeText(property.title),
        recipientName: getOwnerName(property),
        recipientEmail: getOwnerEmail(property),
        recipientPhone: getOwnerPhone(property),
        subject: "Your StayFinder listing was flagged",
        message:
          "Your property listing was flagged by the StayFinder admin team. Reason: " +
          safeText(blacklistDraft.reason),
      });
    }

    setBlacklistDraft({});
  }

  function removeBlacklistRecord(recordId: string) {
    const confirmed = window.confirm("Remove this property from blacklist?");

    if (!confirmed) return;

    const next = blacklist.filter((item) => item.id !== recordId);

    writeArrayToStorage(STORAGE_KEYS.blacklist, next);
    setBlacklist(next);
  }

  function deleteEnquiry(enquiryToDelete: Enquiry) {
    const confirmed = window.confirm("Delete this enquiry?");

    if (!confirmed) return;

    const next = enquiries.filter((enquiry) => enquiry !== enquiryToDelete);

    writeArrayToStorage(STORAGE_KEYS.enquiries, next);
    setEnquiries(next);
  }

  function openEnquiryMessage(enquiry: Enquiry) {
    setMessageDraft({
      targetType: "enquiry_user",
      propertyId: enquiry.propertyId,
      propertyTitle: enquiry.propertyTitle,
      recipientName: safeText(enquiry.name),
      recipientEmail: safeText(enquiry.email),
      recipientPhone: safeText(enquiry.phone),
      subject: "Regarding your StayFinder enquiry",
      message: "",
    });
  }

  function removeFavorite(idToRemove: string | number) {
    const next = favoriteIds.filter((id) => String(id) !== String(idToRemove));

    writeArrayToStorage(STORAGE_KEYS.favoriteIds, next);
    setFavoriteIds(next);
  }

  function clearFavorites() {
    const confirmed = window.confirm("Clear all favorite property IDs?");

    if (!confirmed) return;

    writeArrayToStorage<string | number>(STORAGE_KEYS.favoriteIds, []);
    setFavoriteIds([]);
  }

  function sendGeneralMessage() {
    if (!generalMessage.recipientEmail && !generalMessage.recipientPhone) {
      alert("Add recipient email or phone.");
      return;
    }

    if (!generalMessage.subject || !generalMessage.message) {
      alert("Add subject and message.");
      return;
    }

    saveAdminMessage({
      targetType: "general_user",
      recipientName: generalMessage.recipientName,
      recipientEmail: generalMessage.recipientEmail,
      recipientPhone: generalMessage.recipientPhone,
      subject: generalMessage.subject,
      message: generalMessage.message,
    });

    setGeneralMessage(emptyGeneralMessage);
  }

  function createSampleEnquiry() {
    const firstProperty = allProperties[0];

    if (!firstProperty) return;

    const sample: Enquiry = {
      id: makeId("enquiry"),
      propertyId: firstProperty.id,
      propertyTitle: safeText(firstProperty.title),
      name: "Sample Enquiry User",
      phone: "+91 90000 00000",
      email: "sample-user@example.com",
      message: "This is a sample enquiry for admin testing.",
      createdAt: new Date().toISOString(),
    };

    const next = [sample, ...enquiries];

    writeArrayToStorage(STORAGE_KEYS.enquiries, next);
    setEnquiries(next);
  }

  function createSampleBlacklistRecord() {
    const firstProperty = allProperties[0];

    if (!firstProperty) return;

    const sample: BlacklistRecord = {
      id: makeId("blacklist"),
      propertyId: firstProperty.id,
      propertyTitle: safeText(firstProperty.title),
      reason: "Sample admin test flag",
      notes: "This is a sample blacklist record for testing the admin UI.",
      lat: safeText(firstProperty.lat),
      lng: safeText(firstProperty.lng),
      createdAt: new Date().toISOString(),
    };

    const next = [
      sample,
      ...blacklist.filter((item) => String(item.propertyId) !== String(firstProperty.id)),
    ];

    writeArrayToStorage(STORAGE_KEYS.blacklist, next);
    setBlacklist(next);
  }

  function exportAllPrototypeData() {
    downloadJson("stayfinder-admin-prototype-data.json", {
      savedProperties,
      stressProperties,
      enquiries,
      favoriteIds,
      fieldSettings,
      blacklist,
      adminMessages,
      hasStressBackup,
      exportedAt: new Date().toISOString(),
    });
  }

  if (!mounted) {
    return (
      <main className="min-h-screen bg-slate-50 px-6 pt-28">
        <div className="mx-auto max-w-7xl text-slate-600">
          Loading admin...
        </div>
      </main>
    );
  }

  return (
    <main className="min-h-screen bg-slate-50 px-4 pb-20 pt-24 md:px-6 md:pt-28">
      <div className="mx-auto max-w-7xl space-y-6">
        <section className="rounded-3xl bg-slate-950 p-6 text-white shadow-xl md:p-8">
          <div className="flex flex-col gap-5 lg:flex-row lg:items-end lg:justify-between">
            <div>
              <p className="text-xs font-semibold uppercase tracking-[0.25em] text-emerald-300">
                StayFinder Admin
              </p>

              <h1 className="mt-2 text-3xl font-black tracking-tight md:text-5xl">
                Admin control room
              </h1>

              <p className="mt-3 max-w-3xl text-sm text-slate-300 md:text-base">
                Search, filter, modify, blacklist, message, and manage property dimensions without opening the code.
              </p>
            </div>

            <div className="flex flex-wrap gap-2">
              <button
                type="button"
                onClick={loadAdminData}
                className="rounded-xl bg-white px-4 py-2 text-sm font-bold text-slate-950 hover:bg-slate-100"
              >
                Refresh
              </button>

              <button
                type="button"
                onClick={exportAllPrototypeData}
                className="rounded-xl bg-emerald-600 px-4 py-2 text-sm font-bold text-white hover:bg-emerald-700"
              >
                Export JSON
              </button>
            </div>
          </div>
        </section>
        <section className="mt-8 rounded-2xl border bg-white p-6 shadow-sm">
          <div className="mb-4">
            <p className="text-sm font-semibold text-blue-600">
              Advanced Admin
            </p>
            <h2 className="text-2xl font-bold text-gray-900">
              Expansion Controls
            </h2>
            <p className="mt-1 max-w-4xl text-sm leading-6 text-gray-600">
              Separate admin rooms for modules, services, homepage sections,
              HumanAgents, listing intelligence, lead routing, audit logs, and
              business operations. Core StayFinder branding stays protected.
            </p>
          </div>

          <div className="mb-5 rounded-xl border border-blue-100 bg-blue-50 p-4">
            <h3 className="font-semibold text-blue-900">
              Safe Admin Boundary
            </h3>
            <p className="mt-1 text-sm leading-6 text-blue-800">
              Business-owner controls can expand operations and service
              visibility. They cannot rebrand StayFinder, change the visual
              identity, change the color system, or transform the site into a
              different marketplace.
            </p>
          </div>

          <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
            <Link
              href="/admin/modules"
              className="rounded-xl border p-4 transition hover:border-blue-400 hover:bg-blue-50"
            >
              <h3 className="font-semibold text-gray-900">Admin Metro Station</h3>
              <p className="mt-1 text-sm text-gray-600">
                Safe routing hub for Master Control, modules, services, HumanAgents, homepage sections, lead tools, and audit rooms.
              </p>
            </Link>

            <Link
              href="/admin/master-control"
              className="rounded-xl border p-4 transition hover:border-blue-400 hover:bg-blue-50"
            >
              <h3 className="font-semibold text-gray-900">
                Master Control Room
              </h3>
              <p className="mt-1 text-sm text-gray-600">
                Analytics, audit logs, listing intelligence, and operations.
              </p>
            </Link>

            <Link
              href="/admin/master-control/listing-intelligence"
              className="rounded-xl border p-4 transition hover:border-blue-400 hover:bg-blue-50"
            >
              <h3 className="font-semibold text-gray-900">
                Listing Intelligence
              </h3>
              <p className="mt-1 text-sm text-gray-600">
                AI-ready listing quality, media standards, and search controls.
              </p>
            </Link>

            <Link
              href="/admin/master-control/lead-inbox"
              className="rounded-xl border p-4 transition hover:border-blue-400 hover:bg-blue-50"
            >
              <h3 className="font-semibold text-gray-900">Lead Inbox</h3>
              <p className="mt-1 text-sm text-gray-600">
                Review property inquiries, service leads, and assignments.
              </p>
            </Link>

            <Link
              href="/admin/master-control/lead-routing"
              className="rounded-xl border p-4 transition hover:border-blue-400 hover:bg-blue-50"
            >
              <h3 className="font-semibold text-gray-900">Lead Routing</h3>
              <p className="mt-1 text-sm text-gray-600">
                Control where leads route across owners, agents, and services.
              </p>
            </Link>

            <Link
              href="/admin/master-control/audit-log"
              className="rounded-xl border p-4 transition hover:border-blue-400 hover:bg-blue-50"
            >
              <h3 className="font-semibold text-gray-900">Audit Log</h3>
              <p className="mt-1 text-sm text-gray-600">
                Display immutable admin activity records.
              </p>
            </Link>

            <Link
              href="/admin/human-agents"
              className="rounded-xl border p-4 transition hover:border-blue-400 hover:bg-blue-50"
            >
              <h3 className="font-semibold text-gray-900">HumanAgents</h3>
              <p className="mt-1 text-sm text-gray-600">
                Manage affiliate, referral, and field agents.
              </p>
            </Link>

            <Link
              href="/admin/services"
              className="rounded-xl border p-4 transition hover:border-blue-400 hover:bg-blue-50"
            >
              <h3 className="font-semibold text-gray-900">Services</h3>
              <p className="mt-1 text-sm text-gray-600">
                Manage property-related business services.
              </p>
            </Link>

            <Link
              href="/admin/homepage-sections"
              className="rounded-xl border p-4 transition hover:border-blue-400 hover:bg-blue-50"
            >
              <h3 className="font-semibold text-gray-900">
                Homepage Sections
              </h3>
              <p className="mt-1 text-sm text-gray-600">
                Show, hide, and order safe homepage sections.
              </p>
            </Link>
          </div>
        </section>
<section className="grid gap-3 sm:grid-cols-2 lg:grid-cols-6">
          <StatCard title="All Listings" value={allProperties.length} note="Starter + user + stress" />
          <StatCard title="User Listings" value={savedProperties.length} note="Local listings" />
          <StatCard title="Enquiries" value={enquiries.length} note="Property enquiries" />
          <StatCard title="Favorites" value={favoriteIds.length} note="Saved IDs" />
          <StatCard title="Blacklist" value={blacklist.length} note="Problematic listings" />
          <StatCard title="Messages" value={adminMessages.length} note="Stored admin messages" />
        </section>

        <section className="rounded-2xl border border-emerald-200 bg-white p-4 shadow-sm md:p-5">
          <h2 className="text-xl font-black text-slate-900">
            Quick Add Property Dimension
          </h2>

          <p className="mt-1 text-sm text-slate-600">
            Add modular property dimensions. Switch them on/off without deleting them.
          </p>

          <div className="mt-4 grid gap-2 md:grid-cols-4">
            <input
              value={newDimensionLabel}
              onChange={(event) => setNewDimensionLabel(event.target.value)}
              placeholder="New dimension name"
              className={compactInputClass()}
            />

            <select
              value={newDimensionType}
              onChange={(event) =>
                setNewDimensionType(
                  event.target.value as "text" | "number" | "boolean" | "select"
                )
              }
              className={compactInputClass()}
            >
              <option value="text">Text</option>
              <option value="number">Number</option>
              <option value="boolean">Yes / No Switch</option>
              <option value="select">Dropdown</option>
            </select>

            <input
              value={newDimensionOptions}
              onChange={(event) => setNewDimensionOptions(event.target.value)}
              placeholder="Dropdown options"
              disabled={newDimensionType !== "select"}
              className={`${compactInputClass()} disabled:bg-slate-100`}
            />

            <button
              type="button"
              onClick={addDimension}
              className="h-10 rounded-lg bg-emerald-600 px-4 text-sm font-bold text-white hover:bg-emerald-700"
            >
              Add Dimension
            </button>
          </div>

          <div className="mt-5 rounded-xl border border-slate-200 bg-slate-50 p-3">
            <h3 className="mb-2 text-xs font-black uppercase tracking-wide text-slate-600">
              Custom Dimension Switchboard
            </h3>

            {fieldSettings.filter((field) => field && !field.isCore && getFieldKey(field)).length > 0 ? (
              <div className="grid grid-cols-2 gap-2 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5 xl:grid-cols-6">
                {fieldSettings
                  .filter((field) => field && !field.isCore && getFieldKey(field))
                  .map((field) => {
                    const fieldKey = getFieldKey(field);
                    const fieldLabel = getFieldLabel(field);
                    const active = field.visible !== false;

                    return (
                      <div
                        key={fieldKey}
                        className={`flex min-h-14 items-center gap-2 rounded-lg border px-2 py-2 transition ${
                          active
                            ? "border-emerald-300 bg-emerald-50"
                            : "border-slate-200 bg-white"
                        }`}
                      >
                        <button
                          type="button"
                          onClick={() => removeDimension(fieldKey)}
                          className="flex h-5 w-5 shrink-0 items-center justify-center rounded-full bg-red-600 text-[11px] font-black leading-none text-white hover:bg-red-700"
                          title="Delete dimension"
                        >
                          Ã—
                        </button>

                        <button
                          type="button"
                          onClick={() => toggleDimensionVisibility(fieldKey)}
                          className="min-w-0 flex-1 text-left"
                          title={active ? "Visible" : "Hidden"}
                        >
                          <span className="block truncate text-xs font-black text-slate-900">
                            {fieldLabel}
                          </span>

                          <span className="block truncate font-mono text-[10px] text-slate-500">
                            {fieldKey}
                          </span>

                          <span
                            className={`block text-[10px] font-bold ${
                              active ? "text-emerald-700" : "text-slate-500"
                            }`}
                          >
                            {field.type || "text"} Â· {active ? "Active" : "Hidden"}
                          </span>
                        </button>

                        <button
                          type="button"
                          onClick={() => toggleDimensionVisibility(fieldKey)}
                          className={`flex h-5 w-9 shrink-0 items-center rounded-full p-0.5 ${
                            active ? "bg-emerald-600" : "bg-slate-300"
                          }`}
                          title={active ? "Visible" : "Hidden"}
                        >
                          <span
                            className={`h-4 w-4 rounded-full bg-white transition ${
                              active ? "translate-x-4" : "translate-x-0"
                            }`}
                          />
                        </button>
                      </div>
                    );
                  })}
              </div>
            ) : (
              <p className="rounded-lg bg-white p-3 text-sm font-semibold text-slate-600">
                No custom dimensions added yet.
              </p>
            )}
          </div>
        </section>

        <section className="grid gap-3 md:grid-cols-3">
          <Link href="/admin/fields" className="rounded-2xl border bg-white p-5 shadow-sm hover:shadow-lg">
            <h2 className="text-lg font-black text-slate-900">Field Settings</h2>
            <p className="mt-1 text-sm text-slate-600">Advanced add, hide, show, and delete listing fields.</p>
            <p className="mt-3 text-sm font-bold text-emerald-700">Open fields â†’</p>
          </Link>

          <Link href="/admin/stress-test" className="rounded-2xl border bg-white p-5 shadow-sm hover:shadow-lg">
            <h2 className="text-lg font-black text-slate-900">Stress Test</h2>
            <p className="mt-1 text-sm text-slate-600">Add temporary listings and field stress data.</p>
            <p className="mt-3 text-sm font-bold text-emerald-700">Open stress test â†’</p>
          </Link>

          <Link href="/list-property" className="rounded-2xl border bg-white p-5 shadow-sm hover:shadow-lg">
            <h2 className="text-lg font-black text-slate-900">Create Listing</h2>
            <p className="mt-1 text-sm text-slate-600">Test public listing creation flow.</p>
            <p className="mt-3 text-sm font-bold text-emerald-700">List property â†’</p>
          </Link>
        </section>

        <section className="rounded-2xl border border-slate-200 bg-white p-4 shadow-sm md:p-5">
  <div className="flex flex-col gap-2 md:flex-row md:items-start md:justify-between">
    <div>
      <h2 className="text-xl font-black text-slate-900">
        Listings Search & Filters
      </h2>

      <p className="mt-1 text-sm text-slate-600">
        Meeting-ready lookup. Search live, filter fast, answer client questions immediately.
      </p>
    </div>

    <button
      type="button"
      onClick={resetListingFilters}
      className="h-9 w-fit rounded-lg border border-slate-200 px-3 text-sm font-bold text-slate-700 hover:bg-slate-50"
    >
      Reset
    </button>
  </div>

  <div className="mt-3 space-y-3">
    <input
      value={listingQuery}
      onChange={(event) => setListingQuery(event.target.value)}
      placeholder="PG with Wi-Fi in Panaji, solar powered house, co-working near landmark..."
      className="h-11 w-full rounded-xl border border-slate-200 px-4 text-sm outline-none focus:border-emerald-500"
    />

    <div className="rounded-xl border border-slate-200 bg-slate-50 p-3">
      <h3 className="mb-2 text-xs font-black uppercase tracking-wide text-slate-600">
        Price Range
      </h3>

      <div className="rounded-lg border bg-white p-3">
        <div className="mb-2 flex flex-wrap justify-between gap-2 text-xs font-bold text-slate-700">
          <span>Min {formatMoney(priceMin)}</span>
          <span>Max {formatMoney(priceMax)}</span>
        </div>

        <div className="grid gap-3 md:grid-cols-2">
          <input
            type="range"
            min={PRICE_MIN_LIMIT}
            max={PRICE_MAX_LIMIT}
            step={1000}
            value={priceMin}
            onChange={(event) =>
              setPriceMin(Math.min(Number(event.target.value), priceMax))
            }
          />

          <input
            type="range"
            min={PRICE_MIN_LIMIT}
            max={PRICE_MAX_LIMIT}
            step={1000}
            value={priceMax}
            onChange={(event) =>
              setPriceMax(Math.max(Number(event.target.value), priceMin))
            }
          />
        </div>
      </div>
    </div>

    <div className="rounded-xl border border-slate-200 bg-slate-50 p-3">
      <h3 className="mb-2 text-xs font-black uppercase tracking-wide text-slate-600">
        Core + Admin Filters
      </h3>

      <div className="grid gap-2 sm:grid-cols-2 lg:grid-cols-4">
        <select
          value={listingCity}
          onChange={(event) => setListingCity(event.target.value)}
          className={compactInputClass()}
        >
          <option value="all">All cities</option>
          {cityOptions.map((option) => (
            <option key={option.value} value={option.value}>
              {option.label}
            </option>
          ))}
        </select>

        <select
          value={listingType}
          onChange={(event) => setListingType(event.target.value)}
          className={compactInputClass()}
        >
          <option value="all">All property types</option>
          {typeOptions.map((option) => (
            <option key={option.value} value={option.value}>
              {option.label}
            </option>
          ))}
        </select>

        <select
          value={listingStatus}
          onChange={(event) => setListingStatus(event.target.value)}
          className={compactInputClass()}
        >
          <option value="all">All status</option>
          {statusOptions.map((option) => (
            <option key={option.value} value={option.value}>
              {option.label}
            </option>
          ))}
        </select>

        <select
          value={listingSource}
          onChange={(event) =>
            setListingSource(event.target.value as "all" | PropertySource)
          }
          className={compactInputClass()}
        >
          <option value="all">All sources</option>
          <option value="starter">Starter data</option>
          <option value="user">User-created</option>
          <option value="stress">Stress-test</option>
        </select>

        <select
          value={coordinateFilter}
          onChange={(event) =>
            setCoordinateFilter(event.target.value as "all" | "with" | "without")
          }
          className={compactInputClass()}
        >
          <option value="all">Coordinates: all</option>
          <option value="with">Has lat/lng</option>
          <option value="without">Missing lat/lng</option>
        </select>

        <select
          value={blacklistFilter}
          onChange={(event) =>
            setBlacklistFilter(event.target.value as "all" | "only" | "exclude")
          }
          className={compactInputClass()}
        >
          <option value="all">Blacklist: all</option>
          <option value="only">Blacklisted only</option>
          <option value="exclude">Exclude blacklist</option>
        </select>

        <select
          value={landmarkFilter}
          onChange={(event) => setLandmarkFilter(event.target.value)}
          className={compactInputClass()}
        >
          <option value="all">All landmarks</option>
          {landmarkOptions.map((option) => (
            <option key={option.value} value={option.value}>
              {option.label}
            </option>
          ))}
        </select>

        <select
          value={waterSupplyFilter}
          onChange={(event) => setWaterSupplyFilter(event.target.value)}
          className={compactInputClass()}
        >
          <option value="all">All water supply</option>
          {waterSupplyOptions.map((option) => (
            <option key={option.value} value={option.value}>
              {option.label}
            </option>
          ))}
        </select>

        <button
          type="button"
          onClick={() => setFavoriteFilter(!favoriteFilter)}
          className={`h-10 rounded-lg border px-3 text-sm font-bold ${
            favoriteFilter
              ? "border-emerald-400 bg-emerald-100 text-emerald-900"
              : "border-slate-200 bg-white text-slate-700"
          }`}
        >
          Favorites only
        </button>
      </div>
    </div>

    <div className="rounded-xl border border-slate-200 bg-slate-50 p-3">
      <h3 className="mb-2 text-xs font-black uppercase tracking-wide text-slate-600">
        Size + Unit Sliders
      </h3>

      <div className="grid gap-2 sm:grid-cols-2 lg:grid-cols-4">
        <div className="rounded-lg border bg-white p-3">
          <div className="mb-1 text-xs font-bold text-slate-700">
            Area {areaMin.toLocaleString("en-IN")} - {areaMax.toLocaleString("en-IN")} sq.ft
          </div>

          <input
            type="range"
            min={areaBounds.min}
            max={areaBounds.max}
            step={50}
            value={areaMin}
            onChange={(event) =>
              setAreaMin(Math.min(Number(event.target.value), areaMax))
            }
            className="w-full"
          />

          <input
            type="range"
            min={areaBounds.min}
            max={areaBounds.max}
            step={50}
            value={areaMax}
            onChange={(event) =>
              setAreaMax(Math.max(Number(event.target.value), areaMin))
            }
            className="w-full"
          />
        </div>

        <div className="rounded-lg border bg-white p-3">
          <div className="mb-1 text-xs font-bold text-slate-700">
            Bedrooms: {bedroomMin}+ / {ROOM_MAX_LIMIT}
          </div>

          <input
            type="range"
            min={0}
            max={ROOM_MAX_LIMIT}
            value={bedroomMin}
            onChange={(event) => setBedroomMin(Number(event.target.value))}
            className="w-full"
          />
        </div>

        <div className="rounded-lg border bg-white p-3">
          <div className="mb-1 text-xs font-bold text-slate-700">
            Bathrooms: {bathroomMin}+ / {ROOM_MAX_LIMIT}
          </div>

          <input
            type="range"
            min={0}
            max={ROOM_MAX_LIMIT}
            value={bathroomMin}
            onChange={(event) => setBathroomMin(Number(event.target.value))}
            className="w-full"
          />
        </div>

        <div className="rounded-lg border bg-white p-3">
          <div className="mb-1 text-xs font-bold text-slate-700">
            Property age: up to {propertyAgeMax} years
          </div>

          <input
            type="range"
            min={0}
            max={PROPERTY_AGE_MAX_LIMIT}
            value={propertyAgeMax}
            onChange={(event) => setPropertyAgeMax(Number(event.target.value))}
            className="w-full"
          />
        </div>
      </div>
    </div>

    {selectFields.length > 0 && (
      <div className="rounded-xl border border-slate-200 bg-slate-50 p-3">
        <h3 className="mb-2 text-xs font-black uppercase tracking-wide text-slate-600">
          Extra Detail Filters
        </h3>

        <div className="grid gap-2 sm:grid-cols-2 lg:grid-cols-4">
          {selectFields.map((field) => {
            const dataOptions = buildCleanOptions(
              allProperties.map((property) => property[field.key])
            );

            const fieldOptions =
              Array.isArray(field.options) && field.options.length > 0
                ? buildCleanOptions(field.options)
                : dataOptions;

            return (
              <select
                key={field.key}
                value={fieldSelectFilters[field.key] || "all"}
                onChange={(event) =>
                  setFieldSelectFilters({
                    ...fieldSelectFilters,
                    [field.key]: event.target.value,
                  })
                }
                className={compactInputClass()}
              >
                <option value="all">All {field.label}</option>
                {fieldOptions.map((option) => (
                  <option key={option.value} value={option.value}>
                    {option.label}
                  </option>
                ))}
              </select>
            );
          })}
        </div>
      </div>
    )}

    <div className="rounded-xl border border-slate-200 bg-slate-50 p-3">
      <h3 className="mb-2 text-xs font-black uppercase tracking-wide text-slate-600">
        Feature Switchboard
      </h3>

      <div className="grid grid-cols-2 gap-2 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-6">
        {switchFields.map((field) => {
          const active = Boolean(activeSwitchFilters[field.key]);

          return (
            <button
              key={field.key}
              type="button"
              onClick={() =>
                setActiveSwitchFilters({
                  ...activeSwitchFilters,
                  [field.key]: !active,
                })
              }
              className={`flex h-10 items-center justify-between rounded-lg border px-2 text-xs font-bold transition ${
                active
                  ? "border-emerald-400 bg-emerald-100 text-emerald-900"
                  : "border-slate-200 bg-white text-slate-700"
              }`}
            >
              <span className="truncate">{field.label}</span>

              <span
                className={`ml-2 h-4 w-7 rounded-full p-0.5 ${
                  active ? "bg-emerald-600" : "bg-slate-300"
                }`}
              >
                <span
                  className={`block h-3 w-3 rounded-full bg-white transition ${
                    active ? "translate-x-3" : "translate-x-0"
                  }`}
                />
              </span>
            </button>
          );
        })}
      </div>
    </div>
  </div>

  <div className="mt-4 rounded-xl bg-emerald-50 p-3 text-sm font-bold text-emerald-800">
    Admin answer: {filteredProperties.length} matching listing(s) found.
  </div>

  <div className="mt-4 overflow-x-auto">
    <table className="w-full min-w-[1100px] text-left text-sm">
      <thead>
        <tr className="border-b text-slate-500">
          <th className="py-3 pr-4">Listing</th>
          <th className="py-3 pr-4">Source</th>
          <th className="py-3 pr-4">Location</th>
          <th className="py-3 pr-4">Type</th>
          <th className="py-3 pr-4">Price</th>
          <th className="py-3 pr-4">Lat/Lng</th>
          <th className="py-3 pr-4">Owner</th>
          <th className="py-3 pr-4">Actions</th>
        </tr>
      </thead>

      <tbody>
        {filteredProperties.map((property) => (
          <tr key={`${property.__source}-${property.id}`} className="border-b">
            <td className="py-4 pr-4">
              <p className="font-black text-slate-900">
                {safeText(property.title) || "Untitled"}
              </p>

              <p className="text-xs text-slate-500">
                ID: {safeText(property.id)}
              </p>

              {blacklistedIds.has(String(property.id)) && (
                <p className="mt-1 text-xs font-bold text-red-600">
                  BLACKLISTED
                </p>
              )}
            </td>

            <td className="py-4 pr-4 capitalize text-slate-700">
              {property.__source}
            </td>

            <td className="py-4 pr-4 text-slate-700">
              {[property.location, property.city].map(safeText).filter(Boolean).join(", ") ||
                "Missing"}
            </td>

            <td className="py-4 pr-4 text-slate-700">
              {safeText(property.type) || "Missing"}
            </td>

            <td className="py-4 pr-4 font-bold text-emerald-700">
              {safeText(property.price) || "Missing"}
            </td>

            <td className="py-4 pr-4 text-slate-700">
              {hasCoordinates(property)
                ? `${safeText(property.lat)}, ${safeText(property.lng)}`
                : "Missing"}
            </td>

            <td className="py-4 pr-4 text-slate-700">
              <p>{getOwnerName(property)}</p>
              <p className="text-xs">
                {getOwnerEmail(property) || getOwnerPhone(property) || "No contact"}
              </p>
            </td>

            <td className="py-4 pr-4">
              <div className="flex flex-wrap gap-2">
                <Link
                  href={`/property/${property.id}`}
                  className="rounded-lg bg-slate-900 px-3 py-2 text-xs font-bold text-white"
                >
                  View
                </Link>

                <button
                  type="button"
                  onClick={() => openEdit(property)}
                  className="rounded-lg bg-blue-600 px-3 py-2 text-xs font-bold text-white"
                >
                  Modify
                </button>

                <button
                  type="button"
                  onClick={() => openOwnerMessage(property)}
                  className="rounded-lg bg-emerald-600 px-3 py-2 text-xs font-bold text-white"
                >
                  Message
                </button>

                <button
                  type="button"
                  onClick={() => openBlacklist(property)}
                  className="rounded-lg bg-amber-600 px-3 py-2 text-xs font-bold text-white"
                >
                  Blacklist
                </button>

                <button
                  type="button"
                  onClick={() => deleteProperty(property)}
                  className="rounded-lg bg-red-600 px-3 py-2 text-xs font-bold text-white"
                >
                  Delete
                </button>
              </div>
            </td>
          </tr>
        ))}
      </tbody>
    </table>

    {filteredProperties.length === 0 && (
      <p className="mt-4 rounded-xl bg-slate-50 p-5 text-center font-semibold text-slate-600">
        No listings match these filters.
      </p>
    )}
  </div>
</section>

        {editingProperty && (
          <section className="rounded-2xl border border-blue-200 bg-white p-5 shadow-sm">
            <h2 className="text-xl font-black text-slate-900">
              Modify Listing: {safeText(editingProperty.title)}
            </h2>

            <div className="mt-4 grid gap-2 md:grid-cols-3">
              {Object.keys(emptyEditForm).map((key) => (
                <input
                  key={key}
                  value={safeText(editForm[key])}
                  onChange={(event) =>
                    setEditForm({ ...editForm, [key]: event.target.value })
                  }
                  placeholder={key}
                  className={compactInputClass()}
                />
              ))}
            </div>

            <div className="mt-4 flex flex-wrap gap-2">
              <button
                type="button"
                onClick={saveEditedProperty}
                className="rounded-xl bg-blue-600 px-4 py-2 text-sm font-bold text-white"
              >
                Save Modification
              </button>

              <button
                type="button"
                onClick={() => setEditingProperty(null)}
                className="rounded-xl border px-4 py-2 text-sm font-bold"
              >
                Cancel
              </button>
            </div>
          </section>
        )}

        {messageDraft.targetType && (
          <section className="rounded-2xl border border-emerald-200 bg-white p-5 shadow-sm">
            <h2 className="text-xl font-black text-slate-900">
              Send / Store Admin Message
            </h2>

            <div className="mt-4 grid gap-2 md:grid-cols-2">
              <input
                value={safeText(messageDraft.recipientName)}
                onChange={(event) =>
                  setMessageDraft({
                    ...messageDraft,
                    recipientName: event.target.value,
                  })
                }
                placeholder="Recipient name"
                className={compactInputClass()}
              />

              <input
                value={safeText(messageDraft.recipientEmail)}
                onChange={(event) =>
                  setMessageDraft({
                    ...messageDraft,
                    recipientEmail: event.target.value,
                  })
                }
                placeholder="Recipient email"
                className={compactInputClass()}
              />

              <input
                value={safeText(messageDraft.recipientPhone)}
                onChange={(event) =>
                  setMessageDraft({
                    ...messageDraft,
                    recipientPhone: event.target.value,
                  })
                }
                placeholder="Recipient phone"
                className={compactInputClass()}
              />

              <input
                value={safeText(messageDraft.subject)}
                onChange={(event) =>
                  setMessageDraft({
                    ...messageDraft,
                    subject: event.target.value,
                  })
                }
                placeholder="Subject"
                className={compactInputClass()}
              />

              <textarea
                value={safeText(messageDraft.message)}
                onChange={(event) =>
                  setMessageDraft({
                    ...messageDraft,
                    message: event.target.value,
                  })
                }
                placeholder="Message"
                className="min-h-28 rounded-lg border px-3 py-2 text-sm md:col-span-2"
              />
            </div>

            <div className="mt-4 flex flex-wrap gap-2">
              <button
                type="button"
                onClick={sendDraftMessage}
                className="rounded-xl bg-emerald-600 px-4 py-2 text-sm font-bold text-white"
              >
                Save Message
              </button>

              <button
                type="button"
                onClick={() => setMessageDraft({})}
                className="rounded-xl border px-4 py-2 text-sm font-bold"
              >
                Cancel
              </button>
            </div>
          </section>
        )}

        {blacklistDraft.propertyId && (
          <section className="rounded-2xl border border-amber-200 bg-white p-5 shadow-sm">
            <h2 className="text-xl font-black text-slate-900">
              Blacklist Property: {safeText(blacklistDraft.propertyTitle)}
            </h2>

            <div className="mt-4 grid gap-2 md:grid-cols-2">
              <input
                value={safeText(blacklistDraft.reason)}
                onChange={(event) =>
                  setBlacklistDraft({
                    ...blacklistDraft,
                    reason: event.target.value,
                  })
                }
                placeholder="Reason / guideline issue"
                className={compactInputClass()}
              />

              <input
                value={safeText(blacklistDraft.lat)}
                onChange={(event) =>
                  setBlacklistDraft({
                    ...blacklistDraft,
                    lat: event.target.value,
                  })
                }
                placeholder="Latitude"
                className={compactInputClass()}
              />

              <input
                value={safeText(blacklistDraft.lng)}
                onChange={(event) =>
                  setBlacklistDraft({
                    ...blacklistDraft,
                    lng: event.target.value,
                  })
                }
                placeholder="Longitude"
                className={compactInputClass()}
              />

              <textarea
                value={safeText(blacklistDraft.notes)}
                onChange={(event) =>
                  setBlacklistDraft({
                    ...blacklistDraft,
                    notes: event.target.value,
                  })
                }
                placeholder="Admin notes"
                className="min-h-24 rounded-lg border px-3 py-2 text-sm"
              />
            </div>

            <div className="mt-4 flex flex-wrap gap-2">
              <button
                type="button"
                onClick={saveBlacklistRecord}
                className="rounded-xl bg-amber-600 px-4 py-2 text-sm font-bold text-white"
              >
                Save Blacklist Record
              </button>

              <button
                type="button"
                onClick={() => setBlacklistDraft({})}
                className="rounded-xl border px-4 py-2 text-sm font-bold"
              >
                Cancel
              </button>
            </div>
          </section>
        )}

        <section className="rounded-2xl border bg-white p-5 shadow-sm">
          <div className="flex flex-col gap-3 md:flex-row md:items-center md:justify-between">
            <div>
              <h2 className="text-xl font-black text-slate-900">
                Property Enquiries
              </h2>
              <p className="text-sm text-slate-600">
                Search, message, and delete enquiries.
              </p>
            </div>

            <button
              type="button"
              onClick={createSampleEnquiry}
              className="rounded-xl border border-slate-200 px-4 py-2 text-sm font-bold text-slate-700 hover:bg-slate-50"
            >
              Add Sample Enquiry
            </button>
          </div>

          <input
            value={enquiryQuery}
            onChange={(event) => setEnquiryQuery(event.target.value)}
            placeholder="Search enquiries by name, phone, email, property, message..."
            className="mt-4 h-10 w-full rounded-lg border px-3 text-sm"
          />

          <div className="mt-4 grid gap-3">
            {filteredEnquiries.map((enquiry) => (
              <article
                key={
                  enquiry.id ||
                  `${safeText(enquiry.propertyId)}-${safeText(enquiry.email)}`
                }
                className="rounded-xl border p-4"
              >
                <div className="flex flex-col gap-3 md:flex-row md:justify-between">
                  <div>
                    <h3 className="font-black text-slate-900">
                      {safeText(enquiry.name) || "Unnamed"}
                    </h3>

                    <p className="text-sm text-slate-600">
                      Property:{" "}
                      {safeText(enquiry.propertyTitle) ||
                        safeText(enquiry.propertyId) ||
                        "Unknown"}
                    </p>

                    <p className="text-sm text-slate-500">
                      {formatDate(enquiry.createdAt)}
                    </p>

                    <p className="mt-2 text-sm text-slate-700">
                      {safeText(enquiry.phone) || "No phone"} |{" "}
                      {safeText(enquiry.email) || "No email"}
                    </p>

                    {enquiry.message && (
                      <p className="mt-3 rounded-xl bg-slate-50 p-3 text-sm">
                        {safeText(enquiry.message)}
                      </p>
                    )}
                  </div>

                  <div className="flex flex-wrap gap-2">
                    <button
                      type="button"
                      onClick={() => openEnquiryMessage(enquiry)}
                      className="h-fit rounded-lg bg-emerald-600 px-3 py-2 text-xs font-bold text-white"
                    >
                      Message
                    </button>

                    <button
                      type="button"
                      onClick={() => deleteEnquiry(enquiry)}
                      className="h-fit rounded-lg bg-red-600 px-3 py-2 text-xs font-bold text-white"
                    >
                      Delete
                    </button>
                  </div>
                </div>
              </article>
            ))}

            {filteredEnquiries.length === 0 && (
              <p className="rounded-xl bg-slate-50 p-5 text-center font-semibold text-slate-600">
                No enquiries found.
              </p>
            )}
          </div>
        </section>

        <section className="rounded-2xl border bg-white p-5 shadow-sm">
          <div className="flex flex-col gap-3 md:flex-row md:items-center md:justify-between">
            <div>
              <h2 className="text-xl font-black text-slate-900">
                Favorite Properties
              </h2>
              <p className="text-sm text-slate-600">
                Search, open, or remove favorite property IDs.
              </p>
            </div>

            <button
              type="button"
              onClick={clearFavorites}
              className="rounded-xl bg-red-600 px-4 py-2 text-sm font-bold text-white"
            >
              Clear Favorites
            </button>
          </div>

          <input
            value={favoriteQuery}
            onChange={(event) => setFavoriteQuery(event.target.value)}
            placeholder="Search favorite property by ID, city, title, type..."
            className="mt-4 h-10 w-full rounded-lg border px-3 text-sm"
          />

          <div className="mt-4 grid gap-3 md:grid-cols-2 lg:grid-cols-3">
            {filteredFavoriteIds.map((id) => {
              const property = allProperties.find(
                (item) => String(item.id) === String(id)
              );

              return (
                <div key={String(id)} className="rounded-xl border p-4">
                  <p className="font-black text-slate-900">
                    {property ? safeText(property.title) : "Unknown property"}
                  </p>

                  <p className="text-sm text-slate-500">
                    ID: {safeText(id)}
                  </p>

                  <div className="mt-3 flex flex-wrap gap-2">
                    <Link
                      href={`/property/${id}`}
                      className="rounded-lg bg-slate-900 px-3 py-2 text-xs font-bold text-white"
                    >
                      View
                    </Link>

                    <button
                      type="button"
                      onClick={() => removeFavorite(id)}
                      className="rounded-lg bg-red-600 px-3 py-2 text-xs font-bold text-white"
                    >
                      Remove
                    </button>
                  </div>
                </div>
              );
            })}

            {filteredFavoriteIds.length === 0 && (
              <p className="rounded-xl bg-slate-50 p-5 text-center font-semibold text-slate-600 md:col-span-2 lg:col-span-3">
                No favorites found.
              </p>
            )}
          </div>
        </section>

        <section className="rounded-2xl border bg-white p-5 shadow-sm">
          <div className="flex flex-col gap-3 md:flex-row md:items-center md:justify-between">
            <div>
              <h2 className="text-xl font-black text-slate-900">
                Blacklist
              </h2>
              <p className="text-sm text-slate-600">
                Problematic listings with latitude/longitude provision.
              </p>
            </div>

            <button
              type="button"
              onClick={createSampleBlacklistRecord}
              className="rounded-xl border border-slate-200 px-4 py-2 text-sm font-bold text-slate-700 hover:bg-slate-50"
            >
              Add Sample Blacklist
            </button>
          </div>

          <input
            value={blacklistQuery}
            onChange={(event) => setBlacklistQuery(event.target.value)}
            placeholder="Search blacklist by property, reason, notes, lat/lng..."
            className="mt-4 h-10 w-full rounded-lg border px-3 text-sm"
          />

          <div className="mt-4 grid gap-3">
            {filteredBlacklist.map((record) => (
              <article
                key={record.id}
                className="rounded-xl border border-red-200 bg-red-50 p-4"
              >
                <div className="flex flex-col gap-3 md:flex-row md:justify-between">
                  <div>
                    <h3 className="font-black text-slate-900">
                      {record.propertyTitle}
                    </h3>

                    <p className="text-sm text-slate-600">
                      ID: {safeText(record.propertyId)}
                    </p>

                    <p className="mt-2 text-sm font-bold text-red-700">
                      Reason: {record.reason}
                    </p>

                    <p className="text-sm text-slate-700">
                      Lat/Lng: {record.lat || "Missing"},{" "}
                      {record.lng || "Missing"}
                    </p>

                    <p className="text-sm text-slate-500">
                      Created: {formatDate(record.createdAt)}
                    </p>

                    {record.notes && (
                      <p className="mt-3 rounded-xl bg-white p-3 text-sm">
                        {record.notes}
                      </p>
                    )}
                  </div>

                  <div className="flex flex-wrap gap-2">
                    <Link
                      href={`/property/${record.propertyId}`}
                      className="h-fit rounded-lg bg-slate-900 px-3 py-2 text-xs font-bold text-white"
                    >
                      View
                    </Link>

                    <button
                      type="button"
                      onClick={() => removeBlacklistRecord(record.id)}
                      className="h-fit rounded-lg bg-red-600 px-3 py-2 text-xs font-bold text-white"
                    >
                      Remove
                    </button>
                  </div>
                </div>
              </article>
            ))}

            {filteredBlacklist.length === 0 && (
              <p className="rounded-xl bg-slate-50 p-5 text-center font-semibold text-slate-600">
                No blacklist records found.
              </p>
            )}
          </div>
        </section>

        <section className="rounded-2xl border bg-white p-5 shadow-sm">
          <h2 className="text-xl font-black text-slate-900">
            Message Any User
          </h2>

          <div className="mt-4 grid gap-2 md:grid-cols-2">
            <input
              value={generalMessage.recipientName}
              onChange={(event) =>
                setGeneralMessage({
                  ...generalMessage,
                  recipientName: event.target.value,
                })
              }
              placeholder="Recipient name"
              className={compactInputClass()}
            />

            <input
              value={generalMessage.recipientEmail}
              onChange={(event) =>
                setGeneralMessage({
                  ...generalMessage,
                  recipientEmail: event.target.value,
                })
              }
              placeholder="Recipient email"
              className={compactInputClass()}
            />

            <input
              value={generalMessage.recipientPhone}
              onChange={(event) =>
                setGeneralMessage({
                  ...generalMessage,
                  recipientPhone: event.target.value,
                })
              }
              placeholder="Recipient phone"
              className={compactInputClass()}
            />

            <input
              value={generalMessage.subject}
              onChange={(event) =>
                setGeneralMessage({
                  ...generalMessage,
                  subject: event.target.value,
                })
              }
              placeholder="Subject"
              className={compactInputClass()}
            />

            <textarea
              value={generalMessage.message}
              onChange={(event) =>
                setGeneralMessage({
                  ...generalMessage,
                  message: event.target.value,
                })
              }
              placeholder="Message"
              className="min-h-28 rounded-lg border px-3 py-2 text-sm md:col-span-2"
            />
          </div>

          <button
            type="button"
            onClick={sendGeneralMessage}
            className="mt-4 rounded-xl bg-emerald-600 px-4 py-2 text-sm font-bold text-white"
          >
            Save Message
          </button>
        </section>

        <section className="rounded-2xl border bg-white p-5 shadow-sm">
          <h2 className="text-xl font-black text-slate-900">
            Stored Admin Messages
          </h2>

          <div className="mt-4 grid gap-3">
            {adminMessages.map((message) => (
              <article key={message.id} className="rounded-xl border p-4">
                <h3 className="font-black text-slate-900">
                  {message.subject}
                </h3>

                <p className="mt-1 text-sm text-slate-600">
                  To: {message.recipientName || "Unnamed"} |{" "}
                  {message.recipientEmail ||
                    message.recipientPhone ||
                    "No contact"}
                </p>

                <p className="text-sm text-slate-500">
                  {formatDate(message.createdAt)} | local prototype only
                </p>

                <p className="mt-3 rounded-xl bg-slate-50 p-3 text-sm">
                  {message.message}
                </p>
              </article>
            ))}

            {adminMessages.length === 0 && (
              <p className="rounded-xl bg-slate-50 p-5 text-center font-semibold text-slate-600">
                No admin messages stored.
              </p>
            )}
          </div>
        </section>

      </div>
    </main>
  );
}


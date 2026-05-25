"use client";

import { useEffect, useMemo, useRef, useState, Suspense } from "react";
import { createPortal } from "react-dom";
import { useSearchParams } from "next/navigation";
import Link from "next/link";
import Navbar from "@/components/Navbar";
import {
  type CentralDemoListing,
} from "@/lib/demoCentralStore";

type ViewMode = "grid" | "basic";
type PageMode = "browse" | "detail";

type DemoProperty = {
  id: string;
  title: string;
  location: string;
  locality: string;
  city: string;
  price: string;
  priceContext: string;
  isNegotiable: boolean;
  type: string;
  subcategory: string;
  purpose: string;
  image: string;
  images: string[];
  description: string;
  bedrooms: string;
  bathrooms: string;
  area: string;
  areaUnit: string;
  areaAccuracy: string;
  status: string;
  source: "database";
  counts: Record<string, number>;
  features: Record<string, boolean>;
  raw: unknown;
};

type ReturnState = {
  viewMode: ViewMode;
  scrollY: number;
  propertyId: string;
};

const RETURN_KEY = "navaxi.demoView.cleanReturn.v2";
const LOCAL_SAVED_KEY_V1 = "navaxi.savedProperties.v1";
const LOCAL_LIKED_KEY_V1 = "navaxi.likedProperties.v1";

const LOCAL_SAVED_KEY_LEGACY = "navaxi-demo-saved-listings";

const SELECTED_CITY_KEY = "navaxi.selectedCity.v1";

function normalizeCityValue(value: string): string {
  return value.trim().toLowerCase().replace(/\s+/g, " ");
}

function isAllCitiesSelection(value: string): boolean {
  const normalized = normalizeCityValue(value);
  return normalized === "" || normalized === "all" || normalized === "all cities";
}

function safeText(value: unknown): string {
  if (value === null || value === undefined) return "";
  if (typeof value === "string") return value.trim();
  if (typeof value === "number" || typeof value === "boolean") return String(value);
  return "";
}

function asRecord(value: unknown): Record<string, unknown> {
  if (value && typeof value === "object") {
    return value as Record<string, unknown>;
  }

  return {};
}

function isUsableImageSrc(src: unknown): src is string {
  if (!src || typeof src !== "string") return false;
  const clean = src.trim();
  if (!clean || clean.startsWith("blob:")) return false;
  // Allow data URLs, http/https, and relative/absolute paths
  return clean.startsWith("data:") || clean.startsWith("http") || clean.startsWith("/") || clean.includes(".");
}

function isVideoSrc(src: unknown): boolean {
  if (!src || typeof src !== "string") return false;
  const clean = src.trim().toLowerCase();
  if (clean.startsWith("data:video/")) return true;
  if (clean.startsWith("video/")) return true;
  const videoExtensions = [".mp4", ".webm", ".mov", ".m4v"];
  if (videoExtensions.some((ext) => clean.endsWith(ext))) return true;
  return false;
}

function firstValue(record: Record<string, unknown>, keys: string[]): string {
  for (const key of keys) {
    const value = safeText(record[key]);
    if (value) return value;
  }

  return "";
}

function firstImage(record: Record<string, unknown>): string {
  const images = allMedia(record, "");
  if (images.length > 0) return images[0];

  // Direct keys check (legacy or other sources)
  const direct = firstValue(record, [
    "image",
    "image_url",
    "photo",
    "photo_url",
    "cover",
    "cover_image",
    "media_url",
    "thumbnail",
  ]);

  if (isUsableImageSrc(direct) || isVideoSrc(direct)) return direct;

  return ""; // No image found
}

function allMedia(record: Record<string, unknown>, fallback: string): string[] {
  const snapshot = asRecord(record.listing_snapshot || record);
  const media = asRecord(snapshot.media);
  
  // Extract metadata items if they exist
  const storageItems = Array.isArray(media.items) ? media.items : [];
  const storageUrls = storageItems.map((item: any) => item?.publicUrl).filter(Boolean);

  const rawPreviews = (Array.isArray(media.imagePreviews) && media.imagePreviews.length > 0)
    ? media.imagePreviews
    : (Array.isArray(snapshot.imagePreviews) ? snapshot.imagePreviews : []);
  
  const rawImages = Array.isArray(snapshot.images) ? snapshot.images : [];
  
  const legacyImages = (rawPreviews.length > 0 ? rawPreviews : rawImages)
    .filter((src: any) => typeof src === "string" && src && !src.startsWith("blob:"));

  const legacyVideo = safeText(media.video || snapshot.video);
  const allLegacy = [...legacyImages];
  if (legacyVideo && !allLegacy.includes(legacyVideo)) {
    allLegacy.push(legacyVideo);
  }
  
  const rawItems = Array.from(new Set([...storageUrls, ...allLegacy]));
  
  const collected = rawItems.filter((src) => typeof src === "string" && (isUsableImageSrc(src) || isVideoSrc(src))) as string[];

  if (fallback && (isUsableImageSrc(fallback) || isVideoSrc(fallback)) && !collected.includes(fallback)) {
    collected.unshift(fallback);
  }

  return collected;
}

function getListingMedia(property: DemoProperty): string[] {
  return property.images.filter((src) => isUsableImageSrc(src) || isVideoSrc(src));
}

function VideoPlayer({ src, className }: { src: string; className?: string }) {
  const videoRef = useRef<HTMLVideoElement>(null);
  const [isPlaying, setIsPlaying] = useState(false);

  const togglePlay = (e: React.MouseEvent) => {
    e.preventDefault();
    e.stopPropagation();
    if (!videoRef.current) return;
    if (isPlaying) {
      videoRef.current.pause();
    } else {
      videoRef.current.play();
    }
  };

  return (
    <div className={`relative h-full w-full ${className}`}>
      <video
        ref={videoRef}
        src={src}
        className="h-full w-full object-cover"
        muted
        playsInline
        loop
        preload="metadata"
        onPlay={() => setIsPlaying(true)}
        onPause={() => setIsPlaying(false)}
      />
      <div className="pointer-events-none absolute inset-0 flex items-center justify-center">
        <button
          type="button"
          onClick={togglePlay}
          className="pointer-events-auto flex h-12 w-12 items-center justify-center rounded-full bg-slate-950/40 text-white shadow-xl ring-1 ring-white/20 backdrop-blur-sm transition hover:bg-slate-950/60 active:scale-95"
          aria-label={isPlaying ? "Pause video" : "Play video"}
        >
          {isPlaying ? (
            <svg viewBox="0 0 24 24" className="h-6 w-6" fill="currentColor">
              <path d="M6 4h4v16H6V4zm8 0h4v16h-4V4z" />
            </svg>
          ) : (
            <svg viewBox="0 0 24 24" className="h-6 w-6" fill="currentColor">
              <path d="M8 5v14l11-7L8 5z" />
            </svg>
          )}
        </button>
      </div>
    </div>
  );
}

function parseCityFromLocation(value: string): string {
  const clean = value.trim();
  if (!clean) return "";

  const parts = clean
    .split(",")
    .map((part) => part.trim())
    .filter(Boolean);

  if (parts.length < 2) return "";
  return parts[parts.length - 1] || "";
}

function resolveListingCity(record: Record<string, unknown>): string {
  const snapshot = asRecord(record.listing_snapshot || record);
  const directCity = firstValue(snapshot, ["city", "locationCity", "propertyCity"]) || firstValue(record, ["city"]);
  if (directCity) return directCity;

  const locationLike = firstValue(snapshot, ["location", "address", "preferred_location", "locality"]) || firstValue(record, ["location", "locality"]);
  const fallbackCity = parseCityFromLocation(locationLike);
  if (fallbackCity) return fallbackCity;

  return "";
}

function normalizeProperty(
  value: unknown,
  index: number,
  source: DemoProperty["source"]
): DemoProperty {
  const record = asRecord(value);
  // Ensure snapshot is scoped to the current listing
  const snapshot = asRecord(record.listing_snapshot || {});
  
  const fallbackId = `${source}-${index + 1}`;
  const id = firstValue(record, ["id", "property_id", "listing_id", "slug"]) || fallbackId;
  const image = firstImage(record);

  const title =
    firstValue(record, ["title", "name", "property_title", "headline"]) ||
    `Property ${index + 1}`;

  const city = resolveListingCity(record) || "City not provided";
  const locality = firstValue(snapshot, ["locality"]) || firstValue(record, ["locality"]) || "";

  const location =
    firstValue(snapshot, ["location", "address", "preferred_location"]) ||
    firstValue(record, ["address"]) ||
    (city !== "City not provided" ? city : "") ||
    "Location not provided";

  const price =
    firstValue(record, ["price", "rent", "budget", "amount", "display_price"]) ||
    "Price on request";

  const priceContext = firstValue(snapshot, ["priceUnit", "price_context", "priceContext"]) || "";
  const isNegotiable = Boolean(snapshot.isNegotiable || snapshot.negotiable);

  const type =
    firstValue(snapshot, ["type", "property_type", "category", "listing_type"]) ||
    firstValue(record, ["category"]) ||
    "Property";

  const subcategory =
    firstValue(snapshot, ["subcategory"]) ||
    firstValue(record, ["subcategory"]) ||
    type;

  const areaValue =
    firstValue(snapshot, ["area", "size", "sqft", "square_feet", "propertyArea"]) ||
    (snapshot.counts && (snapshot.counts as any)["Total area"]);
  
  const area = areaValue || "Area not provided";
  const areaUnit = firstValue(snapshot, ["areaUnit", "area_unit"]) || "sq ft";
  const areaAccuracy = firstValue(snapshot, ["areaAccuracy", "area_accuracy"]) || "exact";

  const bedrooms =
    firstValue(snapshot, ["bedrooms", "beds", "bhk"]) ||
    "Not specified";

  return {
    id: String(id),
    title,
    location,
    locality,
    city,
    price,
    priceContext,
    isNegotiable,
    type,
    subcategory,
    purpose: firstValue(snapshot, ["purpose"]) || firstValue(record, ["purpose"]) || "Not specified",
    image,
    images: allMedia(record, image),
    description:
      firstValue(snapshot, ["description", "details", "notes", "summary", "requirement"]) ||
      "This is a verified listing. Human verification, richer media standards, consultant routing, and AI assistance can be layered after the clean browsing journey is stable.",
    bedrooms,
    bathrooms: firstValue(snapshot, ["bathrooms", "baths"]) || "Not specified",
    area,
    areaUnit,
    areaAccuracy,
    status: firstValue(record, ["status", "availability"]) || "Pending",
    source,
    counts: asRecord(snapshot.counts) as Record<string, number>,
    features: asRecord(snapshot.features) as Record<string, boolean>,
    raw: value,
  };
}

function uniqueProperties(items: DemoProperty[]): DemoProperty[] {
  const seen = new Set<string>();
  const output: DemoProperty[] = [];

  for (const item of items) {
    const key = String(item.id);
    if (seen.has(key)) continue;
    seen.add(key);
    output.push(item);
  }

  return output;
}


function detailRows(property: DemoProperty): Array<[string, string]> {
  return [
    ["Price", property.price],
    ["Location", property.location],
    ["City", property.city],
    ["Type", property.type],
    ["Bedrooms", property.bedrooms],
    ["Bathrooms", property.bathrooms],
    ["Area", property.area],
    ["Status", property.status],
  ];
}

const FULL_EMOJI_MAP: Record<string, string> = {
  Bedrooms: "🛏️",
  Bathrooms: "🚿",
  Washrooms: "🚻",
  Kitchen: "🥣",
  Balcony: "🌇",
  Terrace: "🌆",
  Garden: "🌿",
  Parking: "🚗",
  "Living Room": "🛋️",
  Floor: "🏢",
  "Total floors": "🏬",
  "Work Zones": "💼",
  Cabins: "🚪",
  Reception: "🛎️",
  "Conference Rooms": "🧑‍💼",
  Storage: "📦",
  "Loading Bays": "🚚",
  "Road Width": "🛣️",
  "Plot Frontage": "↔️",
  "Outdoor Area": "🌳",
  Classrooms: "🎓",
  "Dining Capacity": "🍽️",
};

const FEATURE_EMOJI_MAP: Record<string, string> = {
  "Wi-Fi": "📶",
  CCTV: "📹",
  Lift: "🛗",
  "Power Backup": "🔋",
  Security: "🛡️",
  "Water Supply": "💧",
  AC: "❄️",
  "Fire Safety": "🔥",
  "Wheelchair Access": "♿",
  "Pet Friendly": "🐾",
  "Solar Ready": "☀️",
  "Rainwater Harvesting": "🌧️",
  "Smart Home": "🏠",
  Parking: "🚗",
  Gym: "💪",
  Pool: "🏊",
  "Club House": "🏘️",
  "Jogging Track": "🏃",
  "Children's Play Area": "🛝",
  "Gas Pipeline": "⛽",
  Intercom: "📞",
  "Maintenance Staff": "🧹",
};

function renderPriceBlock(property: DemoProperty, isSmall: boolean = false) {
  const isStartingFrom = property.priceContext === "Starting From";
  
  const residentialSubtypes = [
    "Apartment",
    "Penthouse",
    "Terrace Apartment",
    "Independent House",
    "Independent Building",
    "Villa",
    "Farmhouse",
    "Gated Society",
    "Service Apartment"
  ];

  let displaySubcategory = property.subcategory;
  if (property.subcategory !== "Studio Apartment" && residentialSubtypes.includes(property.subcategory)) {
    const bedrooms = parseInt(property.bedrooms);
    if (!isNaN(bedrooms) && bedrooms > 0) {
      displaySubcategory = `${bedrooms}BHK ${property.subcategory}`;
    }
  }

  return (
    <div className={`inline-grid justify-items-end ${isSmall ? "rounded-bl-xl bg-blue-700/50 px-1.5 py-1" : "rounded-bl-2xl bg-blue-700/50 px-3 py-2"} shadow-lg backdrop-blur-[1px]`}>
      <p className={`${isSmall ? "max-w-[5.75rem] text-[10px]" : "max-w-[8rem] text-sm"} truncate font-black leading-none text-yellow-300 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]`}>
        {isStartingFrom ? "Starting from " : ""}{property.price}
      </p>
      <p className={`${isSmall ? "mt-1 text-[10px]" : "mt-1 text-xs"} font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]`}>
        {displaySubcategory}
      </p>
      {!isStartingFrom && property.price !== "Price on request" && (
        <p className={`${isSmall ? "mt-1 text-[8px]" : "mt-1 text-[10px]"} font-black uppercase tracking-wider text-white/90 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]`}>
          {property.isNegotiable ? "Negotiable" : "Fixed"}
        </p>
      )}
    </div>
  );
}

function renderInfoBlock(property: DemoProperty, isSmall: boolean = false) {
  const spatialIcons = renderSpatialIcons(property, isSmall ? 3 : 5, isSmall);
  
  const areaText = property?.area === "Area not provided" || !property?.area
    ? "Area not provided" 
    : `${property.areaAccuracy === "approx" ? "Approx. " : ""}${property.area} ${property.areaUnit || ""}`;

  const locationParts = [property?.locality, property?.city].filter(Boolean);
  const locationText = locationParts.length > 0 ? locationParts.join(", ") : "Location not provided";

  if (isSmall) {
    const combinedText = [areaText !== "Area not provided" ? areaText : "", locationText].filter(Boolean).join(" • ");
    return (
      <div className="inline-flex flex-col gap-1 text-left items-start max-w-[90%]">
        {/* Line 1: Spatial */}
        {spatialIcons && <div className="mb-0.5">{spatialIcons}</div>}
        
        {/* Compact Combined Pill for Grid View */}
        <div className="inline-flex self-start rounded-r-full px-2.5 py-1.5 bg-blue-800/60 backdrop-blur-[1px] shadow-md border-r border-y border-blue-400/20 max-w-full">
          <p className="truncate text-[9px] font-black text-white leading-none drop-shadow-[0_1px_2px_rgba(0,0,0,0.9)]">
            {combinedText}
          </p>
        </div>
      </div>
    );
  }

  return (
    <div className={`inline-flex flex-col gap-1 text-left items-start`}>
      {/* Line 1: Spatial */}
      {spatialIcons && <div className="mb-0.5 px-3">{spatialIcons}</div>}
      
      {/* Line 2 & 3: Casing */}
      <div className="inline-flex flex-col rounded-tr-2xl bg-blue-950/65 px-4 py-2.5 shadow-md backdrop-blur-[2px]">
        <p className="text-[10px] font-black text-white/90 leading-none uppercase tracking-wider mb-1 drop-shadow-[0_1px_1px_rgba(0,0,0,0.8)]">
          {areaText}
        </p>
        <p className="text-sm font-black text-white leading-tight drop-shadow-[0_1px_2px_rgba(0,0,0,0.8)]">
          {locationText}
        </p>
      </div>
    </div>
  );
}

function renderSpatialIcons(property: DemoProperty, max: number = 4, isSmall: boolean = false) {
  const icons: Array<{ label: string, emoji: string, count?: number }> = [];

  const counts = property?.counts && typeof property.counts === "object" ? property.counts : {};
  
  const priorityOrder = [
    "Bedrooms", "Living Room", "Kitchen", "Bathrooms", "Washrooms", 
    "Balcony", "Parking", "Terrace", "Garden", "Floor", 
    "Work Zones", "Cabins", "Reception", "Conference Rooms", 
    "Storage", "Loading Bays", "Outdoor Area", "Road Width", 
    "Plot Frontage", "Classrooms", "Dining Capacity"
  ];

  priorityOrder.forEach(label => {
    const value = counts[label];
    if (typeof value === "number" && value > 0 && FULL_EMOJI_MAP[label]) {
      icons.push({ label, emoji: FULL_EMOJI_MAP[label], count: value });
    }
  });

  if (!icons.some(i => i.label === "Bedrooms") && property?.bedrooms) {
    const bedroomMatch = property.bedrooms.match(/\d+/);
    if (bedroomMatch) {
      icons.push({ label: "Bedrooms", emoji: "🛏️", count: parseInt(bedroomMatch[0]) });
    }
  }

  if (icons.length === 0) return null;

  return (
    <div className={`flex flex-wrap gap-1.5`}>
      {icons.slice(0, max).map((item) => (
        <div key={item.label} className="relative inline-flex items-center justify-center p-0.5" title={item.label}>
          <span className={`${isSmall ? "text-xl" : "text-3xl"} drop-shadow-[0_2px_4px_rgba(0,0,0,0.8)]`}>{item.emoji}</span>
          {item.count !== undefined && item.count > 0 && (
            <span className="absolute -right-1.5 -top-1.5 flex h-3.5 w-3.5 items-center justify-center rounded-full bg-white text-[8px] font-black text-slate-900 shadow-sm ring-1 ring-slate-200">
              {item.count}
            </span>
          )}
        </div>
      ))}
    </div>
  );
}

function renderFeatureIcons(property: DemoProperty, max: number = 8, isSmall: boolean = false) {
  const icons: Array<{ label: string, emoji: string }> = [];

  const features = property?.features && typeof property.features === "object" ? property.features : {};
  Object.entries(features).forEach(([label, value]) => {
    if (value === true && FEATURE_EMOJI_MAP[label]) {
      // Avoid duplication with spatial icons
      if (!FULL_EMOJI_MAP[label]) {
        icons.push({ label, emoji: FEATURE_EMOJI_MAP[label] });
      }
    }
  });

  if (icons.length === 0) return null;

  // Sort Water Supply to the top to create a droplet-flow effect
  icons.sort((a, b) => {
    if (a.label === "Water Supply") return -1;
    if (b.label === "Water Supply") return 1;
    return 0;
  });

  return (
    <div className="flex flex-col gap-1.5 justify-end">
      {icons.slice(0, max).map((item) => (
        <div key={item.label} className="flex items-center justify-center p-0.5" title={item.label}>
          <span className={`${isSmall ? "text-lg" : "text-2xl"} drop-shadow-[0_2px_4px_rgba(0,0,0,0.8)]`}>{item.emoji}</span>
        </div>
      ))}
    </div>
  );
}

function saveReturnState(state: ReturnState) {
  try {
    window.sessionStorage.setItem(RETURN_KEY, JSON.stringify(state));
  } catch {
    // Demo-only return memory.
  }
}

function readReturnState(fallback: ReturnState): ReturnState {
  try {
    const raw = window.sessionStorage.getItem(RETURN_KEY);
    if (!raw) return fallback;

    const parsed = JSON.parse(raw) as Partial<ReturnState>;

    return {
      viewMode: parsed.viewMode === "basic" ? "basic" : "grid",
      scrollY: typeof parsed.scrollY === "number" ? parsed.scrollY : fallback.scrollY,
      propertyId: safeText(parsed.propertyId) || fallback.propertyId,
    };
  } catch {
    return fallback;
  }
}

function unlockDemoCards() {
  const root = document.querySelector(".navaxi-demo-view-clean-root");
  if (!root) return;

  const targets = root.querySelectorAll<HTMLElement>(
    [
      "[data-demo-property-card]",
      "[data-demo-basic-card]",
      "[data-demo-detail-card]",
      "button[aria-label^='Open']",
      "article",
    ].join(",")
  );

  targets.forEach((element) => {
    element.style.removeProperty("opacity");
    element.style.removeProperty("filter");
    element.style.removeProperty("pointer-events");

    const currentStyle = element.getAttribute("style") || "";
    if (currentStyle.trim() === "") {
      element.removeAttribute("style");
    }
  });
}

function GridIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-4 w-4" aria-hidden="true">
      <path fill="currentColor" d="M4 4h7v7H4V4Zm9 0h7v7h-7V4ZM4 13h7v7H4v-7Zm9 0h7v7h-7v-7Z" />
    </svg>
  );
}

function ListIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-4 w-4" aria-hidden="true">
      <path fill="currentColor" d="M4 6.3C4 5.6 4.6 5 5.3 5h13.4a1.3 1.3 0 0 1 0 2.6H5.3C4.6 7.6 4 7 4 6.3Zm0 5.7c0-.7.6-1.3 1.3-1.3h13.4a1.3 1.3 0 0 1 0 2.6H5.3C4.6 13.3 4 12.7 4 12Zm0 5.7c0-.7.6-1.3 1.3-1.3h13.4a1.3 1.3 0 0 1 0 2.6H5.3C4.6 19 4 18.4 4 17.7Z" />
    </svg>
  );
}

function MenuIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-5 w-5" aria-hidden="true">
      <path fill="currentColor" d="M4 7h16v2.4H4V7Zm0 4h16v2.4H4V11Zm0 4h16v2.4H4V15Z" />
    </svg>
  );
}

function MessageSystemArchitectForm({ onClose }: { onClose: () => void }) {
  const [subject, setSubject] = useState("");
  const [message, setMessage] = useState("");
  const [status, setStatus] = useState("");
  const [isRecording, setIsRecording] = useState(false);
  const [mediaRecorder, setMediaRecorder] = useState<MediaRecorder | null>(null);
  const [audioBlob, setAudioBlob] = useState<Blob | null>(null);
  const [isBusy, setIsBusy] = useState(false);

  async function startRecording() {
    try {
      const stream = await navigator.mediaDevices.getUserMedia({ audio: true });
      const recorder = new MediaRecorder(stream);
      const chunks: Blob[] = [];
      recorder.ondataavailable = (e) => chunks.push(e.data);
      recorder.onstop = () => setAudioBlob(new Blob(chunks, { type: "audio/webm" }));
      recorder.start();
      setMediaRecorder(recorder);
      setIsRecording(true);
    } catch (e) {
      setStatus("Voice note not supported on this browser.");
    }
  }

  function stopRecording() {
    mediaRecorder?.stop();
    mediaRecorder?.stream.getTracks().forEach((t) => t.stop());
    setIsRecording(false);
  }

  async function send() {
    if (!message.trim()) {
      setStatus("Message required.");
      return;
    }
    setIsBusy(true);
    setStatus("Sending...");
    try {
      const supabase = (await import("@/lib/demoCentralStore")).getSupabaseBrowserClient();
      const { data: { user } } = await supabase.auth.getUser();
      if (!user) {
        setStatus("Please sign in to send a message.");
        setIsBusy(false);
        return;
      }
      
      let audioPath = null;
      if (audioBlob) {
        const timestamp = Date.now();
        const path = `support-messages/${user.id}/${timestamp}.webm`;
        const { error: uploadErr } = await supabase.storage.from("support-media").upload(path, audioBlob);
        if (uploadErr) {
            console.error(uploadErr);
            setStatus("Voice note upload failed. Please try again.");
            setIsBusy(false);
            return;
        }
        audioPath = path;
      }

      const { error } = await supabase.from("support_messages").insert({
        user_id: user.id,
        user_email: user.email,
        display_name: user.user_metadata?.display_name || user.user_metadata?.first_name || user.email?.split('@')[0] || "Navaxi user",
        phone: user.user_metadata?.phone,
        provider_type: user.user_metadata?.provider_type,
        subject,
        message,
        status: "new",
        audio_storage_path: audioPath,
        audio_mime_type: audioBlob ? "audio/webm" : null,
        audio_size_bytes: audioBlob?.size || 0,
        has_audio: !!audioPath
      });
      if (error) {
          console.error(error);
          setStatus("Message could not be sent. Please try again.");
          setIsBusy(false);
          return;
      }
      setStatus("Message sent.");
      window.setTimeout(onClose, 1500);
    } catch (e) {
      console.error(e);
      setStatus("Message could not be sent. Please try again.");
      setIsBusy(false);
    }
  }

  return (
    <div className="flex flex-col gap-4">
      <h3 className="text-lg font-black tracking-tight text-slate-950">Message System Architect</h3>
      <p className="text-sm font-semibold text-slate-500">Send a note, issue, request, or voice message.</p>
      <input type="text" value={subject} onChange={(e) => setSubject(e.target.value)} placeholder="Subject (optional)" className="w-full rounded-xl border border-slate-200 p-3 text-sm font-semibold outline-none" />
      <textarea value={message} onChange={(e) => setMessage(e.target.value)} placeholder="Message (required)" rows={3} className="w-full rounded-xl border border-slate-200 p-3 text-sm font-semibold outline-none" />
      <div className="flex gap-2">
        <button onClick={isRecording ? stopRecording : startRecording} className={`rounded-xl px-4 py-2 text-xs font-black transition ${isRecording ? "bg-red-500 text-white" : "bg-slate-100 text-slate-600"}`}>
          {isRecording ? "Stop recording" : "Record voice note"}
        </button>
        {audioBlob && <span className="text-xs text-emerald-600 font-bold self-center">Voice note attached</span>}
      </div>
      {status && <p className="text-xs font-bold text-slate-600">{status}</p>}
      <div className="flex gap-2 mt-2">
        <button onClick={onClose} className="flex-1 rounded-xl bg-slate-100 py-3 text-sm font-black text-slate-600">Cancel</button>
        <button onClick={send} disabled={isBusy} className="flex-1 rounded-xl bg-slate-950 py-3 text-sm font-black text-white">Send message</button>
      </div>
    </div>
  );
}

function DemoViewContent() {
  const [viewMode, setViewMode] = useState<ViewMode>("grid");
  const [pageMode, setPageMode] = useState<PageMode>("browse");
  const [selectedPropertyId, setSelectedPropertyId] = useState<string>("");
  const [dbProperties, setDbProperties] = useState<DemoProperty[]>([]);
  const [expandedBasicId, setExpandedBasicId] = useState<string | null>(null);
  const [likedIds, setLikedIds] = useState<Set<string>>(() => new Set());
  const [savedIds, setSavedIds] = useState<Set<string>>(() => new Set());
  const [basicMediaIndexById, setBasicMediaIndexById] = useState<Record<string, number>>({});
  const [detailMediaIndexById, setDetailMediaIndexById] = useState<Record<string, number>>({});
  const [selectedCity, setSelectedCity] = useState("All Cities");
  const [isCityOpen, setIsCityOpen] = useState(false);
  const [isMenuOpen, setIsMenuOpen] = useState(false);
  const [status, setStatus] = useState("");
  const [isLoading, setIsLoading] = useState(true);
  const [currentUser, setCurrentUser] = useState<any>(null);
  const [constructionPopup, setConstructionPopup] = useState<{
    show: boolean;
    type: "admin" | "account" | "message";
  }>({ show: false, type: "admin" });

  const [promptBarContainer, setPromptBarContainer] = useState<Element | null>(null);

  useEffect(() => {
    const findAndInject = () => {
      const mount = document.querySelector(".navaxi-existing-promptbar-demo-mount");
      if (!mount) return;

      const sendBtn = mount.querySelector("button[aria-label='Send']");
      if (!sendBtn) return;

      let portalDiv = document.getElementById("navaxi-search-clear-portal-target");
      if (!portalDiv) {
        portalDiv = document.createElement("div");
        portalDiv.id = "navaxi-search-clear-portal-target";
        portalDiv.className = "flex items-center px-1";
        sendBtn.insertAdjacentElement("beforebegin", portalDiv);
      }
      setPromptBarContainer(portalDiv);
    };

    findAndInject();
    const timer = setTimeout(findAndInject, 1000);
    const timer2 = setTimeout(findAndInject, 3000); // Robust retry
    return () => {
      clearTimeout(timer);
      clearTimeout(timer2);
    };
  }, []);

  useEffect(() => {
    const handleOpenMessage = () => {
      setConstructionPopup({ show: true, type: "message" });
    };

    window.addEventListener("navaxi-open-message-architect", handleOpenMessage);
    return () => window.removeEventListener("navaxi-open-message-architect", handleOpenMessage);
  }, []);

  const searchParams = useSearchParams();
  const queryListingId = searchParams.get("listingId");

  const [searchQuery, setSearchQuery] = useState(searchParams.get("q") || "");

  const returnStateRef = useRef<ReturnState>({
    viewMode: "grid",
    scrollY: 0,
    propertyId: "",
  });

  useEffect(() => {
    const handleSearchQuery = (event: Event) => {
      const customEvent = event as CustomEvent;
      if (customEvent.detail && typeof customEvent.detail.query === "string") {
        setSearchQuery(customEvent.detail.query);
      }
    };

    window.addEventListener("navaxi-search-query", handleSearchQuery);
    return () => window.removeEventListener("navaxi-search-query", handleSearchQuery);
  }, []);

  const listings = useMemo(
    () =>
      uniqueProperties([
        ...dbProperties,
      ]).slice(0, 100),
    [dbProperties]
  );

  const cityOptions = useMemo(() => {
    const stats: Record<string, number> = {};
    const publicListings = listings.filter(p => (p.raw as any)?.public_demo_visible === true);
    
    publicListings.forEach((p) => {
      const c = p.city?.trim();
      if (c && c.toLowerCase() !== "city not provided") {
        stats[c] = (stats[c] || 0) + 1;
      }
    });
    
    const entries = Object.entries(stats).sort((a, b) => b[1] - a[1]);
    return [["All Cities", publicListings.length], ...entries] as Array<[string, number]>;
  }, [listings]);

  const cityOptionsSignature = useMemo(() => JSON.stringify(cityOptions), [cityOptions]);

  // Navbar control bridge
  // (Window globals removed in favor of direct props)

  const visibleListings = useMemo(() => {
    let filtered = listings;
    
    if (!isAllCitiesSelection(selectedCity)) {
      const selectedCityKey = normalizeCityValue(selectedCity);
      filtered = filtered.filter((property) => normalizeCityValue(property.city) === selectedCityKey);
    }
    
    const query = searchQuery.trim().toLowerCase();
    if (!query) return filtered;

    // Parse BHK / Bedrooms
    // Patterns: 2BHK, 2 BHK, 2-bedroom, 2 bedroom, 2 bedrooms, 2 bed flat, etc.
    const bhkMatch = query.match(/(\d+)(?:\s*|-)(?:bhk|bed(?:room)?s?)/i);
    const targetBhk = bhkMatch ? parseInt(bhkMatch[1], 10) : null;

    // Parse Purpose
    const isRent = ["rent", "rental", "monthly"].some((w) => query.includes(w));
    const isSale = ["sale", "buy", "purchase", "sell"].some((w) => query.includes(w));
    const isLease = query.includes("lease");
    const isShortStay = ["short stay", "bnb", "airbnb", "homestay"].some((w) => query.includes(w));

    return filtered.filter((property) => {
      // 1. BHK Check
      if (targetBhk !== null) {
        // Robust BHK match: check extracted number from property.bedrooms as fallback
        const pBhkMatch = String(property.bedrooms || "").match(/\d+/);
        const pBhkNum = pBhkMatch ? parseInt(pBhkMatch[0], 10) : 0;
        
        // Support multiple labels in counts
        const bedsValue = property.counts?.Bedrooms ?? 
                          property.counts?.Bedroom ?? 
                          property.counts?.["Bed Rooms"] ?? 
                          property.counts?.["Bed Room"] ?? 
                          property.counts?.["Bedrooms / Setup"];
                          
        const beds = typeof bedsValue === "number" ? bedsValue : pBhkNum;
        
        if (beds !== targetBhk) {
          return false;
        }
      }

      // 2. Purpose Check
      const pPurpose = (property.purpose || "").toLowerCase();
      if (isRent && !pPurpose.includes("rent")) return false;
      if (isSale && !pPurpose.includes("sale")) return false;
      if (isLease && !pPurpose.includes("lease")) return false;
      if (isShortStay && !["short", "bnb", "homestay"].some((w) => pPurpose.includes(w))) return false;

      // 3. Text Check
      const searchableText = [
        property.title,
        property.city,
        property.locality,
        property.location,
        property.price,
        property.type,
        property.subcategory,
        property.area?.toString(),
        property.areaUnit,
        property.description,
        ...(Object.keys(property.features || {})),
        ...(Object.keys(property.counts || {})),
      ]
        .filter(Boolean)
        .join(" ")
        .toLowerCase();

      // Normalize query synonyms
      // Split by space and hyphen to handle "2-bedroom"
      const words = query.replace("-", " ").split(/\s+/).filter(w => !["in", "for", "with", "a", "an", "the"].includes(w));
      const nonIntentWords = words.filter(w => {
        // If BHK intent was found, exclude those specific number/tokens from general text match
        if (targetBhk !== null) {
          if (w === String(targetBhk)) return false;
          if (["bhk", "bed", "bedroom", "bedrooms"].includes(w)) return false;
        }
        return !w.match(/\dbhk/i) && !["rent", "sale", "buy", "lease", "bhk"].includes(w);
      });
      
      if (nonIntentWords.length > 0) {
        const hasTextMatch = nonIntentWords.every(w => {
            // Expand synonym matching for flat/flats
            const terms = (w === "flat" || w === "flats") ? ["apartment", "flat", "flats"] : [w];
            return terms.some(t => searchableText.includes(t));
        });
        if (!hasTextMatch) return false;
      }
      
      return true;
    });
  }, [listings, selectedCity, searchQuery]);

  useEffect(() => {
    document.body.classList.add("navaxi-demo-view-five-slot-active");
    return () => {
      document.body.classList.remove("navaxi-demo-view-five-slot-active");
    };
  }, []);

  function selectCity(city: string) {
    const next = city || "All Cities";
    setSelectedCity(next);
    window.localStorage.setItem(SELECTED_CITY_KEY, next);
    window.dispatchEvent(new CustomEvent("navaxi-selected-city-change", { detail: { city: next } }));
    setIsCityOpen(false);
  }

  function clearSearch() {
    setSearchQuery("");
    window.dispatchEvent(new CustomEvent("navaxi-search-query", { detail: { query: "" } }));
    
    // Attempt to clear the global prompt bar's text directly
    const textarea = document.querySelector(".navaxi-existing-promptbar-demo-mount textarea") as HTMLTextAreaElement;
    if (textarea) {
      textarea.value = "";
      textarea.dispatchEvent(new Event("input", { bubbles: true }));
    }
  }

  // Handle query param listingId
  useEffect(() => {
    if (queryListingId && listings.length > 0) {
      const found = listings.find((p) => p.id === queryListingId);
      if (found) {
        setSelectedPropertyId(found.id);
        setPageMode("detail");
        
        // Scroll to top
        window.setTimeout(() => {
          unlockDemoCards();
          window.scrollTo({ top: 0, behavior: "auto" });
        }, 0);
      }
    }
  }, [queryListingId, listings]);

  // Side effect to hide global construction notice when in detail mode
  useEffect(() => {
    if (pageMode === "detail") {
      const allP = document.querySelectorAll("p");
      const globalNotice = Array.from(allP).find(
        (p) =>
          p.textContent?.trim() === "This website is under construction." &&
          !p.closest("[data-demo-detail-card]")
      );
      if (globalNotice && globalNotice.parentElement) {
        const parent = globalNotice.parentElement;
        const prevDisplay = parent.style.display;
        parent.style.display = "none";
        return () => {
          parent.style.display = prevDisplay;
        };
      }
    }
  }, [pageMode]);

  const selectedProperty =
    visibleListings.find((property) => property.id === selectedPropertyId) ||
    listings.find((property) => property.id === selectedPropertyId) ||
    visibleListings[0] ||
    listings[0];

  useEffect(() => {
    const syncSelectedCity = () => {
      const saved = safeText(window.localStorage.getItem(SELECTED_CITY_KEY));
      const available = cityOptions.map(([c]) => normalizeCityValue(c));
      
      if (saved && !isAllCitiesSelection(saved) && !available.includes(normalizeCityValue(saved))) {
        setSelectedCity("All Cities");
      } else {
        setSelectedCity(saved || "All Cities");
      }
    };

    const syncSelectedCityFromEvent = (event: Event) => {
      const custom = event as CustomEvent<{ city?: string }>;
      const nextCity = safeText(custom.detail?.city);
      setSelectedCity(nextCity || "All Cities");
    };

    syncSelectedCity();
    window.addEventListener("storage", syncSelectedCity);
    window.addEventListener("focus", syncSelectedCity);
    window.addEventListener("navaxi-selected-city-change", syncSelectedCityFromEvent as EventListener);

    async function initUserAndSaves() {
      try {
        const supabase = (await import("@/lib/demoCentralStore")).getSupabaseBrowserClient();
        const { data: { user } } = await supabase.auth.getUser();
        setCurrentUser(user);

        const userKey = user?.id || user?.email || "guest";
        const raw = window.localStorage.getItem(LOCAL_SAVED_KEY_V1);
        const parsed = raw ? JSON.parse(raw) : {};
        const userSaves = parsed[userKey] || [];
        
        if (Array.isArray(userSaves)) {
          setSavedIds(new Set(userSaves.map(String)));
        } else {
          // Legacy check if the storage was a flat array
          const legacyRaw = window.localStorage.getItem(LOCAL_SAVED_KEY_LEGACY);
          const legacyParsed = legacyRaw ? JSON.parse(legacyRaw) : [];
          if (Array.isArray(legacyParsed)) {
            setSavedIds(new Set(legacyParsed.map(String)));
          }
        }

        const rawLikes = window.localStorage.getItem(LOCAL_LIKED_KEY_V1);
        const parsedLikes = rawLikes ? JSON.parse(rawLikes) : {};
        const userLikes = parsedLikes[userKey] || [];
        
        if (Array.isArray(userLikes)) {
          setLikedIds(new Set(userLikes.map(String)));
        }
      } catch (err) {
        console.warn("[demo-view] initUserAndSaves failed:", err);
      }
    }

    initUserAndSaves();

    return () => {
      window.removeEventListener("storage", syncSelectedCity);
      window.removeEventListener("focus", syncSelectedCity);
      window.removeEventListener(
        "navaxi-selected-city-change",
        syncSelectedCityFromEvent as EventListener
      );
    };
  }, []);

  // Fetch Database Listings
  useEffect(() => {
    let active = true;

    async function fetchPublicDbListings() {
      setIsLoading(true);
      try {
        const supabase = (await import("@/lib/demoCentralStore")).getSupabaseBrowserClient();
        const { data, error } = await supabase
          .from("listings")
          .select("*")
          .eq("public_demo_visible", true)
          .order("created_at", { ascending: false })
          .limit(50);

        if (error) throw error;
        if (!active) return;

        const statusMap: Record<string, string> = {
          pending: "Admin verification pending",
          in_review: "Admin review in progress",
          needs_update: "Needs update",
          approved: "Admin approved",
          rejected: "Not approved",
        };

        const normalized = (data || []).map((row: any, index: number) => {
          const snapshot = row.listing_snapshot || {};
          const status = statusMap[row.admin_verification_status] || "Admin verification pending";
          
          return normalizeProperty(
            {
              ...snapshot,
              ...row,
              id: row.id,
              status,
            },
            index,
            "database"
          );
        });

        setDbProperties(normalized);
      } catch (err) {
        console.warn("[demo-view] DB listings fetch failed:", err);
      } finally {
        if (active) setIsLoading(false);
      }
    }

    fetchPublicDbListings();

    return () => {
      active = false;
    };
  }, []);

  useEffect(() => {
    function handleModeChange(event: Event) {
      const custom = event as CustomEvent<{ mode?: ViewMode }>;
      const nextMode = custom.detail?.mode === "basic" ? "basic" : "grid";

      setViewMode(nextMode);
      setPageMode("browse");
      setExpandedBasicId(null);

      window.setTimeout(() => {
        unlockDemoCards();
        window.scrollTo({ top: 0, behavior: "auto" });
      }, 0);
    }

    window.addEventListener("navaxi-demo-view-mode-change", handleModeChange as EventListener);

    return () => {
      window.removeEventListener("navaxi-demo-view-mode-change", handleModeChange as EventListener);
    };
  }, []);

  useEffect(() => {
    unlockDemoCards();

    const timers = [
      window.setTimeout(unlockDemoCards, 80),
      window.setTimeout(unlockDemoCards, 250),
      window.setTimeout(unlockDemoCards, 700),
      window.setTimeout(unlockDemoCards, 1500),
    ];

    const observer = new MutationObserver(() => {
      unlockDemoCards();
    });

    observer.observe(document.body, {
      subtree: true,
      attributes: true,
      attributeFilter: ["style", "class"],
    });

    return () => {
      timers.forEach(window.clearTimeout);
      observer.disconnect();
    };
  }, [viewMode, pageMode, visibleListings.length]);

  function openProperty(property: DemoProperty) {
    const nextReturnState: ReturnState = {
      viewMode,
      scrollY: window.scrollY || document.documentElement.scrollTop || 0,
      propertyId: property.id,
    };

    returnStateRef.current = nextReturnState;
    saveReturnState(nextReturnState);

    setSelectedPropertyId(property.id);
    setPageMode("detail");
    setExpandedBasicId(null);

    window.setTimeout(() => {
      unlockDemoCards();
      window.scrollTo({ top: 0, behavior: "auto" });
    }, 0);
  }

  function returnToListings() {
    const restored = readReturnState(returnStateRef.current);

    setViewMode(restored.viewMode);
    setPageMode("browse");
    setExpandedBasicId(null);

    window.setTimeout(() => {
      unlockDemoCards();
      window.scrollTo({ top: restored.scrollY, behavior: "auto" });
    }, 80);
  }

  function toggleLike(id: string) {
    if (!currentUser) {
      setStatus("Sign in to like properties.");
      window.setTimeout(() => setStatus(""), 3000);
      return;
    }

    setLikedIds((current) => {
      const next = new Set(current);
      const isRemoving = next.has(id);
      
      if (isRemoving) next.delete(id);
      else next.add(id);

      try {
        const userKey = currentUser.id || currentUser.email || "guest";
        const raw = window.localStorage.getItem(LOCAL_LIKED_KEY_V1);
        const parsed = raw ? JSON.parse(raw) : {};
        parsed[userKey] = Array.from(next);
        
        window.localStorage.setItem(LOCAL_LIKED_KEY_V1, JSON.stringify(parsed));
      } catch {
        // Demo-only local like.
      }

      return next;
    });
  }

  function toggleSave(id: string) {
    if (!currentUser) {
      setStatus("Sign in to save properties.");
      window.setTimeout(() => setStatus(""), 3000);
      return;
    }

    setSavedIds((current) => {
      const next = new Set(current);
      const isRemoving = next.has(id);
      
      if (isRemoving) next.delete(id);
      else next.add(id);

      try {
        const userKey = currentUser.id || currentUser.email || "guest";
        const raw = window.localStorage.getItem(LOCAL_SAVED_KEY_V1);
        const parsed = raw ? JSON.parse(raw) : {};
        parsed[userKey] = Array.from(next);
        
        window.localStorage.setItem(LOCAL_SAVED_KEY_V1, JSON.stringify(parsed));
        
        setStatus(isRemoving ? "Property removed." : "Saved to workspace.");
        window.setTimeout(() => setStatus(""), 3000);
      } catch {
        // Demo-only local save.
      }

      return next;
    });
  }

  function shareProperty(property: DemoProperty) {
    const text = `${property.title} - ${property.location} - ${property.price}\nOpen listing: ${window.location.origin}/demo-view`;

    if (navigator.share) {
      navigator
        .share({
          title: property.title,
          text,
          url: `${window.location.origin}/demo-view`,
        })
        .catch(() => setStatus("Share cancelled."));
      return;
    }

    navigator.clipboard
      ?.writeText(text)
      .then(() => setStatus("Listing share text copied."))
      .catch(() => setStatus("Could not copy share text."));
  }

  function renderEmptyState() {
    return (
      <div className="flex min-h-[60vh] flex-col items-center justify-center px-6 text-center">
        <div className="mb-4 rounded-full bg-slate-100 p-6">
          <svg
            viewBox="0 0 24 24"
            className="h-10 w-10 text-slate-400"
            fill="none"
            stroke="currentColor"
            strokeWidth="1.5"
            strokeLinecap="round"
            strokeLinejoin="round"
          >
            <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z" />
            <polyline points="9 22 9 12 15 12 15 22" />
          </svg>
        </div>
        <h3 className="text-lg font-black text-slate-950">
          No listings available yet.
        </h3>
        <p className="mt-2 text-sm font-semibold text-slate-500">
          Post a listing to see it here.
        </p>
      </div>
    );
  }

  function renderGridCard(property: DemoProperty) {
    const residentialSubtypes = [
      "Apartment",
      "Penthouse",
      "Terrace Apartment",
      "Independent House",
      "Independent Building",
      "Villa",
      "Farmhouse",
      "Gated Society",
      "Service Apartment"
    ];

    let displaySubcategory = property.subcategory;
    if (property.subcategory !== "Studio Apartment" && residentialSubtypes.includes(property.subcategory)) {
      const bedrooms = parseInt(property.bedrooms);
      if (!isNaN(bedrooms) && bedrooms > 0) {
        displaySubcategory = `${bedrooms}BHK ${property.subcategory}`;
      }
    }

    const loc1 = property.locality || "";
    const loc2 = property.city || "";
    const showLoc1 = loc1 && loc1.toLowerCase() !== "location not provided";
    const showLoc2 = loc2 && loc2.toLowerCase() !== "city not provided";

    return (
      <button
        key={property.id}
        type="button"
        data-demo-property-card="true"
        onClick={() => openProperty(property)}
        className="group relative aspect-square overflow-hidden bg-slate-200 focus:outline-none"
        aria-label={`Open ${property.title}`}
        title={property.title}
      >
        {isVideoSrc(property.image) ? (
          <video
            src={property.image}
            muted
            playsInline
            loop
            autoPlay
            preload="metadata"
            controls={false}
            className="h-full w-full object-cover transition duration-300 group-hover:scale-105 group-focus:scale-105 group-active:scale-105"
          />
        ) : isUsableImageSrc(property.image) ? (
          <img
            src={property.image}
            alt={property.title}
            className="h-full w-full object-cover transition duration-300 group-hover:scale-105 group-focus:scale-105 group-active:scale-105"
            onError={(e) => {
              const target = e.target as HTMLImageElement;
              target.style.display = "none";
              target.onerror = null;
            }}
          />
        ) : (
          <div className="flex h-full w-full items-center justify-center opacity-20">
            <svg viewBox="0 0 24 24" className="h-10 w-10" fill="none" stroke="currentColor" strokeWidth="1.5">
              <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z" />
              <polyline points="9 22 9 12 15 12 15 22" />
            </svg>
          </div>
        )}

        <div className="absolute left-1.5 top-1.5 z-20 flex flex-col gap-1">
          <span
            className="rounded-full bg-yellow-400 px-1.5 py-0.5 text-[7px] font-black uppercase tracking-wider text-slate-950 shadow-md ring-1 ring-slate-950/10"
            title={property.status}
          >
            Pending
          </span>
        </div>

        <div className="absolute right-0 top-0 z-20 text-right" style={{ top: 0, right: 0 }}>
          <div className="inline-grid justify-items-end rounded-bl-xl rounded-tr-none rounded-tl-none rounded-br-none bg-blue-950/65 px-2 py-1.5 shadow-md backdrop-blur-[2px]">
            <p className="max-w-[6rem] truncate text-[10px] font-black leading-none text-yellow-300 drop-shadow-[0_1px_1px_rgba(0,0,0,0.8)]">
              {property.price}
            </p>
            <p className="mt-1 max-w-[6rem] truncate text-[8px] font-black leading-none text-white drop-shadow-[0_1px_1px_rgba(0,0,0,0.8)]">
              {displaySubcategory}
            </p>
          </div>
        </div>

        <div className="absolute left-0 bottom-0 z-20 text-left" style={{ bottom: 0, left: 0 }}>
          <div className="inline-flex flex-col rounded-tr-xl rounded-tl-none rounded-br-none rounded-bl-none bg-blue-950/65 px-2 py-1.5 shadow-md backdrop-blur-[2px]">
            {showLoc1 ? (
              <>
                <p className="line-clamp-1 text-left text-[8px] font-black leading-none text-white/90 drop-shadow-[0_1px_1px_rgba(0,0,0,0.8)]">
                  {loc1}
                </p>
                <p className="mt-0.5 line-clamp-1 text-left text-[9px] font-black leading-none text-white drop-shadow-[0_1px_1px_rgba(0,0,0,0.8)]">
                  {loc2 || "Location not provided"}
                </p>
              </>
            ) : (
              <p className="line-clamp-1 text-left text-[9px] font-black leading-none text-white drop-shadow-[0_1px_1px_rgba(0,0,0,0.8)]">
                {loc2 || "Location not provided"}
              </p>
            )}
          </div>
        </div>
      </button>
    );
  }

  function renderGridView() {
    if (isLoading) {
      return (
        <section className="min-h-screen bg-[#f8fafc] pb-32">
          <div className="px-2 pb-2 pt-2">
            <div className="rounded-[1.25rem] bg-white/95 px-3 py-2 shadow-sm ring-1 ring-slate-200">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
                Browse Grid
              </p>
              <div className="mt-1 flex items-end justify-between gap-3">
                <h1 className="text-lg font-black tracking-tight text-slate-950">
                  Loading Properties...
                </h1>
              </div>
            </div>
          </div>
          <div className="flex min-h-[60vh] flex-col items-center justify-center px-6 text-center">
            <div className="h-10 w-10 animate-spin rounded-full border-[3px] border-emerald-500 border-t-transparent" />
            <p className="mt-4 text-[10px] font-black uppercase tracking-[0.2em] text-slate-400">Fetching listing feed</p>
          </div>
        </section>
      );
    }

    if (visibleListings.length === 0) {
      return (
        <section className="min-h-screen bg-[#f8fafc] pb-32">
          <div className="px-2 pb-2 pt-2">
            <div className="rounded-[1.25rem] bg-white/95 px-3 py-2 shadow-sm ring-1 ring-slate-200">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
                Browse Grid
              </p>
              <div className="mt-1 flex items-end justify-between gap-3">
                <h1 className="text-lg font-black tracking-tight text-slate-950">
                  Browse Properties
                </h1>
              </div>
            </div>
          </div>
          {renderEmptyState()}
        </section>
      );
    }

    return (
      <section className="min-h-screen bg-[#f8fafc] pb-32">
        <div className="px-2 pb-2 pt-2">
          <div className="rounded-[1.25rem] bg-white/95 px-3 py-2 shadow-sm ring-1 ring-slate-200">
            <div className="flex items-center justify-between">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
                Listings
              </p>
            </div>
            <div className="mt-1 flex items-end justify-between gap-3">
              <h1 className="text-lg font-black tracking-tight text-slate-950">
                Listings • {visibleListings.length} visible
              </h1>
              <p className="text-[10px] font-black uppercase tracking-[0.16em] text-slate-400">
                Photo Grid
              </p>
            </div>
          </div>
        </div>

        <div className="navaxi-mobile-edge-photo-grid grid grid-cols-3 gap-[2px] px-0 sm:gap-[6px] lg:grid-cols-5 lg:gap-2 lg:px-0">
          {visibleListings.map(renderGridCard)}
        </div>
      </section>
    );
  }

  function renderBasicCard(property: DemoProperty) {
    const liked = likedIds.has(property.id);
    const saved = savedIds.has(property.id);
    const expanded = expandedBasicId === property.id;

    const mediaItems = property.images.filter((src) => isUsableImageSrc(src) || isVideoSrc(src));

    const activeMediaIndex = Math.min(
      basicMediaIndexById[property.id] || 0,
      Math.max(mediaItems.length - 1, 0)
    );
    const activeMedia = mediaItems[activeMediaIndex] || "";

    const cycleBasicMedia = (direction: -1 | 1) => {
      if (mediaItems.length <= 1) return;

      setBasicMediaIndexById((current) => {
        const currentIndex = current[property.id] || 0;
        const nextIndex =
          (currentIndex + direction + mediaItems.length) % mediaItems.length;

        return {
          ...current,
          [property.id]: nextIndex,
        };
      });
    };

    const actionTextClass =
      "flex shrink-0 items-center gap-1.5 bg-transparent p-0 text-[11px] font-black shadow-none ring-0 transition active:scale-95 text-slate-950";

    return (
      <article
        key={property.id}
        data-demo-basic-card="true"
        className="min-h-[calc(100svh-5.25rem)] bg-transparent text-slate-950"
      >
        <div
          className="relative aspect-[4/5] sm:aspect-auto sm:h-[420px] overflow-hidden rounded-t-[1.65rem] bg-slate-900 shadow-xl"
          role="button"
          tabIndex={0}
          onClick={() => openProperty(property)}
          onKeyDown={(event) => {
            if (event.key === "Enter" || event.key === " ") {
              event.preventDefault();
              openProperty(property);
            }
          }}
          aria-label={`Open ${property.title}`}
        >
          {isVideoSrc(activeMedia) ? (
            <div className="relative h-full w-full">
              <video
                src={activeMedia}
                muted
                playsInline
                loop
                autoPlay
                preload="metadata"
                className="h-full w-full object-cover"
                onClick={(e) => {
                    const video = e.target as HTMLVideoElement;
                    if (video.paused) video.play();
                    else video.pause();
                }}
                onError={(e) => {
                    const target = e.target as HTMLVideoElement;
                    target.style.display = "none";
                }}
              />
              <div className="pointer-events-none absolute inset-0 flex items-center justify-center opacity-0 transition hover:opacity-100">
                <p className="rounded-full bg-slate-950/50 px-4 py-2 text-xs font-bold text-white backdrop-blur-sm">
                    Tap to play / pause
                </p>
              </div>
            </div>
          ) : isUsableImageSrc(activeMedia) ? (
            <img
              alt={property.title}
              className="h-full w-full object-cover"
              src={activeMedia}
              onError={(e) => {
                const target = e.target as HTMLImageElement;
                target.style.display = "none";
                target.onerror = null;
              }}
            />
          ) : (
            <div className="flex h-full w-full items-center justify-center opacity-10">
              <svg viewBox="0 0 24 24" className="h-24 w-24 text-white" fill="none" stroke="currentColor" strokeWidth="1.5">
                <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z" />
                <polyline points="9 22 9 12 15 12 15 22" />
              </svg>
            </div>
          )}

          <div className="absolute inset-0 bg-gradient-to-b from-slate-950/35 via-transparent to-slate-950/85" />

          {mediaItems.length > 1 && (
            <>
              <button
                type="button"
                className="absolute left-2 top-1/2 z-40 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-white shadow-xl ring-1 ring-white/25 backdrop-blur transition hover:bg-slate-950/65 active:scale-95"
                aria-label="Previous property image"
                onClick={(event) => {
                  event.preventDefault();
                  event.stopPropagation();
                  cycleBasicMedia(-1);
                }}
              >
                <svg
                  viewBox="0 0 24 24"
                  className="h-5 w-5"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2.6"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  aria-hidden="true"
                >
                  <path d="M15.5 4.5 8 12l7.5 7.5" />
                </svg>
              </button>

              <button
                type="button"
                className="absolute right-2 top-1/2 z-40 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-white shadow-xl ring-1 ring-white/25 backdrop-blur transition hover:bg-slate-950/65 active:scale-95"
                aria-label="Next property image"
                onClick={(event) => {
                  event.preventDefault();
                  event.stopPropagation();
                  cycleBasicMedia(1);
                }}
              >
                <svg
                  viewBox="0 0 24 24"
                  className="h-5 w-5"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2.6"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  aria-hidden="true"
                >
                  <path d="M8.5 4.5 16 12l-7.5 7.5" />
                </svg>
              </button>
            </>
          )}

          <div className="pointer-events-none absolute left-2 top-2 z-20 flex flex-col gap-2">
            <span className="rounded-full bg-yellow-400 px-2.5 py-1 text-[10px] font-black uppercase tracking-[0.12em] text-slate-950 shadow-xl ring-2 ring-slate-950/20 backdrop-blur">
              {property.status}
            </span>
          </div>

          <div className="pointer-events-none absolute right-0 top-0 z-20 text-right">
            {renderPriceBlock(property)}
          </div>

          <div className="pointer-events-none absolute bottom-0 left-0 z-20 max-w-[75%]">
            {renderInfoBlock(property)}
          </div>

          <div className="pointer-events-none absolute bottom-3 right-3 z-20">
            {renderFeatureIcons(property, 9)}
          </div>
        </div>

        <div className="basic-view-slab rounded-b-[1.65rem] bg-white px-3 py-3 text-slate-950 shadow-xl">
          <div className="flex flex-nowrap items-center gap-3">
            <button
              type="button"
              className={`${actionTextClass} ${liked ? "text-rose-500" : "text-slate-950"}`}
              title="Like"
              aria-label="Like"
              onClick={() => toggleLike(property.id)}
            >
              <svg
                viewBox="0 0 24 24"
                className="h-5 w-5"
                fill={liked ? "currentColor" : "none"}
                stroke="currentColor"
                strokeWidth="2.2"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
              >
                <path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.6l-1-1a5.5 5.5 0 0 0-7.8 7.8l1 1L12 21l7.8-7.6 1-1a5.5 5.5 0 0 0 0-7.8Z" />
              </svg>
              <span className="tabular-nums">{liked ? "48" : "47"}</span>
            </button>

            <button
              type="button"
              className={actionTextClass}
              title="Share"
              aria-label="Share"
              onClick={() => shareProperty(property)}
            >
              <svg
                viewBox="0 0 24 24"
                className="h-5 w-5"
                fill="none"
                stroke="currentColor"
                strokeWidth="2.2"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
              >
                <path d="M22 2 11 13" />
                <path d="M22 2 15 22l-4-9-9-4 20-7Z" />
              </svg>
              <span className="tabular-nums">13</span>
            </button>

            <button
              type="button"
              className={`${actionTextClass} ${saved ? "text-emerald-600" : "text-slate-950"}`}
              title="Save"
              aria-label="Save"
              onClick={() => toggleSave(property.id)}
            >
              <svg
                viewBox="0 0 24 24"
                className="h-5 w-5"
                fill={saved ? "currentColor" : "none"}
                stroke="currentColor"
                strokeWidth="2.2"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
              >
                <path d="M6 3h12a1 1 0 0 1 1 1v17l-7-4-7 4V4a1 1 0 0 1 1-1Z" />
              </svg>
            </button>

            <div className="min-w-3 flex-1" />

            <button
              type="button"
              className="flex shrink-0 items-center gap-1.5 bg-transparent p-0 text-[11px] font-black uppercase tracking-[0.12em] text-slate-950 shadow-none ring-0 transition active:scale-95"
              title="Toggle details"
              aria-label="Toggle details"
              onClick={() => setExpandedBasicId(expanded ? null : property.id)}
            >
              Details
              <span className="text-base leading-none">{expanded ? "-" : "+"}</span>
            </button>
          </div>

          <h3 className="mt-2 line-clamp-1 text-sm font-black leading-tight text-slate-950">
            {property.title}
          </h3>

          {expanded ? (
            <div className="mt-3 grid grid-cols-2 gap-2">
              {detailRows(property).slice(0, 6).map(([label, value]) => (
                <div
                  key={label}
                  className="rounded-2xl bg-slate-50 p-3 ring-1 ring-slate-200"
                >
                  <p className="text-[10px] font-black uppercase tracking-[0.18em] text-slate-400">
                    {label}
                  </p>
                  <p className="mt-1 text-sm font-black text-slate-950">
                    {value}
                  </p>
                </div>
              ))}
            </div>
          ) : null}
        </div>
      </article>
    );
  }

  function renderBasicView() {
    if (isLoading) {
      return (
        <section className="min-h-screen bg-[#f8fafc] pb-32">
          <div className="px-3 pb-3 pt-2">
            <div className="rounded-[1.5rem] bg-white px-4 py-3 shadow-sm ring-1 ring-slate-200">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
                Basic View
              </p>
              <div className="mt-1 flex items-end justify-between gap-3">
                <h1 className="text-xl font-black tracking-tight text-slate-950">
                  Loading Properties...
                </h1>
              </div>
            </div>
          </div>
          <div className="flex min-h-[60vh] flex-col items-center justify-center px-6 text-center">
            <div className="h-10 w-10 animate-spin rounded-full border-[3px] border-emerald-500 border-t-transparent" />
            <p className="mt-4 text-[10px] font-black uppercase tracking-[0.2em] text-slate-400">Fetching listing feed</p>
          </div>
        </section>
      );
    }

    if (visibleListings.length === 0) {
      return (
        <section className="min-h-screen bg-[#f8fafc] pb-32">
          <div className="px-3 pb-3 pt-2">
            <div className="rounded-[1.5rem] bg-white px-4 py-3 shadow-sm ring-1 ring-slate-200">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
                Basic View
              </p>
              <div className="mt-1 flex items-end justify-between gap-3">
                <h1 className="text-xl font-black tracking-tight text-slate-950">
                  Browse Properties
                </h1>
              </div>
            </div>
          </div>
          {renderEmptyState()}
        </section>
      );
    }

    return (
      <section className="min-h-screen bg-[#f8fafc] pb-32">
        <div className="px-3 pb-3 pt-2">
          <div className="rounded-[1.5rem] bg-white px-4 py-3 shadow-sm ring-1 ring-slate-200">
            <div className="flex items-center justify-between">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
                Listings
              </p>
            </div>
            <div className="mt-1 flex items-end justify-between gap-3">
              <h1 className="text-xl font-black tracking-tight text-slate-950">
                Listings • {visibleListings.length} visible
              </h1>
            </div>
          </div>
        </div>

        <div className="grid gap-5 px-0">
          {visibleListings.map(renderBasicCard)}
        </div>
      </section>
    );
  }

  function renderDetail() {
    const property = selectedProperty;

    if (!property && isLoading) {
      return (
        <section className="min-h-screen bg-[#f8fafc] flex flex-col items-center justify-center">
          <div className="h-10 w-10 animate-spin rounded-full border-[3px] border-emerald-500 border-t-transparent" />
          <p className="mt-4 text-[10px] font-black uppercase tracking-[0.2em] text-slate-400">Loading detail...</p>
        </section>
      );
    }

    if (!property) return renderEmptyState();

    const liked = likedIds.has(property.id);
    const saved = savedIds.has(property.id);

    const raw = asRecord(property.raw);
    const snapshot = asRecord(raw.listing_snapshot || raw);
    
    const titleText = property.title || "Property detail";
    const areaText = property.area || "Area not provided";
    const locationText = property.location || property.city || "Location not provided";
    const priceText = property.price || "Price on request";
    const descriptionText =
      property.description ||
      "This is a verified listing. Verification notes, consultant routing, location context, and AI intelligence can be layered after the clean browsing journey is stable.";

    const mediaItems = property.images.filter((src) => isUsableImageSrc(src) || isVideoSrc(src));

    const activeMediaIndex = Math.min(
      detailMediaIndexById[property.id] || 0,
      Math.max(mediaItems.length - 1, 0)
    );

    const activeMedia = mediaItems[activeMediaIndex] || "";

    const cycleDetailMedia = (direction: -1 | 1) => {
      if (mediaItems.length <= 1) return;

      setDetailMediaIndexById((current) => {
        const currentIndex = current[property.id] || 0;
        const nextIndex =
          (currentIndex + direction + mediaItems.length) % mediaItems.length;

        return {
          ...current,
          [property.id]: nextIndex,
        };
      });
    };

    const bedroomSource = property.bedrooms || property.type || "";
    const bedroomMatch = bedroomSource.match(/\d+/);
    const bhkText = bedroomMatch ? `${bedroomMatch[0]} BHK` : "BHK";

    // Standard Icon Mapping from Workspace/Basic View
    const fullEmojiMap: Record<string, string> = {
      Bedrooms: "🛏️",
      Bathrooms: "🚿",
      Balcony: "🌇",
      Kitchen: "🥣",
      "Living Room": "🛋️",
      Garden: "🌹",
      Terrace: "☀️",
      Parking: "🚗",
      Floors: "🧱",
      "Store Room": "📦",
      "Total floors": "🏢",
      Units: "🔢",
      Rooms: "🏠",
      "Work Zones": "💼",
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
      "Shared Area": "🌳",
      "Study Area": "📚",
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
      TV: "📺",
      Housekeeping: "🧹",
      Laundry: "🧺",
      Meals: "🍽️",
      "Hot Water": "♨️",
      Reception: "🛎️",
      "Family Friendly": "👨‍👩‍👧‍👦",
      Breakfast: "🍳",
      "Private Room": "🔑",
      "Host On Property": "🏠",
      Warden: "👮",
      "Students Allowed": "🎓",
      "Professionals Allowed": "💼",
      "Women Only": "👩",
      "Men Only": "👨",
    };

    const counts = snapshot.counts || {};
    const features = snapshot.features || {};
    const allIcons: Array<{ key: string, emoji: string, count?: number }> = [];

    Object.entries(counts).forEach(([label, value]) => {
      if (typeof value === "number" && value > 0 && fullEmojiMap[label]) {
        allIcons.push({ key: label, emoji: fullEmojiMap[label], count: value });
      }
    });

    Object.entries(features).forEach(([label, value]) => {
      if (value === true && fullEmojiMap[label]) {
        if (!allIcons.some(i => i.key === label)) {
          allIcons.push({ key: label, emoji: fullEmojiMap[label] });
        }
      }
    });

    if (allIcons.length === 0) {
      allIcons.push({ key: "Bedrooms", emoji: "🛏️", count: parseInt(bedroomMatch?.[0] || "2") });
      allIcons.push({ key: "Bathrooms", emoji: "🚿", count: 2 });
    }

    const detailTableRows: Array<[string, string]> = [
      ["Title", titleText],
      ["Price", priceText],
      ["Purpose", firstValue(snapshot, ["purpose"]) || firstValue(raw, ["purpose"]) || "Not specified"],
      ["Category", firstValue(snapshot, ["category"]) || firstValue(raw, ["category"]) || "Not specified"],
      ["Type", property.type || "Property"],
      ["City", property.city],
      ["Locality", property.location],
      ["Area", areaText],
      ["BHK", bhkText],
      ["Bedrooms", property.bedrooms],
      ["Bathrooms", property.bathrooms],
      ["Status", property.status],
      ["Verification", firstValue(raw, ["admin_verification_status"]) || "Pending"],
      ["Media Count", `${mediaItems.length} images`],
    ];

    if (raw.created_at) {
      detailTableRows.push(["Created", new Date(String(raw.created_at)).toLocaleDateString()]);
    }

    const actionButtonClass =
      "grid h-9 w-9 shrink-0 place-items-center rounded-full bg-white text-slate-950 shadow-sm ring-1 ring-slate-200 transition hover:bg-slate-50 active:scale-95";

    return (
      <section
        data-demo-detail-card="true"
        className="min-h-screen bg-[#f8fafc] pb-32 text-slate-950"
      >
        <div className="sticky top-[5.25rem] z-40 border-b border-slate-200 bg-white/95 px-3 py-1.5 backdrop-blur grid grid-cols-3 items-center">
          <div className="flex justify-start">
            <button
              type="button"
              onClick={returnToListings}
              className="flex items-center gap-1.5 text-[11px] font-black uppercase tracking-wider text-slate-950 transition hover:text-slate-600 active:scale-95"
            >
              <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="3.5" strokeLinecap="round" strokeLinejoin="round">
                <path d="M19 12H5M12 19l-7-7 7-7" />
              </svg>
              Listings
            </button>
          </div>
          
          <p className="text-[10px] font-bold text-slate-400 text-center">
            This website is under construction.
          </p>

          <div />
        </div>

        <section className="relative aspect-[4/5] sm:aspect-auto sm:h-[520px] overflow-hidden bg-slate-950">
          {isVideoSrc(activeMedia) ? (
            <div className="relative h-full w-full">
              <video
                src={activeMedia}
                muted
                playsInline
                loop
                autoPlay
                preload="metadata"
                className="h-full w-full object-cover"
                onClick={(e) => {
                    const video = e.target as HTMLVideoElement;
                    if (video.paused) video.play();
                    else video.pause();
                }}
                onError={(e) => {
                    const target = e.target as HTMLVideoElement;
                    target.style.display = "none";
                }}
              />
              <div className="pointer-events-none absolute inset-0 flex items-center justify-center opacity-0 transition hover:opacity-100">
                <p className="rounded-full bg-slate-950/50 px-4 py-2 text-xs font-bold text-white backdrop-blur-sm">
                    Tap to play / pause
                </p>
              </div>
            </div>
          ) : isUsableImageSrc(activeMedia) ? (
            <img
              alt={titleText}
              className="h-full w-full object-cover"
              src={activeMedia}
              onError={(e) => {
                const target = e.target as HTMLImageElement;
                target.style.display = "none";
                target.onerror = null;
              }}
            />
          ) : (
            <div className="flex h-full w-full items-center justify-center opacity-10">
              <svg viewBox="0 0 24 24" className="h-24 w-24 text-white" fill="none" stroke="currentColor" strokeWidth="1.5">
                <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z" />
                <polyline points="9 22 9 12 15 12 15 22" />
              </svg>
            </div>
          )}

          <div className="absolute inset-0 bg-gradient-to-b from-slate-950/35 via-transparent to-slate-950/85" />

          {mediaItems.length > 1 && (
            <>
              <button
                type="button"
                className="absolute left-2 top-1/2 z-40 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-white shadow-xl ring-1 ring-white/25 backdrop-blur transition hover:bg-slate-950/65 active:scale-95"
                aria-label="Previous property image"
                onClick={(event) => {
                  event.preventDefault();
                  event.stopPropagation();
                  cycleDetailMedia(-1);
                }}
              >
                <svg
                  viewBox="0 0 24 24"
                  className="h-5 w-5"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2.6"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  aria-hidden="true"
                >
                  <path d="M15.5 4.5 8 12l7.5 7.5" />
                </svg>
              </button>

              <button
                type="button"
                className="absolute right-2 top-1/2 z-40 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-white shadow-xl ring-1 ring-white/25 backdrop-blur transition hover:bg-slate-950/65 active:scale-95"
                aria-label="Next property image"
                onClick={(event) => {
                  event.preventDefault();
                  event.stopPropagation();
                  cycleDetailMedia(1);
                }}
              >
                <svg
                  viewBox="0 0 24 24"
                  className="h-5 w-5"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2.6"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  aria-hidden="true"
                >
                  <path d="M8.5 4.5 16 12l-7.5 7.5" />
                </svg>
              </button>
            </>
          )}

          <div className="pointer-events-none absolute left-2 top-2 z-20 flex flex-col gap-2">
            <span className="rounded-full bg-yellow-400 px-2.5 py-1 text-[10px] font-black uppercase tracking-[0.12em] text-slate-950 shadow-xl ring-2 ring-slate-950/20 backdrop-blur">
              {property.status}
            </span>
          </div>

          <div className="pointer-events-none absolute right-0 top-0 z-20 text-right">
            {renderPriceBlock(property)}
          </div>

          <div className="pointer-events-none absolute bottom-0 left-0 z-20 max-w-[75%]">
            {renderInfoBlock(property)}
          </div>

          <div className="pointer-events-none absolute bottom-3 right-3 z-20">
            {renderFeatureIcons(property, 9)}
          </div>
        </section>

        <section className="px-3 pb-8 pt-3 md:px-4">
          <div className="flex flex-nowrap items-center gap-2 overflow-x-auto">
            <button
              type="button"
              className={`${actionButtonClass} ${liked ? "text-rose-500" : ""}`}
              title="Like"
              aria-label="Like"
              onClick={() => toggleLike(property.id)}
            >
              <svg
                viewBox="0 0 24 24"
                className="h-5 w-5"
                fill={liked ? "currentColor" : "none"}
                stroke="currentColor"
                strokeWidth="2.2"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
              >
                <path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.6l-1-1a5.5 5.5 0 0 0-7.8 7.8l1 1L12 21l7.8-7.6 1-1a5.5 5.5 0 0 0 0-7.8Z" />
              </svg>
            </button>

            <button
              type="button"
              className={actionButtonClass}
              title="Share"
              aria-label="Share"
              onClick={() => shareProperty(property)}
            >
              <svg
                viewBox="0 0 24 24"
                className="h-5 w-5"
                fill="none"
                stroke="currentColor"
                strokeWidth="2.2"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
              >
                <path d="M22 2 11 13" />
                <path d="M22 2 15 22l-4-9-9-4 20-7Z" />
              </svg>
            </button>

            <button
              type="button"
              className={`${actionButtonClass} ${saved ? "text-emerald-600" : ""}`}
              title="Save"
              aria-label="Save"
              onClick={() => toggleSave(property.id)}
            >
              <svg
                viewBox="0 0 24 24"
                className="h-5 w-5"
                fill={saved ? "currentColor" : "none"}
                stroke="currentColor"
                strokeWidth="2.2"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
              >
                <path d="M6 3h12a1 1 0 0 1 1 1v17l-7-4-7 4V4a1 1 0 0 1 1-1Z" />
              </svg>
            </button>

            <div className="min-w-3 flex-1" />

            <button
              type="button"
              className="shrink-0 rounded-full bg-white px-4 py-2.5 text-xs font-black text-slate-950 shadow-sm ring-1 ring-slate-200 transition hover:bg-slate-50 active:scale-95"
            >
              Use AI
            </button>

            <button
              type="button"
              className="shrink-0 rounded-full bg-emerald-400 px-4 py-2.5 text-xs font-black text-slate-950 shadow-sm transition active:scale-95"
            >
              Contact Owner
            </button>
          </div>

          {status ? (
            <p className="mt-3 rounded-2xl bg-emerald-50 px-3 py-2 text-xs font-black text-emerald-700 ring-1 ring-emerald-100">
              {status}
            </p>
          ) : null}

          <div className="mt-4 rounded-[1.5rem] bg-white p-4 ring-1 ring-slate-200">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
              Description
            </p>
            <p className="mt-3 text-sm font-semibold leading-6 text-slate-600">
              {descriptionText}
            </p>
          </div>

          <div className="mt-4 rounded-[1.5rem] bg-white p-4 ring-1 ring-slate-200">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
              Property Details
            </p>

            <div className="mt-3 overflow-hidden rounded-[1.1rem] ring-1 ring-slate-200/20">
              {detailTableRows.map(([label, value], index) => {
                const displayValue = safeText(value);
                if (!displayValue) return null;

                return (
                  <div
                    key={label}
                    className={`grid grid-cols-[8rem_1fr] gap-3 px-3 py-2.5 text-sm ${
                      index % 2 === 0 ? "bg-slate-50" : "bg-white"
                    }`}
                  >
                    <p className="text-[10px] font-black uppercase tracking-[0.14em] text-slate-400">
                      {label}
                    </p>
                    <p className="font-bold text-slate-700">
                      {displayValue}
                    </p>
                  </div>
                );
              })}
            </div>
          </div>

          <div className="mt-4 rounded-[1.25rem] bg-white px-4 py-3 ring-1 ring-slate-200">
            <div className="flex flex-wrap items-center justify-between gap-3">
              <div>
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
                  View in Map
                </p>
                <p className="mt-1 text-xs font-semibold text-slate-500">
                  Location preview and future 3D/map intelligence.
                </p>
              </div>

              <button
                type="button"
                className="shrink-0 rounded-full bg-slate-950 px-4 py-2.5 text-xs font-black text-white shadow-sm ring-1 ring-slate-950 transition hover:bg-slate-800 active:scale-95"
              >
                Open Map
              </button>
            </div>
          </div>

          <div className="mt-4 rounded-[1.5rem] bg-white p-4 ring-1 ring-slate-200">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
              AI Property Intelligence
            </p>
            <h3 className="mt-2 text-xl font-black text-slate-950">
              Reserved intelligence section
            </h3>
            <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
              Future data can include verification notes, pricing context, legal awareness, missing information, location risk signals, media quality checks, and Navaxi recommendations.
            </p>
          </div>

          <div className="mt-4 rounded-[1.5rem] bg-red-50 p-4 ring-1 ring-red-200">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-red-500">
              Report Listing
            </p>
            <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
              Report this listing if the information looks misleading, unsafe, duplicated, suspicious, or legally unclear.
            </p>
            <button
              type="button"
              className="mt-3 rounded-full bg-red-500 px-4 py-2.5 text-xs font-black text-white shadow-sm transition active:scale-95"
            >
              Report Listing
            </button>
          </div>
        </section>
      </section>
    );
  }

  return (
    <main className="navaxi-demo-view-clean-root navaxi-demo-view-free-content navaxi-demo-view-free-page min-h-screen bg-[#f8fafc] text-slate-950">
      <Navbar 
        cityOptions={cityOptions}
        selectedCity={selectedCity}
        onCityChange={selectCity}
        showCitySwitch={true}
      />
      <section
        data-spacing-fix="UNDER_CONSTRUCTION_GAP_FIX"
        className={`mx-auto max-w-7xl ${
          pageMode === "detail" ? "min-h-screen pb-28 pt-20" : "pb-28 pt-0"
        }`}
      >
        {pageMode === "detail"
          ? renderDetail()
          : viewMode === "basic"
            ? renderBasicView()
            : renderGridView()}
      </section>

      {/* Search Clear Portal */}
      {promptBarContainer && searchQuery && createPortal(
        <button
          type="button"
          onClick={clearSearch}
          className="mr-1 grid h-8 w-8 shrink-0 place-items-center rounded-full text-slate-400 transition hover:bg-slate-100 hover:text-slate-600 active:scale-90"
          title="Clear search"
          aria-label="Clear search"
        >
          <span className="text-xl font-bold leading-none">×</span>
        </button>,
        promptBarContainer
      )}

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

export default function DemoViewPage() {
  return (
    <Suspense fallback={<div>Loading...</div>}>
      <DemoViewContent />
    </Suspense>
  );
}

"use client";

import type { FormEvent, ReactNode } from "react";
import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { properties } from "@/data/properties";

type Property = {
  id: string | number;
  title?: string;
  location?: string;
  city?: string;
  price?: string | number;
  type?: string;
  purpose?: string;
  bedrooms?: string | number;
  bathrooms?: string | number;
  livingRoom?: string | number | boolean;
  balcony?: string | number | boolean;
  gardenArea?: string | number | boolean;
  terraceArea?: string | number | boolean;
  area?: string | number;
  status?: string;
  description?: string;
  image?: string;
  isFeatured?: boolean;
  isVerified?: boolean;
  amenities?: string[];
  furnishingStatus?: string;
  availableFrom?: string;
  parking?: string | number | boolean;
  [key: string]: unknown;
};

type ChatMessage = {
  id: string;
  role: "user" | "assistant";
  text: string;
};

type ChatThread = {
  id: string;
  title: string;
  query: string;
  mode: "AI Search";
  messages: ChatMessage[];
};

type ListingView = "tiles" | "basic";

const SAVED_PROPERTIES_KEY = "stayfinder_saved_properties";
const GUEST_AI_THREADS_KEY = "stayfinder_guest_ai_threads_session";
const LIKED_PROPERTIES_KEY = "stayfinder_liked_property_ids";
const BOOKMARKED_PROPERTIES_KEY = "stayfinder_favorite_property_ids";

const promptCoachTips = [
  "Try: 3BHK in Indiranagar that is kid and pet friendly, within 5 km of a school.",
  "Try: A safe PG for girls with Wi-Fi near Loyola College.",
  "Try: A quiet 2BHK with parking near the market under â‚¹30k.",
];

function makeId(prefix: string) {
  return `${prefix}-${Date.now()}-${Math.random().toString(16).slice(2)}`;
}

function createThread(index = 1): ChatThread {
  return {
    id: makeId("thread"),
    title: `Context ${index}`,
    query: "",
    mode: "AI Search",
    messages: [],
  };
}

function safeText(value: unknown): string {
  if (value === null || value === undefined) return "";
  if (typeof value === "boolean") return value ? "Yes" : "No";
  return String(value);
}

function displayText(value: unknown): string {
  return safeText(value)
    .replace(/Ã¢â€šÂ¹/g, "\u20B9")
    .replace(/Ã¢â€ â€™/g, "\u2192")
    .replace(/Ã¢Å“â€¦/g, "Verified");
}

function normalizeImageSrc(image?: string): string {
  if (!image) return "/property1.jpg";
  if (image.startsWith("/")) return image;
  return `/${image}`;
}

function getPropertyId(property: Property): string {
  return String(property.id);
}

function readStringArray(key: string): string[] {
  try {
    const raw = window.localStorage.getItem(key);
    const parsed = raw ? JSON.parse(raw) : [];

    return Array.isArray(parsed) ? parsed.map(String) : [];
  } catch {
    return [];
  }
}

function writeStringArray(key: string, value: string[]) {
  window.localStorage.setItem(key, JSON.stringify(value));
}

function isListingIntent(query: string): boolean {
  const q = query.toLowerCase();

  return [
    "list my property",
    "add property",
    "post property",
    "create listing",
    "make listing",
    "rent out",
    "sell my property",
    "list property",
  ].some((phrase) => q.includes(phrase));
}

function propertySearchText(property: Property): string {
  const values = Object.values(property).map(safeText).join(" ");

  const bedrooms = safeText(property.bedrooms);
  const bhkText = bedrooms ? `${bedrooms}bhk ${bedrooms} bedroom ${bedrooms} bedrooms` : "";

  const featureText = [
    property.balcony ? "balcony" : "",
    property.gardenArea ? "garden garden area" : "",
    property.terraceArea ? "terrace" : "",
    property.livingRoom ? "living room hall" : "",
  ].join(" ");

  return `${values} ${bhkText} ${featureText}`.toLowerCase();
}

function propertyMatchesQuery(property: Property, query: string): boolean {
  const q = query.trim().toLowerCase();

  if (!q) return true;

  const searchable = propertySearchText(property);

  const normalizedQuery = q
    .replace(/\s+/g, " ")
    .replace("wi-fi", "wifi")
    .replace("wi fi", "wifi");

  const normalizedSearchable = searchable
    .replace(/\s+/g, " ")
    .replace("wi-fi", "wifi")
    .replace("wi fi", "wifi");

  const tokens = normalizedQuery
    .split(" ")
    .map((token) => token.trim())
    .filter(Boolean)
    .filter((token) => !["in", "with", "near", "for", "a", "an", "the"].includes(token));

  if (normalizedSearchable.includes(normalizedQuery)) return true;

  return tokens.every((token) => normalizedSearchable.includes(token));
}

function filterProperties(sourceProperties: Property[], query: string, listingIntent: boolean) {
  if (listingIntent) return sourceProperties;

  return sourceProperties.filter((property) => propertyMatchesQuery(property, query));
}

function getAssistantReply(resultCount: number, listingIntent: boolean) {
  if (listingIntent) {
    return "Listing flow detected. Use the List button in the navbar.";
  }

  if (resultCount === 0) {
    return "No clean match yet. Try a city, property type, or simpler phrase.";
  }

  return `${resultCount} result${resultCount === 1 ? "" : "s"} found.`;
}

function amenityBadgeLabel(amenity: string) {
  const clean = amenity.toLowerCase();

  if (clean.includes("wifi")) return "Wi";
  if (clean.includes("parking")) return "P";
  if (clean.includes("ac")) return "AC";
  if (clean.includes("lift")) return "L";
  if (clean.includes("security")) return "Sec";
  if (clean.includes("cctv")) return "Cam";
  if (clean.includes("backup")) return "Pow";
  if (clean.includes("water")) return "Wat";
  if (clean.includes("kitchen")) return "Kit";
  if (clean.includes("machine")) return "Wash";
  if (clean.includes("fridge")) return "Fr";
  if (clean.includes("gym")) return "Gym";
  if (clean.includes("pool")) return "Pool";
  if (clean.includes("garden")) return "Grd";
  if (clean.includes("housekeeping")) return "HK";
  if (clean.includes("laundry")) return "Lau";

  return amenity.slice(0, 3);
}

function SakaFrame({
  children,
  className = "",
}: {
  children: ReactNode;
  className?: string;
}) {
  return (
    <div
      className={`rounded-[2rem] p-[2px] shadow-2xl ${className}`}
      style={{
        background:
          "linear-gradient(135deg,#38bdf8 0%,#60a5fa 18%,#3b82f6 36%,#6366f1 54%,#8b5cf6 72%,#a855f7 88%,#38bdf8 100%)",
      }}
    >
      <div className="overflow-hidden rounded-[1.86rem] bg-slate-950">{children}</div>
    </div>
  );
}

function AIPortalToggle({
  isOpen,
  onToggle,
  listingView,
  onListingViewChange,
  showClear,
  onClear,
}: {
  isOpen: boolean;
  onToggle: () => void;
  listingView: ListingView;
  onListingViewChange: (view: ListingView) => void;
  showClear: boolean;
  onClear: () => void;
}) {
  return (
    <div className="grid grid-cols-[1fr_auto_1fr] items-center gap-2 px-1 pb-[2px] pt-[3px]">
      <div className="min-w-0" />

      <button
        type="button"
        onClick={onToggle}
        className={`touch-manipulation rounded-full px-3 py-[4px] text-[10.5px] font-black leading-none shadow-md transition active:scale-95 ${
          isOpen
            ? "bg-gradient-to-r from-emerald-300 via-emerald-500 to-teal-500 text-slate-950 shadow-emerald-500/20"
            : "bg-gradient-to-r from-amber-200 via-yellow-300 to-orange-300 text-slate-950 shadow-yellow-400/20"
        }`}
      >
        <span className="inline-flex items-center gap-1.5">
          <span
            className={`h-1.5 w-1.5 rounded-full ${
              isOpen
                ? "bg-emerald-950 shadow-[0_0_10px_rgba(6,95,70,0.85)]"
                : "bg-orange-700 shadow-[0_0_10px_rgba(194,65,12,0.75)]"
            }`}
          />
          {isOpen ? "AI ACTIVATED" : "AI ON STANDBY"}
        </span>
      </button>

      <div className="flex min-w-0 justify-end gap-1">
        {showClear && (
          <button
            type="button"
            onClick={onClear}
            className="grid h-8 w-8 place-items-center rounded-full bg-white/10 text-xs font-black text-white ring-1 ring-white/15 transition hover:bg-white/20 active:scale-95"
            aria-label="Clear chat"
            title="Clear chat"
          >
            x
          </button>
        )}

        <div className="inline-flex h-8 min-w-[5.75rem] items-center justify-center rounded-full bg-white/10 p-1 ring-1 ring-white/15">
          <button
            type="button"
            onClick={() => onListingViewChange("tiles")}
            className={`grid h-6 flex-1 place-items-center rounded-full text-sm font-black transition ${
              listingView === "tiles"
                ? "bg-white/20 text-white shadow-sm"
                : "text-white/70 hover:text-white"
            }`}
            aria-label="Tiles view"
            title="Tiles view"
          >
            {"\u25A6"}
          </button>

          <button
            type="button"
            onClick={() => onListingViewChange("basic")}
            className={`grid h-6 flex-1 place-items-center rounded-full text-sm font-black transition ${
              listingView === "basic"
                ? "bg-white/20 text-white shadow-sm"
                : "text-white/70 hover:text-white"
            }`}
            aria-label="Basic view"
            title="Basic view"
          >
            {"\u2630"}
          </button>
        </div>
      </div>
    </div>
  );
}

function PropertyPhotoTileCard({ property }: { property: Property }) {
  const amenities = Array.isArray(property.amenities)
    ? property.amenities.map(displayText).filter(Boolean)
    : [];

  const shownAmenities = amenities.slice(0, 6);
  const hasMoreAmenities = amenities.length > shownAmenities.length;

  return (
    <Link
      href={`/property/${property.id}`}
      className="group relative aspect-square overflow-hidden bg-slate-200 focus:outline-none"
      title={displayText(property.title) || "Property"}
    >
      <img
        src={normalizeImageSrc(property.image)}
        alt={displayText(property.title) || "Property image"}
        className="h-full w-full object-cover transition duration-300 group-hover:scale-105 group-focus:scale-105 group-active:scale-105"
      />

      <div className="absolute inset-0 bg-gradient-to-t from-slate-950/55 via-transparent to-slate-950/15" />

      <div className="absolute right-1 top-1 z-10 grid justify-items-end gap-1 sm:right-2 sm:top-2">
        <span className="max-w-24 truncate rounded-full bg-white/95 px-2 py-1 text-[9px] font-black text-slate-950 shadow-md backdrop-blur sm:max-w-32 sm:text-[10px] lg:text-xs">
          {displayText(property.price) || "Ask"}
        </span>

        {property.bedrooms && (
          <span className="rounded-full bg-white/90 px-2 py-0.5 text-[9px] font-black text-slate-950 shadow-md backdrop-blur sm:text-[10px] lg:text-xs">
            {displayText(property.bedrooms)} Beds
          </span>
        )}
      </div>

      {property.isVerified && (
        <span className="absolute left-1 top-1 z-10 rounded-full bg-white/90 px-2 py-0.5 text-[8px] font-black text-slate-950 shadow-md backdrop-blur sm:left-2 sm:top-2 sm:text-[10px]">
          Verified
        </span>
      )}

      <div className="absolute inset-x-1 bottom-1 z-10 sm:inset-x-2 sm:bottom-2">
        <p className="truncate rounded-full bg-slate-950/72 px-2 py-1 text-[9px] font-black text-white shadow-md backdrop-blur sm:text-[10px] lg:text-xs">
          {displayText(property.location) || displayText(property.city) || "Location"}
        </p>
      </div>

      <div className="absolute inset-0 flex flex-col justify-end bg-slate-950/0 p-2 opacity-0 transition duration-200 group-hover:bg-slate-950/72 group-hover:opacity-100 group-focus:bg-slate-950/72 group-focus:opacity-100 group-active:bg-slate-950/72 group-active:opacity-100 sm:p-3">
        <p className="truncate text-[10px] font-black text-white sm:text-xs lg:text-sm">
          {displayText(property.title) || "Untitled"}
        </p>

        <p className="truncate text-[9px] font-semibold text-white/75 sm:text-[10px] lg:text-xs">
          {displayText(property.type) || "Property"}
        </p>

        <div className="mt-2 hidden flex-wrap gap-1 sm:flex">
          {property.bathrooms && (
            <span className="rounded-full bg-white/15 px-2 py-1 text-[9px] font-black text-white">
              {displayText(property.bathrooms)} Ba
            </span>
          )}

          {property.area && (
            <span className="rounded-full bg-white/15 px-2 py-1 text-[9px] font-black text-white">
              {displayText(property.area)}
            </span>
          )}

          {shownAmenities.map((amenity) => (
            <span
              key={amenity}
              title={amenity}
              className="grid h-6 min-w-6 place-items-center rounded-full bg-white px-1.5 text-[8px] font-black text-slate-950"
            >
              {amenityBadgeLabel(amenity)}
            </span>
          ))}

          {hasMoreAmenities && (
            <span className="grid h-6 min-w-6 place-items-center rounded-full bg-white/15 px-1.5 text-[8px] font-black text-white">
              ...
            </span>
          )}
        </div>
      </div>
    </Link>
  );
}

function PropertyTileCard({ property }: { property: Property }) {
  return (
    <Link
      href={`/property/${property.id}`}
      className="group overflow-hidden rounded-3xl border border-slate-200 bg-white shadow-sm transition hover:-translate-y-1 hover:shadow-xl dark:border-white/10 dark:bg-slate-950"
    >
      <div className="relative h-64 overflow-hidden bg-slate-100 lg:h-72">
        <img
          src={normalizeImageSrc(property.image)}
          alt={displayText(property.title) || "Property image"}
          className="h-full w-full object-cover transition duration-500 group-hover:scale-105"
        />

        <div className="absolute right-4 top-4 grid justify-items-end gap-2">
          <span className="rounded-full bg-white px-3 py-2 text-sm font-black text-slate-950 shadow-lg">
            {displayText(property.price) || "Ask"}
          </span>

          {property.bedrooms && (
            <span className="rounded-full bg-white/90 px-3 py-1.5 text-xs font-black text-slate-950 shadow-lg backdrop-blur">
              {displayText(property.bedrooms)} Beds
            </span>
          )}
        </div>

        {property.isVerified && (
          <span className="absolute left-4 top-4 rounded-full bg-white/90 px-3 py-1 text-xs font-black text-slate-950 shadow-sm backdrop-blur">
            Verified
          </span>
        )}

        <div className="absolute inset-x-0 bottom-0 bg-gradient-to-t from-slate-950/85 via-slate-950/35 to-transparent p-4 text-white">
          <div className="min-w-0">
            <p className="text-xs font-bold uppercase tracking-[0.2em] text-white/70">
              {displayText(property.type) || "Property"}
            </p>

            <h3 className="mt-1 truncate text-lg font-black">
              {displayText(property.title) || "Untitled Property"}
            </h3>

            <p className="mt-1 truncate text-sm text-white/85">
              {[property.location, property.city].map(displayText).filter(Boolean).join(", ") ||
                "Location not added"}
            </p>
          </div>
        </div>
      </div>

      <div className="space-y-4 p-4">
        <div className="flex flex-wrap gap-2 text-xs text-slate-700 dark:text-slate-300">
          {property.bathrooms && (
            <span className="rounded-full bg-slate-100 px-3 py-1 dark:bg-white/10">
              Baths: {displayText(property.bathrooms)}
            </span>
          )}

          {property.area && (
            <span className="rounded-full bg-slate-100 px-3 py-1 dark:bg-white/10">
              {displayText(property.area)}
            </span>
          )}

          {property.status && (
            <span className="rounded-full bg-emerald-50 px-3 py-1 font-bold text-emerald-700 dark:bg-emerald-400/10 dark:text-emerald-200">
              {displayText(property.status)}
            </span>
          )}
        </div>

        <div className="flex items-center justify-between border-t border-slate-100 pt-3 dark:border-white/10">
          <p className="min-w-0 truncate text-sm text-slate-600 dark:text-slate-400">
            {displayText(property.description) || "Property details available on request."}
          </p>

          <span className="ml-3 shrink-0 text-sm font-black text-slate-950 group-hover:text-emerald-700 dark:text-white">
            View {"\u2192"}
          </span>
        </div>
      </div>
    </Link>
  );
}

function BasicPropertyCard({
  property,
  isLiked,
  isBookmarked,
  onToggleLike,
  onToggleBookmark,
  onShare,
}: {
  property: Property;
  isLiked: boolean;
  isBookmarked: boolean;
  onToggleLike: (property: Property) => void;
  onToggleBookmark: (property: Property) => void;
  onShare: (property: Property) => void;
}) {
  return (
    <article className="mx-auto w-full max-w-xl overflow-hidden rounded-3xl border border-slate-200 bg-white shadow-sm transition hover:shadow-lg dark:border-white/10 dark:bg-white/5">
      <Link href={`/property/${property.id}`} className="block">
        <div className="relative h-[22rem] overflow-hidden bg-slate-100 sm:h-[26rem]">
          <img
            src={normalizeImageSrc(property.image)}
            alt={displayText(property.title) || "Property image"}
            className="h-full w-full object-cover"
          />

          {property.isVerified && (
            <span className="absolute left-4 top-4 rounded-full bg-white/90 px-3 py-1 text-xs font-black text-slate-950 shadow-sm backdrop-blur">
              Verified
            </span>
          )}
        </div>
      </Link>

      <div className="space-y-4 p-5">
        <div className="flex items-start justify-between gap-3">
          <Link href={`/property/${property.id}`} className="min-w-0">
            <p className="text-xs font-black uppercase tracking-[0.18em] text-slate-500 dark:text-slate-400">
              {displayText(property.type) || "Property"}
            </p>

            <h3 className="mt-1 text-xl font-black text-slate-950 dark:text-white">
              {displayText(property.title) || "Untitled Property"}
            </h3>

            <p className="mt-1 text-sm font-semibold text-slate-600 dark:text-slate-300">
              {[property.location, property.city].map(displayText).filter(Boolean).join(", ") ||
                "Location not added"}
            </p>
          </Link>

          <p className="shrink-0 rounded-full bg-slate-950 px-3 py-2 text-sm font-black text-white dark:bg-white dark:text-slate-950">
            {displayText(property.price) || "Ask"}
          </p>
        </div>

        <div className="flex flex-wrap gap-2 text-xs text-slate-700 dark:text-slate-300">
          {property.bedrooms && (
            <span className="rounded-full bg-slate-100 px-3 py-1 dark:bg-white/10">
              {displayText(property.bedrooms)} Beds
            </span>
          )}

          {property.bathrooms && (
            <span className="rounded-full bg-slate-100 px-3 py-1 dark:bg-white/10">
              {displayText(property.bathrooms)} Baths
            </span>
          )}

          {property.area && (
            <span className="rounded-full bg-slate-100 px-3 py-1 dark:bg-white/10">
              {displayText(property.area)}
            </span>
          )}

          {property.status && (
            <span className="rounded-full bg-emerald-50 px-3 py-1 font-black text-emerald-700 dark:bg-emerald-400/10 dark:text-emerald-200">
              {displayText(property.status)}
            </span>
          )}
        </div>

        <div className="grid grid-cols-4 gap-2 border-t border-slate-100 pt-3 dark:border-white/10">
          <button
            type="button"
            onClick={() => onToggleLike(property)}
            className={`rounded-2xl px-3 py-2 text-xs font-black transition ${
              isLiked
                ? "bg-emerald-100 text-emerald-800 dark:bg-emerald-400/15 dark:text-emerald-200"
                : "bg-slate-100 text-slate-700 hover:bg-slate-200 dark:bg-white/10 dark:text-slate-200"
            }`}
          >
            {isLiked ? "Liked" : "Like"}
          </button>

          <button
            type="button"
            onClick={() => onToggleBookmark(property)}
            className={`rounded-2xl px-3 py-2 text-xs font-black transition ${
              isBookmarked
                ? "bg-blue-100 text-blue-800 dark:bg-blue-400/15 dark:text-blue-200"
                : "bg-slate-100 text-slate-700 hover:bg-slate-200 dark:bg-white/10 dark:text-slate-200"
            }`}
          >
            {isBookmarked ? "Saved" : "Save"}
          </button>

          <button
            type="button"
            onClick={() => onShare(property)}
            className="rounded-2xl bg-slate-100 px-3 py-2 text-xs font-black text-slate-700 transition hover:bg-slate-200 dark:bg-white/10 dark:text-slate-200"
          >
            Share
          </button>

          <Link
            href={`/property/${property.id}`}
            className="rounded-2xl bg-slate-950 px-3 py-2 text-center text-xs font-black text-white transition hover:bg-slate-800 dark:bg-white dark:text-slate-950"
          >
            View
          </Link>
        </div>
      </div>
    </article>
  );
}

export default function HomePage() {
  const [savedProperties, setSavedProperties] = useState<Property[]>([]);
  const [query, setQuery] = useState("");
  const [threads, setThreads] = useState<ChatThread[]>(() => [createThread(1)]);
  const [activeThreadId, setActiveThreadId] = useState("");
  const [isChatOpen, setIsChatOpen] = useState(true);
  const [coachTipIndex, setCoachTipIndex] = useState(0);
  const [hasLoadedChatMemory, setHasLoadedChatMemory] = useState(false);
  const [listingView, setListingView] = useState<ListingView>("tiles");
  const [likedIds, setLikedIds] = useState<string[]>([]);
  const [bookmarkedIds, setBookmarkedIds] = useState<string[]>([]);

  useEffect(() => {
    try {
      const raw = localStorage.getItem(SAVED_PROPERTIES_KEY);
      const parsed = raw ? JSON.parse(raw) : [];

      if (Array.isArray(parsed)) {
        setSavedProperties(parsed);
      }
    } catch {
      setSavedProperties([]);
    }

    setLikedIds(readStringArray(LIKED_PROPERTIES_KEY));
    setBookmarkedIds(readStringArray(BOOKMARKED_PROPERTIES_KEY));
  }, []);

  useEffect(() => {
    const interval = window.setInterval(() => {
      setCoachTipIndex((current) => (current + 1) % promptCoachTips.length);
    }, 6500);

    return () => window.clearInterval(interval);
  }, []);

  useEffect(() => {
    try {
      const storedThreads = window.sessionStorage.getItem(GUEST_AI_THREADS_KEY);

      if (storedThreads) {
        const parsed = JSON.parse(storedThreads);

        if (Array.isArray(parsed) && parsed.length > 0) {
          setThreads(parsed);
          setActiveThreadId(parsed[0].id);
          setHasLoadedChatMemory(true);
          return;
        }
      }
    } catch {
      // Fresh session.
    }

    setThreads((current) => {
      if (current.length > 0) {
        setActiveThreadId(current[0].id);
        return current;
      }

      const firstThread = createThread(1);
      setActiveThreadId(firstThread.id);
      return [firstThread];
    });

    setHasLoadedChatMemory(true);
  }, []);

  useEffect(() => {
    if (!hasLoadedChatMemory) return;

    window.sessionStorage.setItem(GUEST_AI_THREADS_KEY, JSON.stringify(threads));
  }, [hasLoadedChatMemory, threads]);

  useEffect(() => {
    const previousOverflow = document.body.style.overflow;

    if (isChatOpen) {
      document.body.style.overflow = "hidden";
    } else {
      document.body.style.overflow = previousOverflow || "";
    }

    return () => {
      document.body.style.overflow = previousOverflow;
    };
  }, [isChatOpen]);

  const allProperties = useMemo<Property[]>(() => {
    return [...(properties as unknown as Property[]), ...savedProperties];
  }, [savedProperties]);

  const activeThread = useMemo(() => {
    return threads.find((thread) => thread.id === activeThreadId) || threads[0];
  }, [activeThreadId, threads]);

  const activeQuery = activeThread?.query || "";
  const listingIntent = isListingIntent(activeQuery);

  const visibleProperties = useMemo(() => {
    return filterProperties(allProperties, activeQuery, listingIntent);
  }, [allProperties, activeQuery, listingIntent]);

  function updateActiveThread(updates: Partial<ChatThread>) {
    setThreads((current) =>
      current.map((thread) =>
        thread.id === activeThread?.id
          ? {
              ...thread,
              ...updates,
            }
          : thread
      )
    );
  }

  function minimizeToResults() {
    setIsChatOpen(false);

    window.setTimeout(() => {
      document.getElementById("properties")?.scrollIntoView({
        behavior: "smooth",
        block: "start",
      });
    }, 120);
  }

  function handleSearch(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    const cleanQuery = query.trim();

    if (!cleanQuery || !activeThread) return;

    const isListing = isListingIntent(cleanQuery);
    const nextResults = filterProperties(allProperties, cleanQuery, isListing);
    const assistantText = getAssistantReply(nextResults.length, isListing);

    setThreads((current) =>
      current.map((thread) =>
        thread.id === activeThread.id
          ? {
              ...thread,
              query: cleanQuery,
              mode: "AI Search",
              title:
                thread.messages.length === 0 && thread.title.startsWith("Context")
                  ? cleanQuery.slice(0, 22) || thread.title
                  : thread.title,
              messages: [
                ...thread.messages,
                {
                  id: makeId("user"),
                  role: "user",
                  text: cleanQuery,
                },
                {
                  id: makeId("assistant"),
                  role: "assistant",
                  text: assistantText,
                },
              ],
            }
          : thread
      )
    );

    setQuery("");
    minimizeToResults();
  }

  function clearCurrentThread() {
    if (!activeThread) return;

    updateActiveThread({
      query: "",
      messages: [],
      mode: "AI Search",
    });

    setQuery("");
    setIsChatOpen(true);
  }

  function createNewThread() {
    const nextThread = createThread(threads.length + 1);

    setThreads((current) => [nextThread, ...current]);
    setActiveThreadId(nextThread.id);
    setQuery("");
    setIsChatOpen(true);
  }

  function closeThread(threadId: string) {
    setThreads((current) => {
      if (current.length <= 1) {
        const freshThread = createThread(1);
        setActiveThreadId(freshThread.id);
        setQuery("");
        return [freshThread];
      }

      const nextThreads = current.filter((thread) => thread.id !== threadId);

      if (activeThreadId === threadId) {
        setActiveThreadId(nextThreads[0]?.id || "");
        setQuery("");
      }

      return nextThreads;
    });
  }

  function selectThread(thread: ChatThread) {
    setActiveThreadId(thread.id);
    setQuery("");
    setIsChatOpen(true);
  }

  function toggleChatOpen() {
    setIsChatOpen((current) => !current);
  }

  function toggleLike(property: Property) {
    const id = getPropertyId(property);

    setLikedIds((current) => {
      const next = current.includes(id)
        ? current.filter((item) => item !== id)
        : [id, ...current];

      writeStringArray(LIKED_PROPERTIES_KEY, next);
      return next;
    });
  }

  function toggleBookmark(property: Property) {
    const id = getPropertyId(property);

    setBookmarkedIds((current) => {
      const next = current.includes(id)
        ? current.filter((item) => item !== id)
        : [id, ...current];

      writeStringArray(BOOKMARKED_PROPERTIES_KEY, next);
      window.dispatchEvent(new Event("favoritesUpdated"));
      return next;
    });
  }

  async function shareProperty(property: Property) {
    const url = `${window.location.origin}/property/${property.id}`;
    const title = displayText(property.title) || "StayFinder property";

    try {
      if (navigator.share) {
        await navigator.share({
          title,
          text: title,
          url,
        });
        return;
      }

      await navigator.clipboard.writeText(url);
      alert("Property link copied.");
    } catch {
      // User cancelled share or clipboard failed.
    }
  }

  const composer = (
    <form onSubmit={handleSearch} className="w-full max-w-full">
      <div className="flex w-full max-w-full items-end gap-2 rounded-3xl bg-white p-2 text-slate-950 shadow-xl">
        <label className="grid h-10 w-10 shrink-0 cursor-pointer place-items-center rounded-2xl bg-slate-100 text-lg font-black text-slate-700 transition hover:bg-slate-200 md:h-11 md:w-11">
          +
          <input type="file" className="hidden" aria-label="Attach property file" />
        </label>

        <textarea
          value={query}
          onFocus={() => setIsChatOpen(true)}
          onChange={(event) => setQuery(event.target.value)}
          placeholder="Tell me what you need..."
          rows={2}
          className="min-h-10 min-w-0 flex-1 resize-none rounded-2xl border border-slate-100 px-3 py-3 text-sm text-slate-950 outline-none transition focus:border-emerald-400 md:min-h-11 md:px-4"
        />

        <button
          type="submit"
          className="grid h-10 shrink-0 place-items-center rounded-2xl bg-emerald-600 px-3 text-xs font-black text-white transition hover:bg-emerald-700 md:h-11 md:px-4 md:text-sm"
        >
          Send
        </button>
      </div>
    </form>
  );

  return (
    <main className="min-h-screen overflow-x-hidden bg-[#f8fafc] pb-28 text-slate-950 dark:bg-slate-950 dark:text-white md:pb-0 lg:pb-44">
      <span id="home" className="block scroll-mt-28" />
      <span id="hotels" className="block h-0 scroll-mt-28" />
      <span id="bnb" className="block h-0 scroll-mt-28" />
      <span id="pg" className="block h-0 scroll-mt-28" />
      <span id="services" className="block h-0 scroll-mt-28" />

      <section className="fixed inset-x-0 top-[3.55rem] z-40 mx-auto w-full px-3 lg:top-auto lg:bottom-4 lg:px-6">
        <div className="mx-auto w-full max-w-5xl">
          {isChatOpen ? (
            <SakaFrame>
              <div className="relative flex w-full max-w-full max-h-[calc(100svh-8.35rem)] flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white md:min-h-[calc(100svh-10.65rem)] md:max-h-[calc(100svh-7.55rem)] lg:min-h-[calc(100svh-8.25rem)] lg:max-h-[calc(100svh-8.25rem)]">
                <div className="flex w-full max-w-full items-center gap-2 overflow-x-auto border-b border-white/10 px-2 py-3 md:px-4">
                  {threads.map((thread) => (
                    <div
                      key={thread.id}
                      className={`flex shrink-0 items-center gap-1 rounded-full px-2 py-1.5 text-xs font-black transition ${
                        activeThread?.id === thread.id
                          ? "bg-white text-slate-950"
                          : "bg-white/10 text-white ring-1 ring-white/10 hover:bg-white/20"
                      }`}
                    >
                      <button
                        type="button"
                        onClick={() => selectThread(thread)}
                        className="max-w-28 truncate px-1"
                      >
                        {thread.title}
                      </button>

                      <button
                        type="button"
                        onClick={() => closeThread(thread.id)}
                        className={`grid h-5 w-5 place-items-center rounded-full text-[10px] transition ${
                          activeThread?.id === thread.id
                            ? "bg-slate-950/10 text-slate-700 hover:bg-slate-950/20"
                            : "bg-white/10 text-white/80 hover:bg-white/20 hover:text-white"
                        }`}
                        aria-label={`Close ${thread.title}`}
                      >
                        x
                      </button>
                    </div>
                  ))}

                  <button
                    type="button"
                    onClick={createNewThread}
                    className="shrink-0 rounded-full bg-emerald-500 px-3 py-2 text-xs font-black text-white transition hover:bg-emerald-600"
                  >
                    + New
                  </button>
                </div>

                <div className="flex min-h-[calc(100svh-18rem)] flex-1 overflow-y-auto px-2 py-4 md:min-h-[calc(100svh-20rem)] md:px-4">
                  {activeThread?.messages.length ? (
                    <div className="flex min-h-full w-full flex-col justify-end gap-3">
                      {activeThread.messages.map((message) => (
                        <div
                          key={message.id}
                          className={`flex ${
                            message.role === "user" ? "justify-end" : "justify-start"
                          }`}
                        >
                          <div
                            className={`max-w-[86%] rounded-3xl px-4 py-3 text-sm leading-6 ${
                              message.role === "user"
                                ? "bg-white text-slate-950"
                                : "border border-white/10 bg-white/10 text-slate-100"
                            }`}
                          >
                            {message.text}
                          </div>
                        </div>
                      ))}
                    </div>
                  ) : (
                    <div className="grid min-h-full w-full place-items-center">
                      <div className="grid place-items-center gap-3">
                        <div className="grid h-16 w-16 place-items-center rounded-3xl bg-white text-lg font-black text-slate-950 shadow-2xl">
                          SF
                        </div>

                        <div className="relative max-w-[18rem] rounded-3xl border-2 border-white bg-white px-4 py-3 text-xs font-black leading-5 text-slate-950 shadow-xl">
                          {promptCoachTips[coachTipIndex]}
                          <span className="absolute -bottom-2 left-8 h-4 w-4 rotate-45 border-b-2 border-r-2 border-white bg-white" />
                        </div>
                      </div>
                    </div>
                  )}
                </div>

                <div className="shrink-0 border-t border-white/10 bg-slate-900/95 p-2 backdrop-blur md:p-3">
                  {composer}

                  <AIPortalToggle isOpen={isChatOpen} onToggle={toggleChatOpen} listingView={listingView} onListingViewChange={setListingView} showClear={Boolean(activeThread?.messages.length)} onClear={clearCurrentThread} />
                </div>
              </div>
            </SakaFrame>
          ) : (
            <SakaFrame className="mx-auto max-w-3xl">
              <div className="rounded-[1.72rem] bg-slate-950 p-2">
                {composer}
                <AIPortalToggle isOpen={isChatOpen} onToggle={toggleChatOpen} listingView={listingView} onListingViewChange={setListingView} showClear={Boolean(activeThread?.messages.length)} onClear={clearCurrentThread} />
              </div>
            </SakaFrame>
          )}
        </div>
      </section>

      <div
        aria-hidden="true"
        className={isChatOpen ? "h-[calc(100svh-4rem)] md:h-[calc(100svh-3.5rem)] lg:h-24" : "h-[8.6rem] sm:h-[8.95rem] md:h-36 lg:h-24"}
      />

      <section id="properties" className="relative z-0 mx-auto max-w-7xl scroll-mt-40 px-4 pb-16 pt-[6px] md:px-6 lg:pt-0">

        {visibleProperties.length > 0 ? (
          listingView === "tiles" ? (
            <div className="grid grid-cols-3 gap-[2px] sm:gap-[6px] lg:grid-cols-5 lg:gap-2">
              {visibleProperties.map((property) => (
                <PropertyPhotoTileCard key={String(property.id)} property={property} />
              ))}
            </div>
          ) : (
            <div className="grid gap-6">
              {visibleProperties.map((property) => {
                const id = getPropertyId(property);

                return (
                  <BasicPropertyCard
                    key={id}
                    property={property}
                    isLiked={likedIds.includes(id)}
                    isBookmarked={bookmarkedIds.includes(id)}
                    onToggleLike={toggleLike}
                    onToggleBookmark={toggleBookmark}
                    onShare={shareProperty}
                  />
                );
              })}
            </div>
          )
        ) : (
          <div className="rounded-3xl border border-slate-200 bg-white p-8 text-center shadow-sm dark:border-white/10 dark:bg-white/5">
            <h3 className="text-xl font-black text-slate-900 dark:text-white">
              No properties found
            </h3>
            <p className="mt-2 text-slate-600 dark:text-slate-400">
              Try a city, property type, feature, or a simpler search like â€œ2BHKâ€ or â€œlandâ€.
            </p>
          </div>
        )}
      </section>

      <span id="contact" className="block h-0 scroll-mt-28" />
    </main>
  );
}






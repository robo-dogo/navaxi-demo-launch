$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "rescue-demo-view-clean-with-card-defense-$stamp.txt"
$pageFile = Join-Path $root "app\demo-view\page.tsx"
$globalsFile = Join-Path $root "app\globals.css"

"RESCUE demo-view clean page with card self-defense" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target page: $pageFile" | Out-File $report -Append
"Target css: $globalsFile" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $pageFile)) {
  throw "Missing app\demo-view\page.tsx"
}

if (!(Test-Path $globalsFile)) {
  throw "Missing app\globals.css"
}

Copy-Item $pageFile "$pageFile.bak-clean-card-defense-$stamp" -Force
Copy-Item $globalsFile "$globalsFile.bak-clean-card-defense-$stamp" -Force

"BACKUP: $pageFile.bak-clean-card-defense-$stamp" | Out-File $report -Append
"BACKUP: $globalsFile.bak-clean-card-defense-$stamp" | Out-File $report -Append

$newPage = @'
"use client";

import { useEffect, useMemo, useRef, useState } from "react";
import { properties as starterProperties } from "@/data/properties";
import {
  fetchCentralDemoListings,
  type CentralDemoListing,
} from "@/lib/demoCentralStore";

type ViewMode = "grid" | "basic";
type PageMode = "browse" | "detail";

type DemoProperty = {
  id: string;
  title: string;
  location: string;
  city: string;
  price: string;
  type: string;
  image: string;
  images: string[];
  description: string;
  bedrooms: string;
  bathrooms: string;
  area: string;
  status: string;
  source: "starter" | "local" | "central";
  raw: unknown;
};

type ReturnState = {
  viewMode: ViewMode;
  scrollY: number;
  propertyId: string;
};

const RETURN_KEY = "navaxi.demoView.cleanReturn.v2";
const LOCAL_LISTINGS_KEY = "navaxi-demo-listings";
const LOCAL_SAVED_KEY = "navaxi-demo-saved-listings";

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

function firstValue(record: Record<string, unknown>, keys: string[]): string {
  for (const key of keys) {
    const value = safeText(record[key]);
    if (value) return value;
  }

  return "";
}

function firstImage(record: Record<string, unknown>): string {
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

  if (direct) return direct;

  const images = record.images;
  if (Array.isArray(images)) {
    const found = images.map(safeText).find(Boolean);
    if (found) return found;
  }

  const media = record.media;
  if (Array.isArray(media)) {
    const found = media
      .map((item) => {
        if (typeof item === "string") return item;
        return firstValue(asRecord(item), ["url", "src", "image", "image_url"]);
      })
      .find(Boolean);

    if (found) return found;
  }

  return "/property1.jpg";
}

function allImages(record: Record<string, unknown>, fallback: string): string[] {
  const collected: string[] = [fallback];

  const images = record.images;
  if (Array.isArray(images)) {
    for (const item of images) {
      const text = safeText(item);
      if (text) collected.push(text);
    }
  }

  const media = record.media;
  if (Array.isArray(media)) {
    for (const item of media) {
      const text =
        typeof item === "string"
          ? item
          : firstValue(asRecord(item), ["url", "src", "image", "image_url"]);

      if (text) collected.push(text);
    }
  }

  return Array.from(new Set(collected.filter(Boolean)));
}

function normalizeProperty(
  value: unknown,
  index: number,
  source: DemoProperty["source"]
): DemoProperty {
  const record = asRecord(value);
  const fallbackId = `${source}-${index + 1}`;
  const id = firstValue(record, ["id", "property_id", "listing_id", "slug"]) || fallbackId;
  const image = firstImage(record);

  const title =
    firstValue(record, ["title", "name", "property_title", "headline"]) ||
    `Demo Property ${index + 1}`;

  const city = firstValue(record, ["city", "town", "district"]) || "Goa";

  const location =
    firstValue(record, ["location", "area", "locality", "address", "preferred_location"]) ||
    city ||
    "Location not provided";

  const price =
    firstValue(record, ["price", "rent", "budget", "amount", "display_price"]) ||
    "Price on request";

  const type =
    firstValue(record, ["type", "property_type", "category", "listing_type"]) ||
    "Property";

  return {
    id: String(id),
    title,
    location,
    city,
    price,
    type,
    image,
    images: allImages(record, image),
    description:
      firstValue(record, ["description", "details", "notes", "summary", "requirement"]) ||
      "This is a demo listing. Human verification, richer media standards, consultant routing, and AI assistance can be layered after the clean browsing journey is stable.",
    bedrooms: firstValue(record, ["bedrooms", "beds", "bhk"]) || "Not specified",
    bathrooms: firstValue(record, ["bathrooms", "baths"]) || "Not specified",
    area: firstValue(record, ["area", "size", "sqft", "square_feet"]) || "Area not provided",
    status: firstValue(record, ["status", "availability"]) || "Demo visible",
    source,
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

function readLocalListings(): DemoProperty[] {
  try {
    const raw = window.localStorage.getItem(LOCAL_LISTINGS_KEY);
    if (!raw) return [];

    const parsed = JSON.parse(raw);
    if (!Array.isArray(parsed)) return [];

    return parsed.map((item, index) => normalizeProperty(item, index, "local"));
  } catch {
    return [];
  }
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

export default function DemoViewPage() {
  const [viewMode, setViewMode] = useState<ViewMode>("grid");
  const [pageMode, setPageMode] = useState<PageMode>("browse");
  const [selectedPropertyId, setSelectedPropertyId] = useState<string>("");
  const [localProperties, setLocalProperties] = useState<DemoProperty[]>([]);
  const [centralProperties, setCentralProperties] = useState<DemoProperty[]>([]);
  const [expandedBasicId, setExpandedBasicId] = useState<string | null>(null);
  const [likedIds, setLikedIds] = useState<Set<string>>(() => new Set());
  const [savedIds, setSavedIds] = useState<Set<string>>(() => new Set());
  const [status, setStatus] = useState("");

  const returnStateRef = useRef<ReturnState>({
    viewMode: "grid",
    scrollY: 0,
    propertyId: "",
  });

  const starter = useMemo(
    () =>
      (starterProperties as unknown[]).map((property, index) =>
        normalizeProperty(property, index, "starter")
      ),
    []
  );

  const listings = useMemo(
    () => uniqueProperties([...localProperties, ...centralProperties, ...starter]).slice(0, 60),
    [localProperties, centralProperties, starter]
  );

  const visibleListings = listings;

  const selectedProperty =
    listings.find((property) => property.id === selectedPropertyId) ||
    listings[0] ||
    starter[0];

  useEffect(() => {
    setLocalProperties(readLocalListings());

    try {
      const raw = window.localStorage.getItem(LOCAL_SAVED_KEY);
      const parsed = raw ? JSON.parse(raw) : [];
      if (Array.isArray(parsed)) {
        setSavedIds(new Set(parsed.map(String)));
      }
    } catch {
      // Demo-only saved state.
    }
  }, []);

  useEffect(() => {
    let active = true;

    fetchCentralDemoListings()
      .then((rows: CentralDemoListing[]) => {
        if (!active) return;

        setCentralProperties(
          (rows || []).map((row, index) =>
            normalizeProperty(row as unknown, index, "central")
          )
        );
      })
      .catch(() => {
        if (active) setCentralProperties([]);
      });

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
    setLikedIds((current) => {
      const next = new Set(current);
      if (next.has(id)) next.delete(id);
      else next.add(id);
      return next;
    });
  }

  function toggleSave(id: string) {
    setSavedIds((current) => {
      const next = new Set(current);
      if (next.has(id)) next.delete(id);
      else next.add(id);

      try {
        window.localStorage.setItem(LOCAL_SAVED_KEY, JSON.stringify(Array.from(next)));
      } catch {
        // Demo-only local save.
      }

      return next;
    });
  }

  function shareProperty(property: DemoProperty) {
    const text = `${property.title} - ${property.location} - ${property.price}\nOpen demo listing: ${window.location.origin}/demo-view`;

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

  function renderGridCard(property: DemoProperty) {
    return (
      <button
        key={property.id}
        type="button"
        data-demo-property-card="true"
        onClick={() => openProperty(property)}
        className="group relative aspect-[4/5] w-full overflow-hidden bg-slate-900 text-left shadow-sm ring-1 ring-slate-200 transition active:scale-[0.99]"
        aria-label={`Open ${property.title}`}
      >
        <img
          src={property.image}
          alt={property.title}
          className="h-full w-full object-cover transition duration-300 group-hover:scale-[1.03]"
        />
        <div className="absolute inset-0 bg-gradient-to-b from-slate-950/15 via-transparent to-slate-950/85" />

        <div className="absolute left-2 top-2 rounded-full bg-emerald-300 px-2.5 py-1 text-[10px] font-black uppercase tracking-[0.16em] text-slate-950 shadow">
          Verified
        </div>

        <div className="absolute inset-x-0 bottom-0 p-3 text-white">
          <p className="truncate text-sm font-black leading-tight">{property.title}</p>
          <p className="mt-1 truncate text-[11px] font-bold text-white/75">{property.location}</p>
          <p className="mt-1 text-xs font-black text-emerald-200">{property.price}</p>
        </div>
      </button>
    );
  }

  function renderGridView() {
    return (
      <section className="min-h-screen bg-[#f8fafc] pb-32">
        <div className="px-3 pb-3 pt-2">
          <div className="rounded-[1.5rem] bg-white px-4 py-3 shadow-sm ring-1 ring-slate-200">
            <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
              Browse Grid
            </p>
            <div className="mt-1 flex items-end justify-between gap-3">
              <h1 className="text-xl font-black tracking-tight text-slate-950">
                {visibleListings.length} visible listings
              </h1>
              <p className="text-[11px] font-black uppercase tracking-[0.16em] text-slate-400">
                Photo Grid
              </p>
            </div>
          </div>
        </div>

        <div className="grid grid-cols-2 gap-1 px-1 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5">
          {visibleListings.map(renderGridCard)}
        </div>
      </section>
    );
  }

  function renderBasicCard(property: DemoProperty) {
    const liked = likedIds.has(property.id);
    const saved = savedIds.has(property.id);
    const expanded = expandedBasicId === property.id;

    return (
      <article
        key={property.id}
        data-demo-basic-card="true"
        className="min-h-[calc(100svh-8.5rem)] bg-white text-slate-950 ring-1 ring-slate-200"
      >
        <button
          type="button"
          onClick={() => openProperty(property)}
          className="block w-full bg-slate-950 text-left"
          aria-label={`Open ${property.title}`}
        >
          <div className="relative h-[58svh] min-h-[22rem] overflow-hidden bg-slate-900">
            <img
              src={property.image}
              alt={property.title}
              className="h-full w-full object-cover"
            />
            <div className="absolute inset-0 bg-gradient-to-b from-slate-950/10 via-transparent to-slate-950/75" />
            <div className="absolute bottom-3 left-3 right-3 text-white">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-300">
                Verified demo listing
              </p>
              <h2 className="mt-1 text-xl font-black leading-tight">{property.title}</h2>
              <p className="mt-1 text-sm font-bold text-white/75">{property.location}</p>
            </div>
          </div>
        </button>

        <div className="bg-white px-3 pb-5 pt-3">
          <div className="flex items-center justify-between gap-2">
            <div className="flex gap-2">
              <button
                type="button"
                onClick={() => toggleLike(property.id)}
                className={`rounded-full px-3 py-2 text-[11px] font-black ring-1 transition active:scale-95 ${
                  liked
                    ? "bg-rose-500 text-white ring-rose-400"
                    : "bg-slate-950 text-white ring-slate-950"
                }`}
              >
                Like
              </button>

              <button
                type="button"
                onClick={() => shareProperty(property)}
                className="rounded-full bg-slate-950 px-3 py-2 text-[11px] font-black text-white ring-1 ring-slate-950 transition active:scale-95"
              >
                Share
              </button>

              <button
                type="button"
                onClick={() => toggleSave(property.id)}
                className={`rounded-full px-3 py-2 text-[11px] font-black ring-1 transition active:scale-95 ${
                  saved
                    ? "bg-emerald-400 text-slate-950 ring-emerald-300"
                    : "bg-slate-950 text-white ring-slate-950"
                }`}
              >
                Save
              </button>
            </div>

            <button
              type="button"
              onClick={() => openProperty(property)}
              className="rounded-full bg-emerald-300 px-3 py-2 text-[11px] font-black text-slate-950 ring-1 ring-emerald-200 transition active:scale-95"
            >
              Open
            </button>
          </div>

          <div className="mt-3">
            <h2 className="text-lg font-black leading-tight tracking-tight">{property.title}</h2>
            <p className="mt-1 text-sm font-bold text-slate-500">{property.location}</p>
            <p className="mt-1 text-base font-black text-slate-950">{property.price}</p>
          </div>

          <button
            type="button"
            onClick={() => setExpandedBasicId(expanded ? null : property.id)}
            className="mt-3 w-full rounded-2xl bg-slate-100 px-4 py-3 text-left text-xs font-black uppercase tracking-[0.16em] text-slate-700 ring-1 ring-slate-200"
          >
            {expanded ? "Hide Property Details" : "Show Property Details"}
          </button>

          {expanded ? (
            <div className="mt-3 grid grid-cols-2 gap-2">
              {detailRows(property).slice(0, 6).map(([label, value]) => (
                <div key={label} className="rounded-2xl bg-slate-50 p-3 ring-1 ring-slate-200">
                  <p className="text-[10px] font-black uppercase tracking-[0.18em] text-slate-400">
                    {label}
                  </p>
                  <p className="mt-1 text-sm font-black text-slate-950">{value}</p>
                </div>
              ))}
            </div>
          ) : null}
        </div>
      </article>
    );
  }

  function renderBasicView() {
    return (
      <section className="min-h-screen bg-[#f8fafc] pb-32">
        <div className="px-3 pb-3 pt-2">
          <div className="rounded-[1.5rem] bg-white px-4 py-3 shadow-sm ring-1 ring-slate-200">
            <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
              Basic View
            </p>
            <div className="mt-1 flex items-end justify-between gap-3">
              <h1 className="text-xl font-black tracking-tight text-slate-950">
                Social-style listing feed
              </h1>
              <p className="text-[11px] font-black uppercase tracking-[0.16em] text-slate-400">
                {visibleListings.length} listings
              </p>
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

    if (!property) return null;

    const liked = likedIds.has(property.id);
    const saved = savedIds.has(property.id);

    return (
      <section
        data-demo-detail-card="true"
        className="min-h-screen bg-white pb-32 text-slate-950"
      >
        <div className="sticky top-[4.25rem] z-40 border-b border-slate-200 bg-white/95 px-3 py-2 backdrop-blur">
          <button
            type="button"
            onClick={returnToListings}
            className="rounded-full bg-slate-950 px-4 py-3 text-xs font-black uppercase tracking-[0.16em] text-white shadow-lg active:scale-95"
          >
            {"<- Back to Listings"}
          </button>
        </div>

        <section className="relative h-[58svh] min-h-[24rem] bg-slate-950">
          <img src={property.image} alt={property.title} className="h-full w-full object-cover" />
          <div className="absolute inset-0 bg-gradient-to-b from-slate-950/25 via-transparent to-slate-950/85" />
          <div className="absolute bottom-0 left-0 right-0 p-4 text-white">
            <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-300">
              Verified demo listing
            </p>
            <h1 className="mt-2 text-2xl font-black leading-tight tracking-tight">
              {property.title}
            </h1>
            <p className="mt-1 text-sm font-semibold text-white/75">{property.location}</p>
            <p className="mt-2 text-xl font-black text-white">{property.price}</p>
          </div>
        </section>

        <section className="px-3 pb-6 pt-3">
          <div className="flex flex-nowrap gap-2 overflow-x-auto pb-2">
            <button
              type="button"
              onClick={() => toggleLike(property.id)}
              className={`shrink-0 rounded-full px-4 py-2.5 text-xs font-black ring-1 active:scale-95 ${
                liked
                  ? "bg-rose-500 text-white ring-rose-400"
                  : "bg-slate-950 text-white ring-slate-950"
              }`}
            >
              Like
            </button>

            <button
              type="button"
              onClick={() => shareProperty(property)}
              className="shrink-0 rounded-full bg-slate-950 px-4 py-2.5 text-xs font-black text-white ring-1 ring-slate-950 active:scale-95"
            >
              Share
            </button>

            <button
              type="button"
              onClick={() => toggleSave(property.id)}
              className={`shrink-0 rounded-full px-4 py-2.5 text-xs font-black ring-1 active:scale-95 ${
                saved
                  ? "bg-emerald-400 text-slate-950 ring-emerald-300"
                  : "bg-slate-950 text-white ring-slate-950"
              }`}
            >
              Save
            </button>
          </div>

          {status ? (
            <p className="mt-2 rounded-2xl bg-emerald-50 px-3 py-2 text-xs font-black text-emerald-700 ring-1 ring-emerald-100">
              {status}
            </p>
          ) : null}

          <article className="mt-3 rounded-[1.4rem] bg-slate-50 p-4 ring-1 ring-slate-200">
            <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-600">
              Description
            </p>
            <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
              {property.description}
            </p>
          </article>

          <article className="mt-3 rounded-[1.4rem] bg-slate-50 p-4 ring-1 ring-slate-200">
            <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-600">
              Details
            </p>
            <div className="mt-3 grid grid-cols-2 gap-2">
              {detailRows(property).map(([label, value]) => (
                <div key={label} className="rounded-2xl bg-white p-3 ring-1 ring-slate-200">
                  <p className="text-[10px] font-black uppercase tracking-[0.18em] text-slate-400">
                    {label}
                  </p>
                  <p className="mt-1 text-sm font-black text-slate-950">{value}</p>
                </div>
              ))}
            </div>
          </article>
        </section>
      </section>
    );
  }

  return (
    <main className="navaxi-demo-view-clean-root navaxi-demo-view-free-content navaxi-demo-view-free-page min-h-screen bg-[#f8fafc] text-slate-950">
      <section
        className={`mx-auto min-h-screen max-w-7xl ${
          pageMode === "detail" ? "pb-28 pt-[4.25rem]" : "pb-28 pt-[4.35rem]"
        }`}
      >
        {pageMode === "detail"
          ? renderDetail()
          : viewMode === "basic"
            ? renderBasicView()
            : renderGridView()}
      </section>
    </main>
  );
}
'@

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($pageFile, $newPage, $utf8NoBom)

"REWRITTEN: app\demo-view\page.tsx with clean page and mutation self-defense." | Out-File $report -Append

$css = Get-Content -Raw -Path $globalsFile

$cssBlock = @'

/* =========================================================
   Navaxi Demo View Clean Card Defense
   Protects /demo-view property cards from old shell-preview
   mutation styles: opacity, grayscale, pointer-events:none.
   ========================================================= */
body.navaxi-demo-view-route .navaxi-demo-view-clean-root [data-demo-property-card],
body.navaxi-demo-view-route .navaxi-demo-view-clean-root [data-demo-basic-card],
body.navaxi-demo-view-route .navaxi-demo-view-clean-root [data-demo-detail-card],
body.navaxi-demo-view-route .navaxi-demo-view-clean-root button[aria-label^="Open"],
body.navaxi-demo-view-route .navaxi-demo-view-clean-root article {
  opacity: 1 !important;
  filter: none !important;
  pointer-events: auto !important;
}

body.navaxi-demo-view-route .navaxi-demo-view-clean-root [data-demo-property-card] *,
body.navaxi-demo-view-route .navaxi-demo-view-clean-root [data-demo-basic-card] *,
body.navaxi-demo-view-route .navaxi-demo-view-clean-root [data-demo-detail-card] *,
body.navaxi-demo-view-route .navaxi-demo-view-clean-root button[aria-label^="Open"] *,
body.navaxi-demo-view-route .navaxi-demo-view-clean-root article * {
  pointer-events: auto !important;
}

body.navaxi-demo-view-route .navaxi-demo-view-clean-root [style*="pointer-events: none"],
body.navaxi-demo-view-route .navaxi-demo-view-clean-root [style*="grayscale"],
body.navaxi-demo-view-route .navaxi-demo-view-clean-root [style*="opacity: 0.28"] {
  opacity: 1 !important;
  filter: none !important;
  pointer-events: auto !important;
}
'@

if ($css -notmatch "Navaxi Demo View Clean Card Defense") {
  Add-Content -Path $globalsFile -Value $cssBlock -Encoding UTF8
  "PATCHED: added globals.css clean card defense." | Out-File $report -Append
} else {
  "SKIPPED: clean card defense CSS already exists." | Out-File $report -Append
}

"" | Out-File $report -Append
"Post-check page:" | Out-File $report -Append
Select-String -Path $pageFile -Pattern 'DemoWorkspaceNav|Shellpage canvas|AI shell mode active|shellpage-chatbot-screen|unlockDemoCards|MutationObserver|data-demo-property-card|data-demo-basic-card|navaxi-demo-view-clean-root|pointer-events: none|opacity: 0.28|grayscale' -Context 2,4 |
  Out-File $report -Append

"" | Out-File $report -Append
"Post-check css:" | Out-File $report -Append
Select-String -Path $globalsFile -Pattern 'Navaxi Demo View Clean Card Defense|data-demo-property-card|pointer-events: auto|opacity: 1|filter: none' -Context 1,3 |
  Out-File $report -Append

Write-Host ""
Write-Host "Clean demo-view rescue with card defense complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-clean-card-defense.txt"
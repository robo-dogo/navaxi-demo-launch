$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\app\saved\page.tsx"
$componentFile = "$project\components\PublicAIShell.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (!(Test-Path $file)) {
  Write-Host "Saved page not found:"
  Write-Host $file
  exit 1
}

if (!(Test-Path $componentFile)) {
  Write-Host "PublicAIShell component not found. Stop and tell ChatGPT."
  Write-Host $componentFile
  exit 1
}

Copy-Item $file "$backupDir\saved-page.before-shell-$timestamp.tsx" -Force

$content = @'
"use client";

import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import PublicAIShell from "@/components/PublicAIShell";
import { properties as starterProperties } from "@/data/properties";

type Property = {
  id: string | number;
  title?: string;
  location?: string;
  city?: string;
  price?: string | number;
  type?: string;
  bedrooms?: string | number;
  bathrooms?: string | number;
  area?: string | number;
  status?: string;
  image?: string;
  isVerified?: boolean;
  description?: string;
  [key: string]: unknown;
};

const SAVED_PROPERTIES_KEY = "stayfinder_saved_properties";
const SAVED_FAVORITES_KEY = "stayfinder_favorite_property_ids";

function safeText(value: unknown): string {
  if (value === null || value === undefined) return "";
  if (typeof value === "boolean") return value ? "Yes" : "No";
  return String(value);
}

function displayText(value: unknown): string {
  return safeText(value)
    .replace(/â‚¹/g, "\u20B9")
    .replace(/Ã¢â€šÂ¹/g, "\u20B9")
    .replace(/â†’/g, "\u2192")
    .replace(/Ã¢â€ â€™/g, "\u2192")
    .replace(/âœ…/g, "Verified")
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

function readArrayFromStorage<T>(key: string): T[] {
  try {
    const raw = window.localStorage.getItem(key);
    const parsed = raw ? JSON.parse(raw) : [];

    return Array.isArray(parsed) ? parsed : [];
  } catch {
    return [];
  }
}

function mergeProperties(starter: Property[], local: Property[]) {
  const seen = new Set<string>();

  return [...local, ...starter].filter((property) => {
    const id = getPropertyId(property);

    if (!id || seen.has(id)) return false;

    seen.add(id);
    return true;
  });
}

function SavedPropertyTile({ property }: { property: Property }) {
  return (
    <Link
      href={`/property/${property.id}`}
      className="group relative aspect-square overflow-hidden bg-slate-200 focus:outline-none"
      title={displayText(property.title) || "Property"}
    >
      <img
        src={normalizeImageSrc(safeText(property.image))}
        alt={displayText(property.title) || "Property image"}
        className="h-full w-full object-cover transition duration-300 group-hover:scale-105 group-focus:scale-105 group-active:scale-105"
      />

      <div className="absolute inset-0 bg-gradient-to-t from-slate-950/60 via-transparent to-slate-950/15" />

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
      </div>
    </Link>
  );
}

export default function SavedPage() {
  const [favoriteIds, setFavoriteIds] = useState<string[]>([]);
  const [localProperties, setLocalProperties] = useState<Property[]>([]);
  const [mounted, setMounted] = useState(false);

  useEffect(() => {
    function loadSavedData() {
      const currentFavoriteIds = readArrayFromStorage<string>(SAVED_FAVORITES_KEY).map(String);
      const oldFavoriteIds = readArrayFromStorage<string>("favorites").map(String);
      const combinedFavoriteIds = Array.from(new Set([...currentFavoriteIds, ...oldFavoriteIds]));

      setFavoriteIds(combinedFavoriteIds);
      setLocalProperties(readArrayFromStorage<Property>(SAVED_PROPERTIES_KEY));
      setMounted(true);
    }

    loadSavedData();

    window.addEventListener("favoritesUpdated", loadSavedData);

    return () => window.removeEventListener("favoritesUpdated", loadSavedData);
  }, []);

  const allProperties = useMemo(() => {
    return mergeProperties(starterProperties as unknown as Property[], localProperties);
  }, [localProperties]);

  const savedProperties = useMemo(() => {
    return allProperties.filter((property) => favoriteIds.includes(getPropertyId(property)));
  }, [allProperties, favoriteIds]);

  return (
    <>
      <PublicAIShell
        placeholder="Ask about your saved properties, comparisons, visits, or next steps..."
        compactLabel="SF"
      />

      <main className="min-h-screen bg-[#f8fafc] px-4 pb-44 pt-44 text-slate-950 dark:bg-slate-950 dark:text-white md:px-6 md:pt-48 lg:pb-44 lg:pt-28">
        <section className="mx-auto max-w-7xl">
          <div className="mb-5 rounded-[2rem] bg-white/75 p-5 shadow-sm ring-1 ring-slate-200/70 backdrop-blur dark:bg-white/5 dark:ring-white/10">
            <p className="text-xs font-black uppercase tracking-[0.2em] text-emerald-700 dark:text-emerald-300">
              StayFinder memory
            </p>

            <h1 className="mt-2 text-3xl font-black tracking-tight text-slate-950 dark:text-white md:text-4xl">
              Saved Properties
            </h1>

            <p className="mt-2 max-w-2xl text-sm font-semibold text-slate-600 dark:text-slate-300">
              Properties you saved from the feed or property detail pages appear here.
            </p>
          </div>

          {!mounted ? (
            <div className="rounded-3xl bg-white p-8 text-center shadow-sm ring-1 ring-slate-200/70 dark:bg-white/5 dark:ring-white/10">
              <p className="font-bold text-slate-600 dark:text-slate-300">
                Loading saved properties...
              </p>
            </div>
          ) : savedProperties.length === 0 ? (
            <div className="rounded-[2rem] bg-white p-8 text-center shadow-sm ring-1 ring-slate-200/70 dark:bg-white/5 dark:ring-white/10">
              <h3 className="text-xl font-black text-slate-950 dark:text-white">
                No saved properties yet
              </h3>

              <p className="mx-auto mt-2 max-w-xl text-sm font-semibold text-slate-600 dark:text-slate-300">
                Save properties from the visual feed or property pages to build your shortlist.
              </p>

              <Link
                href="/#properties"
                className="mt-5 inline-flex rounded-full bg-slate-950 px-5 py-3 text-sm font-black text-white transition hover:bg-slate-800 dark:bg-white dark:text-slate-950"
              >
                Browse properties
              </Link>
            </div>
          ) : (
            <div className="grid grid-cols-3 gap-[2px] sm:gap-[6px] lg:grid-cols-5 lg:gap-2">
              {savedProperties.map((property) => (
                <SavedPropertyTile key={getPropertyId(property)} property={property} />
              ))}
            </div>
          )}
        </section>
      </main>
    </>
  );
}
'@

Set-Content -Path $file -Value $content -Encoding UTF8

Write-Host ""
Write-Host "Shell propagated to /saved."
Write-Host "Updated:"
Write-Host $file
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir
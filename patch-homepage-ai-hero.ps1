$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\app\page.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (Test-Path $file) {
  Copy-Item $file "$backupDir\page.before-ai-hero-$timestamp.tsx" -Force
}

$content = @'
"use client";

import Link from "next/link";
import { FormEvent, useEffect, useMemo, useState } from "react";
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
  [key: string]: unknown;
};

const SAVED_PROPERTIES_KEY = "stayfinder_saved_properties";

const searchModes = [
  "Rent",
  "Buy",
  "PG",
  "Hotel",
  "B&B",
  "Services",
  "AI Search",
] as const;

type SearchMode = (typeof searchModes)[number];

const suggestionChips = [
  "2BHK in Panaji",
  "PG with Wi-Fi",
  "office space in Vasco",
  "land in Mapusa",
  "pet friendly flat",
  "list my property",
];

const categoryAnchors = [
  {
    label: "Properties",
    href: "#properties",
    note: "Verified homes, flats, villas, land, and offices",
  },
  {
    label: "Hotels",
    href: "#hotels",
    note: "Hotel discovery shell for future StayFinder travel routing",
  },
  {
    label: "B&B",
    href: "#bnb",
    note: "Short-stay and bed-and-breakfast style inventory",
  },
  {
    label: "Hostel/PG",
    href: "#pg",
    note: "Shared living, student stays, and working professional PGs",
  },
];

function safeText(value: unknown): string {
  if (value === null || value === undefined) return "";
  if (typeof value === "boolean") return value ? "Yes" : "No";
  return String(value);
}

function displayText(value: unknown): string {
  return safeText(value)
    .replace(/â‚¹/g, "\u20B9")
    .replace(/â†’/g, "\u2192")
    .replace(/âœ…/g, "Verified");
}

function normalizeImageSrc(image?: string): string {
  if (!image) return "/property1.jpg";
  if (image.startsWith("/")) return image;
  return `/${image}`;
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

function propertyMatchesMode(property: Property, mode: SearchMode): boolean {
  const text = propertySearchText(property);
  const purpose = safeText(property.purpose).toLowerCase();
  const type = safeText(property.type).toLowerCase();

  if (mode === "Rent") return !purpose || purpose.includes("rent") || purpose.includes("lease");
  if (mode === "Buy") return purpose.includes("sale") || text.includes("sell") || text.includes("plot");
  if (mode === "PG") return type.includes("pg") || type.includes("hostel") || type.includes("room");
  if (mode === "Hotel") return type.includes("hotel") || text.includes("short stay");
  if (mode === "B&B") return type.includes("b&b") || type.includes("bed and breakfast");
  if (mode === "Services") return true;

  return true;
}

function PropertyCard({ property }: { property: Property }) {
  return (
    <Link
      href={`/property/${property.id}`}
      className="group overflow-hidden rounded-3xl border border-slate-200 bg-white shadow-sm transition hover:-translate-y-1 hover:shadow-xl dark:border-white/10 dark:bg-slate-950"
    >
      <div className="relative h-64 overflow-hidden bg-slate-100">
        <img
          src={normalizeImageSrc(property.image)}
          alt={displayText(property.title) || "Property image"}
          className="h-full w-full object-cover transition duration-500 group-hover:scale-105"
        />

        <div className="absolute inset-x-0 bottom-0 bg-gradient-to-t from-slate-950/85 via-slate-950/35 to-transparent p-4 text-white">
          <div className="flex items-end justify-between gap-3">
            <div>
              <p className="text-xs font-bold uppercase tracking-[0.2em] text-white/70">
                {displayText(property.type) || "Property"}
              </p>

              <h3 className="mt-1 line-clamp-1 text-lg font-black">
                {displayText(property.title) || "Untitled Property"}
              </h3>

              <p className="mt-1 line-clamp-1 text-sm text-white/80">
                {[property.location, property.city].map(displayText).filter(Boolean).join(", ") ||
                  "Location not added"}
              </p>
            </div>

            <p className="shrink-0 rounded-full bg-white px-3 py-2 text-sm font-black text-slate-950">
              {displayText(property.price) || "Ask"}
            </p>
          </div>
        </div>

        {property.isVerified && (
          <span className="absolute left-4 top-4 rounded-full bg-white/90 px-3 py-1 text-xs font-black text-slate-950 shadow-sm backdrop-blur">
            Verified
          </span>
        )}
      </div>

      <div className="space-y-4 p-4">
        <div className="flex flex-wrap gap-2 text-xs text-slate-700 dark:text-slate-300">
          {property.bedrooms && (
            <span className="rounded-full bg-slate-100 px-3 py-1 dark:bg-white/10">
              Beds: {displayText(property.bedrooms)}
            </span>
          )}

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
          <p className="line-clamp-1 text-sm text-slate-600 dark:text-slate-400">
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

export default function HomePage() {
  const [savedProperties, setSavedProperties] = useState<Property[]>([]);
  const [query, setQuery] = useState("");
  const [activeQuery, setActiveQuery] = useState("");
  const [activeMode, setActiveMode] = useState<SearchMode>("AI Search");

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
  }, []);

  const allProperties = useMemo<Property[]>(() => {
    return [...(properties as unknown as Property[]), ...savedProperties];
  }, [savedProperties]);

  const listingIntent = isListingIntent(activeQuery);

  const visibleProperties = useMemo(() => {
    if (listingIntent) return allProperties;

    return allProperties.filter((property) => {
      return propertyMatchesMode(property, activeMode) && propertyMatchesQuery(property, activeQuery);
    });
  }, [allProperties, activeMode, activeQuery, listingIntent]);

  const assistantReply = useMemo(() => {
    if (!activeQuery.trim()) {
      return "Ask naturally. I can search by city, budget, property type, lifestyle needs, nearby places, and listing intent.";
    }

    if (listingIntent) {
      return "I detected listing intent. I can route you to the property creation flow and later help standardize the listing data.";
    }

    if (visibleProperties.length === 0) {
      return "I could not find a clean match yet. Try a simpler phrase, a city name, or a property type like 2BHK, PG, land, flat, or office.";
    }

    return `I found ${visibleProperties.length} matching result${
      visibleProperties.length === 1 ? "" : "s"
    }. The results are arranged below the prompt bar.`;
  }, [activeQuery, listingIntent, visibleProperties.length]);

  function handleSearch(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setActiveQuery(query.trim());
  }

  function handleChipClick(chip: string) {
    setQuery(chip);
    setActiveQuery(chip);
  }

  function clearSearch() {
    setQuery("");
    setActiveQuery("");
    setActiveMode("AI Search");
  }

  return (
    <main className="min-h-screen bg-slate-50 pb-28 text-slate-950 dark:bg-slate-950 dark:text-white md:pb-0">
      <section id="home" className="mx-auto max-w-7xl px-4 pb-10 pt-10 md:px-6 md:pb-14">
        <div className="relative overflow-hidden rounded-[2rem] border border-white/20 bg-slate-950 px-4 py-8 text-white shadow-2xl md:px-10 md:py-12">
          <div className="absolute inset-0 bg-[radial-gradient(circle_at_top_left,rgba(16,185,129,0.28),transparent_35%),radial-gradient(circle_at_bottom_right,rgba(59,130,246,0.22),transparent_30%)]" />
          <div className="absolute -right-20 -top-20 h-72 w-72 rounded-full bg-emerald-400/10 blur-3xl" />
          <div className="absolute -bottom-24 left-20 h-72 w-72 rounded-full bg-blue-500/10 blur-3xl" />

          <div className="relative grid gap-8 lg:grid-cols-[1fr_0.9fr] lg:items-end">
            <div>
              <div className="mb-5 inline-flex items-center gap-2 rounded-full border border-white/15 bg-white/10 px-3 py-2 text-xs font-bold uppercase tracking-[0.2em] text-emerald-100 backdrop-blur">
                <span className="h-2 w-2 rounded-full bg-emerald-300 shadow-[0_0_16px_rgba(110,231,183,0.9)]" />
                StayFinder AI workspace
              </div>

              <h1 className="max-w-3xl text-4xl font-black tracking-tight md:text-6xl">
                Search like chat. Browse like a visual marketplace.
              </h1>

              <p className="mt-5 max-w-2xl text-base leading-7 text-slate-200 md:text-lg">
                Ask for flats, rentals, land, offices, PG stays, hotels, B&Bs, or owner-listed
                spaces. StayFinder turns messy property needs into cleaner discovery.
              </p>

              <div className="mt-6 grid gap-3 sm:grid-cols-2 lg:max-w-2xl">
                {categoryAnchors.map((item) => (
                  <a
                    key={item.href}
                    href={item.href}
                    className="rounded-3xl border border-white/10 bg-white/10 p-4 backdrop-blur transition hover:bg-white/15"
                  >
                    <p className="font-black">{item.label}</p>
                    <p className="mt-1 text-sm leading-5 text-slate-300">{item.note}</p>
                  </a>
                ))}
              </div>
            </div>

            <div className="rounded-[1.75rem] border border-white/15 bg-white/10 p-3 shadow-2xl backdrop-blur-xl">
              <div className="rounded-[1.35rem] bg-slate-950/75 p-4 ring-1 ring-white/10">
                <div className="mb-4 space-y-3">
                  {activeQuery ? (
                    <>
                      <div className="ml-auto max-w-[85%] rounded-3xl bg-white px-4 py-3 text-sm font-semibold text-slate-950">
                        {activeQuery}
                      </div>

                      <div className="max-w-[92%] rounded-3xl border border-white/10 bg-white/10 px-4 py-3 text-sm leading-6 text-slate-100">
                        {assistantReply}
                      </div>
                    </>
                  ) : (
                    <div className="rounded-3xl border border-white/10 bg-white/10 px-4 py-4 text-sm leading-6 text-slate-200">
                      Tell me what you need. Example: “2BHK near a school in Panaji under 30k
                      with parking.”
                    </div>
                  )}
                </div>

                <form onSubmit={handleSearch} className="rounded-3xl bg-white p-2 text-slate-950 shadow-xl">
                  <div className="flex flex-wrap gap-2 border-b border-slate-100 pb-2">
                    {searchModes.map((mode) => (
                      <button
                        key={mode}
                        type="button"
                        onClick={() => setActiveMode(mode)}
                        className={`rounded-full px-3 py-2 text-xs font-black transition ${
                          activeMode === mode
                            ? "bg-slate-950 text-white"
                            : "bg-slate-100 text-slate-700 hover:bg-slate-200"
                        }`}
                      >
                        {mode}
                      </button>
                    ))}
                  </div>

                  <div className="mt-2 flex items-end gap-2">
                    <label className="grid h-11 w-11 shrink-0 cursor-pointer place-items-center rounded-2xl bg-slate-100 text-lg font-black text-slate-700 transition hover:bg-slate-200">
                      +
                      <input type="file" className="hidden" aria-label="Attach property file" />
                    </label>

                    <textarea
                      value={query}
                      onChange={(event) => setQuery(event.target.value)}
                      placeholder="Ask StayFinder..."
                      rows={2}
                      className="min-h-11 flex-1 resize-none rounded-2xl border border-slate-100 px-4 py-3 text-sm text-slate-950 outline-none transition focus:border-emerald-400"
                    />

                    {activeQuery && (
                      <button
                        type="button"
                        onClick={clearSearch}
                        className="hidden rounded-2xl border border-slate-200 px-4 py-3 text-sm font-black text-slate-700 transition hover:bg-slate-100 sm:inline-flex"
                      >
                        Clear
                      </button>
                    )}

                    <button
                      type="submit"
                      className="grid h-11 min-w-11 place-items-center rounded-2xl bg-emerald-600 px-4 text-sm font-black text-white transition hover:bg-emerald-700"
                    >
                      Send
                    </button>
                  </div>

                  <div className="mt-2 h-1 overflow-hidden rounded-full bg-slate-100">
                    <div
                      className="h-full w-full animate-pulse"
                      style={{
                        background:
                          "linear-gradient(90deg,#ef4444,#f97316,#eab308,#22c55e,#06b6d4,#3b82f6,#8b5cf6,#ec4899)",
                      }}
                    />
                  </div>
                </form>

                <div className="mt-3 flex flex-wrap items-center gap-2">
                  <span className="text-xs font-bold uppercase tracking-[0.18em] text-slate-400">
                    Try
                  </span>

                  {suggestionChips.map((chip) => (
                    <button
                      key={chip}
                      type="button"
                      onClick={() => handleChipClick(chip)}
                      className="rounded-full bg-white/10 px-3 py-2 text-xs font-semibold text-white ring-1 ring-white/10 transition hover:bg-white/20"
                    >
                      {chip}
                    </button>
                  ))}
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>

      {activeQuery && (
        <section className="mx-auto max-w-7xl px-4 pb-8 md:px-6">
          <div className="rounded-3xl border border-slate-200 bg-white p-4 shadow-sm dark:border-white/10 dark:bg-white/5">
            <p className="text-sm font-semibold text-slate-700 dark:text-slate-200">
              Mode: <span className="font-black text-slate-950 dark:text-white">{activeMode}</span>
              {" · "}
              {listingIntent
                ? "Listing flow detected."
                : visibleProperties.length > 0
                  ? `Showing ${visibleProperties.length} result${
                      visibleProperties.length === 1 ? "" : "s"
                    } for "${activeQuery}".`
                  : `No properties found for "${activeQuery}".`}
            </p>
          </div>
        </section>
      )}

      {listingIntent && (
        <section className="mx-auto max-w-7xl px-4 pb-10 md:px-6">
          <div className="rounded-3xl border border-emerald-200 bg-emerald-50 p-6 shadow-sm dark:border-emerald-300/20 dark:bg-emerald-400/10">
            <h2 className="text-2xl font-black text-slate-900 dark:text-white">
              Create your property listing
            </h2>

            <p className="mt-2 max-w-2xl text-slate-700 dark:text-slate-300">
              Add your property details, save the listing, and it will appear on the homepage.
            </p>

            <Link
              href="/list-property"
              className="mt-5 inline-flex rounded-2xl bg-emerald-600 px-5 py-3 font-black text-white transition hover:bg-emerald-700"
            >
              Go to List Property {"\u2192"}
            </Link>
          </div>
        </section>
      )}

      <section id="properties" className="mx-auto max-w-7xl scroll-mt-28 px-4 pb-16 md:px-6">
        <div className="mb-6 flex flex-col justify-between gap-3 md:flex-row md:items-end">
          <div>
            <p className="text-sm font-black uppercase tracking-[0.2em] text-emerald-700 dark:text-emerald-300">
              Visual discovery
            </p>
            <h2 className="mt-2 text-3xl font-black text-slate-900 dark:text-white">
              Available Properties
            </h2>
            <p className="mt-2 text-slate-600 dark:text-slate-400">
              Browse starter listings and newly created local prototype listings.
            </p>
          </div>

          <Link
            href="/list-property"
            className="inline-flex w-fit rounded-2xl bg-emerald-600 px-5 py-3 font-black text-white transition hover:bg-emerald-700"
          >
            + List Property
          </Link>
        </div>

        {visibleProperties.length > 0 ? (
          <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
            {visibleProperties.map((property) => (
              <PropertyCard key={String(property.id)} property={property} />
            ))}
          </div>
        ) : (
          <div className="rounded-3xl border border-slate-200 bg-white p-8 text-center shadow-sm dark:border-white/10 dark:bg-white/5">
            <h3 className="text-xl font-black text-slate-900 dark:text-white">No properties found</h3>
            <p className="mt-2 text-slate-600 dark:text-slate-400">
              Try a city, property type, feature, or a simpler search like “2BHK” or “land”.
            </p>
          </div>
        )}
      </section>

      <section className="mx-auto grid max-w-7xl gap-4 px-4 pb-16 md:grid-cols-3 md:px-6">
        <div
          id="hotels"
          className="scroll-mt-28 rounded-3xl border border-slate-200 bg-white p-6 shadow-sm dark:border-white/10 dark:bg-white/5"
        >
          <p className="text-sm font-black uppercase tracking-[0.2em] text-slate-500">Hotels</p>
          <h2 className="mt-3 text-2xl font-black text-slate-900 dark:text-white">
            Hotel routing shell
          </h2>
          <p className="mt-3 text-sm leading-6 text-slate-600 dark:text-slate-400">
            Future hotel discovery can route to StayFinder services or partner inventory without
            disturbing the real-estate core.
          </p>
        </div>

        <div
          id="bnb"
          className="scroll-mt-28 rounded-3xl border border-slate-200 bg-white p-6 shadow-sm dark:border-white/10 dark:bg-white/5"
        >
          <p className="text-sm font-black uppercase tracking-[0.2em] text-slate-500">B&B</p>
          <h2 className="mt-3 text-2xl font-black text-slate-900 dark:text-white">
            Short-stay discovery
          </h2>
          <p className="mt-3 text-sm leading-6 text-slate-600 dark:text-slate-400">
            Bed-and-breakfast style sections can become visual rows once matching inventory exists.
          </p>
        </div>

        <div
          id="pg"
          className="scroll-mt-28 rounded-3xl border border-slate-200 bg-white p-6 shadow-sm dark:border-white/10 dark:bg-white/5"
        >
          <p className="text-sm font-black uppercase tracking-[0.2em] text-slate-500">Hostel/PG</p>
          <h2 className="mt-3 text-2xl font-black text-slate-900 dark:text-white">
            Shared living layer
          </h2>
          <p className="mt-3 text-sm leading-6 text-slate-600 dark:text-slate-400">
            PG, hostel, student, and working-professional stays can use their own filters and
            intake rules.
          </p>
        </div>
      </section>

      <section id="contact" className="mx-auto max-w-7xl scroll-mt-28 px-4 pb-20 md:px-6">
        <div className="rounded-3xl bg-white p-8 shadow-sm dark:bg-white/5">
          <h2 className="text-2xl font-black text-slate-900 dark:text-white">Contact StayFinder</h2>

          <p className="mt-3 max-w-3xl text-slate-700 dark:text-slate-300">
            For property listings, owner support, buyer enquiries, rental help, partnerships, or
            service questions, contact the StayFinder team.
          </p>

          <div className="mt-5 grid gap-3 text-slate-700 dark:text-slate-300 md:grid-cols-3">
            <p>
              <span className="font-black text-slate-900 dark:text-white">Phone:</span> +91 00000 00000
            </p>

            <p>
              <span className="font-black text-slate-900 dark:text-white">Email:</span> hello@stayfinder.in
            </p>

            <p>
              <span className="font-black text-slate-900 dark:text-white">Location:</span> Goa, India
            </p>
          </div>
        </div>
      </section>
    </main>
  );
}
'@

Set-Content -Path $file -Value $content -Encoding UTF8

Write-Host ""
Write-Host "Homepage AI hero patch complete."
Write-Host "Updated:"
Write-Host $file
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir
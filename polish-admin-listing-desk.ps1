$ErrorActionPreference = "Stop"

$root = Get-Location
$dir = Join-Path $root "app\demo-admin-listings"
$file = Join-Path $dir "page.tsx"

New-Item -ItemType Directory -Force -Path $dir | Out-Null

if (Test-Path $file) {
  $backup = "$file.listing-desk-polish-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
  Copy-Item $file $backup
} else {
  $backup = "No previous file existed."
}

@'
"use client";

import { useEffect, useMemo, useState } from "react";
import DemoWorkspaceNav from "@/components/DemoWorkspaceNav";
import { fetchCentralDemoListings, type CentralDemoListing } from "@/lib/demoCentralStore";
import { fetchDemoEvents, type DemoEventRow } from "@/lib/demoEventStore";

type StatCard = {
  label: string;
  value: number | string;
  movement: "up" | "down";
  helper: string;
};

const officePortalLinks = [
  ["HOME", "Home", "/demo-admin", "bg-yellow-300 text-slate-950"],
  ["SITE", "Listings", "/demo-admin-listings", "bg-yellow-300 text-slate-950"],
  ["LEAD", "Leads", "/demo-admin-data-tools", "bg-yellow-300 text-slate-950"],
  ["SCAN", "Analytics", "/demo-analytics", "bg-yellow-300 text-slate-950"],
  ["BRIEF", "Briefing", "/demo-business-briefing", "bg-sky-300 text-slate-950"],
  ["VAULT", "Vault", "/demo-vault", "bg-sky-300 text-slate-950"],
  ["POST", "Create", "/demo-listing", "bg-sky-300 text-slate-950"],
  ["CHECK", "Ready", "/demo-readiness", "bg-sky-300 text-slate-950"],
];

function readPayloadString(payload: Record<string, unknown>, keys: string[], fallback = "") {
  for (const key of keys) {
    const value = payload[key];

    if (typeof value === "string" && value.trim().length > 0) {
      return value.trim();
    }
  }

  return fallback;
}

function readPayloadImage(payload: Record<string, unknown>) {
  const directImage = readPayloadString(payload, ["image", "coverImage", "photo", "thumbnail"]);

  if (directImage) return directImage;

  const images = payload.images;

  if (Array.isArray(images)) {
    const firstImage = images.find((item) => typeof item === "string" && item.trim().length > 0);

    if (typeof firstImage === "string") return firstImage;
  }

  return "/property1.jpg";
}

function listingSearchText(listing: CentralDemoListing) {
  return `${listing.title || ""} ${listing.city || ""} ${listing.status || ""} ${JSON.stringify(
    listing.payload || {}
  )}`.toLowerCase();
}

function isPremiumListing(listing: CentralDemoListing) {
  const text = listingSearchText(listing);

  return (
    text.includes("luxury") ||
    text.includes("premium") ||
    text.includes("villa") ||
    text.includes("bungalow")
  );
}

function isPendingVerification(listing: CentralDemoListing) {
  const text = listingSearchText(listing);

  return (
    text.includes("pending") ||
    text.includes("review") ||
    text.includes("verification") ||
    listing.status === "demo_visible"
  );
}

function getListingLocation(listing: CentralDemoListing) {
  return (
    readPayloadString(listing.payload || {}, ["location", "area", "address"]) ||
    listing.city ||
    "Location not provided"
  );
}

function getListingPrice(listing: CentralDemoListing) {
  return readPayloadString(listing.payload || {}, ["price", "rent", "salePrice"], "Price not provided");
}

function getListingType(listing: CentralDemoListing) {
  return readPayloadString(listing.payload || {}, ["type", "category", "propertyType"], "Demo Listing");
}

function getListingPoster(listing: CentralDemoListing) {
  return (
    listing.submitted_by ||
    readPayloadString(listing.payload || {}, ["postedBy", "ownerName", "name"], "Unknown")
  );
}

export default function DemoAdminListingsPage() {
  const [listings, setListings] = useState<CentralDemoListing[]>([]);
  const [events, setEvents] = useState<DemoEventRow[]>([]);
  const [status, setStatus] = useState("Listing Desk ready.");

  async function loadListingDesk() {
    try {
      setStatus("Loading shared listing desk...");

      const [listingRows, eventRows] = await Promise.all([
        fetchCentralDemoListings(),
        fetchDemoEvents(120),
      ]);

      setListings(listingRows);
      setEvents(eventRows);
      setStatus(`Loaded ${listingRows.length} shared listings and ${eventRows.length} recent events.`);
    } catch (error) {
      setStatus(error instanceof Error ? error.message : "Could not load Listing Desk.");
    }
  }

  useEffect(() => {
    loadListingDesk();
  }, []);

  const summary = useMemo(() => {
    const cityMap = new Map<string, number>();

    for (const listing of listings) {
      const city = listing.city || "City missing";
      cityMap.set(city, (cityMap.get(city) || 0) + 1);
    }

    const cities = Array.from(cityMap.entries())
      .map(([name, count]) => ({ name, count }))
      .sort((a, b) => b.count - a.count);

    const premium = listings.filter(isPremiumListing).length;
    const verificationQueue = listings.filter(isPendingVerification).length;
    const recentEvents = events.slice(0, 8);

    return {
      total: listings.length,
      premium,
      verificationQueue,
      cities,
      recentEvents,
      activeCities: cities.length,
      consultantReview: Math.max(Math.ceil(listings.length / 3), 0),
      teamReview: Math.max(Math.ceil(listings.length / 4), 0),
    };
  }, [listings, events]);

  const statCards: StatCard[] = [
    { label: "Listings", value: summary.total, movement: "up", helper: "Inventory" },
    { label: "Verify", value: summary.verificationQueue, movement: "down", helper: "Queue" },
    { label: "Premium", value: summary.premium, movement: summary.premium > 0 ? "up" : "down", helper: "Luxury" },
    { label: "Cities", value: summary.activeCities, movement: summary.activeCities > 0 ? "up" : "down", helper: "Spread" },
    { label: "Consult", value: summary.consultantReview, movement: summary.consultantReview > 0 ? "up" : "down", helper: "Review" },
    { label: "Team", value: summary.teamReview, movement: summary.teamReview > 0 ? "up" : "down", helper: "Check" },
    { label: "Events", value: events.length, movement: events.length > 0 ? "up" : "down", helper: "Activity" },
    { label: "Latest", value: listings[0]?.city || "None", movement: listings.length > 0 ? "up" : "down", helper: "City" },
  ];

  const workflowCards = [
    ["VERIFY", "Verification Queue", summary.verificationQueue, "Human verification pending"],
    ["CONSULT", "Consultant Review", summary.consultantReview, "Consultant/team attention"],
    ["TEAM", "Team Review", summary.teamReview, "Internal listing quality check"],
  ];

  return (
    <main className="min-h-screen bg-[#160b2e] px-3 py-4 text-white sm:px-4 md:px-6">
      <DemoWorkspaceNav />

      <section className="mx-auto max-w-7xl space-y-4 pb-20">
        <section className="rounded-[1.6rem] border border-orange-300/30 bg-[#241044] p-3 shadow-2xl md:p-4">
          <div className="grid gap-3 md:grid-cols-[1fr_12rem]">
            <div className="rounded-[1.25rem] bg-[#120725]/80 p-4 ring-1 ring-white/10">
              <p className="text-[10px] font-black uppercase tracking-[0.28em] text-orange-300">
                Navaxi Admin Domain
              </p>

              <h1 className="mt-2 text-2xl font-black tracking-tight text-white md:text-4xl">
                Listing Desk
              </h1>

              <details className="mt-2 rounded-xl bg-white/5 p-2 ring-1 ring-white/10">
                <summary className="cursor-pointer text-[10px] font-black uppercase tracking-[0.18em] text-yellow-200">
                  Open guide
                </summary>

                <p className="mt-2 text-xs font-semibold leading-5 text-purple-100/80 md:text-sm">
                  Use this page to review shared demo listings, see verification pressure,
                  check city spread, inspect top inventory, and move quickly to Data Tools,
                  Create Listing, or the Admin-Control Room.
                </p>
              </details>
            </div>

            <div className="rounded-[1.25rem] bg-orange-950/70 p-2 ring-1 ring-orange-300/30">
              <p className="mb-1 text-[9px] font-black uppercase tracking-[0.18em] text-yellow-200">
                Actions
              </p>

              <div className="grid grid-cols-2 gap-1.5">
                <button
                  type="button"
                  onClick={loadListingDesk}
                  className="min-h-10 rounded-lg bg-yellow-300 px-2 py-2 text-[10px] font-black text-slate-950"
                >
                  Refresh
                </button>

                <a
                  href="/demo-admin"
                  className="grid min-h-10 place-items-center rounded-lg bg-white px-2 py-2 text-center text-[10px] font-black text-slate-950"
                >
                  Home
                </a>

                <a
                  href="/demo-listing"
                  className="grid min-h-10 place-items-center rounded-lg bg-white/10 px-2 py-2 text-center text-[10px] font-black text-white ring-1 ring-white/15"
                >
                  Create
                </a>

                <a
                  href="/demo-admin-data-tools"
                  className="grid min-h-10 place-items-center rounded-lg bg-white/10 px-2 py-2 text-center text-[10px] font-black text-white ring-1 ring-white/15"
                >
                  Data
                </a>
              </div>
            </div>
          </div>

          <div className="mt-3 rounded-[1.25rem] bg-orange-950/55 p-3 ring-1 ring-orange-300/20">
            <p className="text-[10px] font-black uppercase tracking-[0.22em] text-yellow-200">
              Message
            </p>
            <p className="mt-1 text-sm font-bold leading-5 text-yellow-100">{status}</p>
          </div>
        </section>

        <section className="grid grid-cols-4 gap-2">
          {statCards.map((card) => (
            <article
              key={card.label}
              className="aspect-square rounded-xl bg-orange-900 p-2 text-yellow-200 shadow-lg ring-1 ring-orange-300/30 sm:rounded-2xl sm:p-3"
            >
              <div className="flex h-full flex-col justify-between">
                <div className="flex items-start justify-between gap-1">
                  <p className="truncate text-[9px] font-black uppercase tracking-[0.12em] sm:text-[10px]">
                    {card.label}
                  </p>

                  <span
                    className={`grid h-5 w-5 shrink-0 place-items-center rounded-full text-[10px] font-black ${
                      card.movement === "up"
                        ? "bg-emerald-300 text-slate-950"
                        : "bg-red-400 text-white"
                    }`}
                  >
                    {card.movement === "up" ? <>&uarr;</> : <>&darr;</>}
                  </span>
                </div>

                <p className="truncate text-xl font-black sm:text-2xl md:text-3xl">
                  {card.value}
                </p>

                <p className="truncate text-[9px] font-bold text-yellow-100/70 sm:text-[10px]">
                  {card.helper}
                </p>
              </div>
            </article>
          ))}
        </section>

        <section className="rounded-[1.25rem] border border-white/10 bg-[#241044] p-3">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <div>
              <p className="text-[9px] font-black uppercase tracking-[0.22em] text-emerald-300">
                Office Map (Office Lift / Office Portal)
              </p>
              <h2 className="text-base font-black md:text-lg">Compact admin jump grid</h2>
            </div>

            <span className="rounded-full bg-white/10 px-3 py-1 text-[9px] font-black uppercase tracking-[0.14em] text-white/70">
              Tap to move
            </span>
          </div>

          <div className="relative mt-3">
            <span className="pointer-events-none absolute left-[12.5%] right-[12.5%] top-[1.45rem] h-[2px] bg-yellow-300/45" />
            <span className="pointer-events-none absolute left-[12.5%] right-[12.5%] top-[calc(50%+1.45rem)] h-[2px] bg-sky-300/45" />
            <span className="pointer-events-none absolute left-[12.5%] top-[1.45rem] h-[calc(50%+0.15rem)] w-[2px] bg-white/15" />
            <span className="pointer-events-none absolute left-[37.5%] top-[1.45rem] h-[calc(50%+0.15rem)] w-[2px] bg-white/15" />
            <span className="pointer-events-none absolute left-[62.5%] top-[1.45rem] h-[calc(50%+0.15rem)] w-[2px] bg-white/15" />
            <span className="pointer-events-none absolute left-[87.5%] top-[1.45rem] h-[calc(50%+0.15rem)] w-[2px] bg-white/15" />

            <div className="relative z-10 grid grid-cols-4 gap-2">
              {officePortalLinks.map(([icon, title, href, colorClass]) => (
                <a
                  key={String(href)}
                  href={String(href)}
                  className="grid min-h-12 place-items-center rounded-xl bg-[#120725]/95 px-1.5 py-2 text-center ring-1 ring-white/10 transition hover:bg-[#1b0b36]"
                >
                  <span
                    className={`grid h-7 min-w-10 place-items-center rounded-md px-1.5 text-[9px] font-black tracking-[0.1em] ${colorClass}`}
                  >
                    {icon}
                  </span>
                  <span className="mt-1 truncate text-[10px] font-black text-white">
                    {title}
                  </span>
                </a>
              ))}
            </div>
          </div>
        </section>

        <section className="grid grid-cols-3 gap-2">
          {workflowCards.map(([icon, title, value, helper]) => (
            <article
              key={title}
              className="rounded-xl bg-sky-300 p-2 text-slate-950 shadow-lg ring-1 ring-sky-100 md:p-3"
            >
              <div className="flex items-center justify-between gap-1">
                <span className="rounded-md bg-slate-950 px-1.5 py-1 text-[9px] font-black tracking-[0.1em] text-yellow-300">
                  {icon}
                </span>
                <span className="text-lg font-black">{value}</span>
              </div>

              <p className="mt-2 truncate text-[10px] font-black uppercase tracking-[0.12em]">
                {title}
              </p>

              <p className="mt-1 truncate text-[10px] font-bold text-slate-700">{helper}</p>
            </article>
          ))}
        </section>

        <section className="grid gap-3 lg:grid-cols-[1fr_0.8fr]">
          <section className="rounded-[1.35rem] border border-white/10 bg-[#241044] p-3">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div>
                <p className="text-[9px] font-black uppercase tracking-[0.22em] text-emerald-300">
                  Shared Listings
                </p>
                <h2 className="text-base font-black md:text-lg">Inventory list</h2>
              </div>

              <a
                href="/demo-admin-data-tools"
                className="rounded-lg bg-yellow-300 px-3 py-2 text-[10px] font-black text-slate-950"
              >
                Data Tools
              </a>
            </div>

            <div className="mt-3 grid gap-2">
              {listings.length === 0 ? (
                <div className="rounded-xl bg-[#120725]/85 p-3 text-sm font-semibold text-purple-100/70 ring-1 ring-white/10">
                  No shared listings found yet.
                </div>
              ) : (
                listings.slice(0, 24).map((listing) => {
                  const payload = listing.payload || {};
                  const image = readPayloadImage(payload);

                  return (
                    <article
                      key={listing.id}
                      className="grid min-h-[5.5rem] grid-cols-[1fr_5rem] gap-2 rounded-xl bg-[#120725]/85 p-2 ring-1 ring-white/10 md:grid-cols-[1fr_6rem]"
                    >
                      <div className="min-w-0">
                        <div className="flex items-start justify-between gap-2">
                          <div className="min-w-0">
                            <h3 className="truncate text-sm font-black text-white md:text-base">
                              {listing.title || "Untitled listing"}
                            </h3>

                            <p className="mt-1 truncate text-xs font-semibold text-purple-100/60">
                              {getListingLocation(listing)} - {listing.city || "City missing"}
                            </p>
                          </div>

                          <span className="shrink-0 rounded-full bg-emerald-300 px-2 py-1 text-[9px] font-black uppercase tracking-[0.1em] text-slate-950">
                            {listing.status}
                          </span>
                        </div>

                        <div className="mt-2 grid grid-cols-3 gap-1 text-[10px] font-bold text-purple-100/70">
                          <p className="truncate">Price: {getListingPrice(listing)}</p>
                          <p className="truncate">Type: {getListingType(listing)}</p>
                          <p className="truncate">By: {getListingPoster(listing)}</p>
                        </div>

                        <p className="mt-1 truncate text-[10px] font-semibold text-purple-100/35">
                          Created: {new Date(listing.created_at).toLocaleString()}
                        </p>
                      </div>

                      <div className="overflow-hidden rounded-xl bg-slate-950 ring-1 ring-white/10">
                        <img
                          src={image}
                          alt={listing.title || "Listing image"}
                          className="h-full min-h-[4.5rem] w-full object-cover"
                        />
                      </div>
                    </article>
                  );
                })
              )}
            </div>
          </section>

          <aside className="grid gap-3">
            <section className="rounded-[1.35rem] border border-white/10 bg-[#241044] p-3">
              <p className="text-[9px] font-black uppercase tracking-[0.22em] text-yellow-200">
                Top Listings
              </p>

              <div className="mt-2 grid gap-1.5">
                {listings.length === 0 ? (
                  <p className="rounded-lg bg-[#120725]/85 px-3 py-2 text-xs font-semibold text-purple-100/60">
                    No listings yet.
                  </p>
                ) : (
                  listings.slice(0, 8).map((listing, index) => (
                    <a
                      key={listing.id}
                      href="/demo-admin-listings"
                      className="grid min-h-9 grid-cols-[1.5rem_1fr_3rem] items-center gap-2 rounded-lg bg-[#120725]/85 px-2 py-1.5 ring-1 ring-white/10"
                    >
                      <span className="text-[10px] font-black text-yellow-200">#{index + 1}</span>
                      <span className="truncate text-xs font-black text-white">
                        {listing.title || "Untitled listing"}
                      </span>
                      <span className="truncate text-right text-[10px] font-bold text-purple-100/55">
                        {listing.city || "City"}
                      </span>
                    </a>
                  ))
                )}
              </div>
            </section>

            <section className="rounded-[1.35rem] border border-white/10 bg-[#241044] p-3">
              <p className="text-[9px] font-black uppercase tracking-[0.22em] text-yellow-200">
                Recent Activity
              </p>

              <div className="mt-2 grid gap-1.5">
                {summary.recentEvents.length === 0 ? (
                  <p className="rounded-lg bg-[#120725]/85 px-3 py-2 text-xs font-semibold text-purple-100/60">
                    No activity yet.
                  </p>
                ) : (
                  summary.recentEvents.map((event) => (
                    <div
                      key={event.id}
                      className="grid min-h-9 grid-cols-[1fr_5rem] items-center gap-2 rounded-lg bg-[#120725]/85 px-2 py-1.5 ring-1 ring-white/10"
                    >
                      <span className="truncate text-xs font-black text-white">
                        {event.event_type.replaceAll("_", " ")}
                      </span>
                      <span className="truncate text-right text-[10px] font-bold text-purple-100/55">
                        {event.intent_category || "unknown"}
                      </span>
                    </div>
                  ))
                )}
              </div>
            </section>

            <section className="rounded-[1.35rem] border border-white/10 bg-[#241044] p-3">
              <p className="text-[9px] font-black uppercase tracking-[0.22em] text-yellow-200">
                City Count
              </p>

              <div className="mt-2 grid gap-1.5">
                {summary.cities.length === 0 ? (
                  <p className="rounded-lg bg-[#120725]/85 px-3 py-2 text-xs font-semibold text-purple-100/60">
                    No city data yet.
                  </p>
                ) : (
                  summary.cities.slice(0, 8).map((city) => (
                    <div
                      key={city.name}
                      className="grid min-h-9 grid-cols-[1fr_2.5rem] items-center gap-2 rounded-lg bg-[#120725]/85 px-2 py-1.5 ring-1 ring-white/10"
                    >
                      <span className="truncate text-xs font-black text-white">{city.name}</span>
                      <span className="text-right text-sm font-black text-yellow-200">
                        {city.count}
                      </span>
                    </div>
                  ))
                )}
              </div>
            </section>
          </aside>
        </section>
      </section>
    </main>
  );
}
'@ | Set-Content -Path $file -Encoding UTF8

Write-Host "Polished app\demo-admin-listings\page.tsx"
Write-Host "Backup created:"
Write-Host $backup
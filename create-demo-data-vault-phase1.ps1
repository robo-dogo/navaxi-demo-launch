$ErrorActionPreference = "Stop"

$root = Get-Location
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$buildOut = Join-Path $outDir "demo-data-vault-phase1-build-$stamp.txt"

$libDir = Join-Path $root "lib"
$appVaultDir = Join-Path $root "app\demo-vault"

New-Item -ItemType Directory -Force -Path $libDir | Out-Null
New-Item -ItemType Directory -Force -Path $appVaultDir | Out-Null

$vaultLib = Join-Path $libDir "demoVault.ts"
$vaultPage = Join-Path $appVaultDir "page.tsx"

if (Test-Path $vaultLib) {
  Copy-Item -LiteralPath $vaultLib -Destination (Join-Path $outDir "demoVault-before-phase1-$stamp.ts")
}

if (Test-Path $vaultPage) {
  Copy-Item -LiteralPath $vaultPage -Destination (Join-Path $outDir "demo-vault-page-before-phase1-$stamp.tsx")
}

@'
export const DEMO_VAULT_VERSION = "navaxi-demo-vault-v1";

export type DemoPosterType = "regular" | "consultant" | "admin" | "unknown";

export type DemoListing = {
  id: string;
  title: string;
  location: string;
  city: string;
  price: string;
  type: string;
  bedrooms: string;
  area: string;
  image: string;
  description: string;
  status: string;
  postedBy: string;
  posterType: DemoPosterType;
  createdAt: string;
  updatedAt: string;
  openCount: number;
  shareCount: number;
  source: "demo_form" | "import" | "manual_seed" | "shared_link";
  notes?: string;
};

export type DemoActivityType =
  | "listing_created"
  | "listing_opened"
  | "listing_shared"
  | "share_link_opened"
  | "basic_view_opened"
  | "grid_view_opened"
  | "account_created"
  | "workspace_opened"
  | "admin_preview_opened"
  | "demo_data_exported"
  | "demo_data_imported"
  | "demo_data_cleared"
  | "vault_opened";

export type DemoActivityEvent = {
  id: string;
  type: DemoActivityType;
  timestamp: string;
  listingId?: string;
  actorName?: string;
  actorType?: DemoPosterType;
  sourcePage?: string;
  meta?: Record<string, string | number | boolean | null>;
};

export type DemoVaultSnapshot = {
  version: string;
  exportedAt: string;
  listings: DemoListing[];
  events: DemoActivityEvent[];
};

export const DEMO_LISTINGS_KEY = "navaxi.demoVault.listings.v1";
export const DEMO_EVENTS_KEY = "navaxi.demoVault.events.v1";

function hasBrowserStorage() {
  return typeof window !== "undefined" && typeof window.localStorage !== "undefined";
}

function makeId(prefix: string) {
  if (typeof crypto !== "undefined" && "randomUUID" in crypto) {
    return `${prefix}-${crypto.randomUUID()}`;
  }

  return `${prefix}-${Date.now()}-${Math.random().toString(16).slice(2)}`;
}

function safeParseArray<T>(raw: string | null): T[] {
  if (!raw) return [];

  try {
    const parsed = JSON.parse(raw);
    return Array.isArray(parsed) ? parsed : [];
  } catch {
    return [];
  }
}

export function loadDemoListings(): DemoListing[] {
  if (!hasBrowserStorage()) return [];
  return safeParseArray<DemoListing>(window.localStorage.getItem(DEMO_LISTINGS_KEY));
}

export function loadDemoEvents(): DemoActivityEvent[] {
  if (!hasBrowserStorage()) return [];
  return safeParseArray<DemoActivityEvent>(window.localStorage.getItem(DEMO_EVENTS_KEY));
}

export function saveDemoListings(listings: DemoListing[]) {
  if (!hasBrowserStorage()) return;
  window.localStorage.setItem(DEMO_LISTINGS_KEY, JSON.stringify(listings));
}

export function saveDemoEvents(events: DemoActivityEvent[]) {
  if (!hasBrowserStorage()) return;
  window.localStorage.setItem(DEMO_EVENTS_KEY, JSON.stringify(events));
}

export function createDemoEvent(
  type: DemoActivityType,
  input: Omit<Partial<DemoActivityEvent>, "id" | "type" | "timestamp"> = {}
): DemoActivityEvent {
  return {
    id: makeId("event"),
    type,
    timestamp: new Date().toISOString(),
    ...input,
  };
}

export function recordDemoEvent(
  type: DemoActivityType,
  input: Omit<Partial<DemoActivityEvent>, "id" | "type" | "timestamp"> = {}
) {
  const events = loadDemoEvents();
  const event = createDemoEvent(type, input);
  saveDemoEvents([event, ...events].slice(0, 500));
  return event;
}

export function createDemoListing(
  input: Partial<DemoListing> = {},
  source: DemoListing["source"] = "demo_form"
): DemoListing {
  const now = new Date().toISOString();

  return {
    id: input.id || makeId("listing"),
    title: input.title || "Demo 2BHK Apartment",
    location: input.location || "Central Jamshedpur",
    city: input.city || "Jamshedpur",
    price: input.price || "₹28,000/month",
    type: input.type || "Apartment",
    bedrooms: input.bedrooms || "2",
    area: input.area || "1200 sq.ft",
    image: input.image || "/property1.jpg",
    description:
      input.description ||
      "Demo listing saved inside the Navaxi Demo Data Vault. This record can be exported, imported, reviewed, and migrated later.",
    status: input.status || "Demo verification pending",
    postedBy: input.postedBy || "Demo Consultant",
    posterType: input.posterType || "consultant",
    createdAt: input.createdAt || now,
    updatedAt: input.updatedAt || now,
    openCount: Number(input.openCount || 0),
    shareCount: Number(input.shareCount || 0),
    source,
    notes: input.notes || "",
  };
}

export function addDemoListing(listing: DemoListing) {
  const listings = loadDemoListings();
  const next = [listing, ...listings.filter((item) => item.id !== listing.id)];
  saveDemoListings(next);

  recordDemoEvent("listing_created", {
    listingId: listing.id,
    actorName: listing.postedBy,
    actorType: listing.posterType,
    sourcePage: "demo-vault",
    meta: {
      title: listing.title,
      city: listing.city,
      source: listing.source,
    },
  });

  return next;
}

export function incrementDemoListingCounter(listingId: string, counter: "openCount" | "shareCount") {
  const listings = loadDemoListings();
  const next = listings.map((listing) =>
    listing.id === listingId
      ? {
          ...listing,
          [counter]: Number(listing[counter] || 0) + 1,
          updatedAt: new Date().toISOString(),
        }
      : listing
  );

  saveDemoListings(next);
  return next;
}

export function getDemoVaultSnapshot(): DemoVaultSnapshot {
  return {
    version: DEMO_VAULT_VERSION,
    exportedAt: new Date().toISOString(),
    listings: loadDemoListings(),
    events: loadDemoEvents(),
  };
}

export function saveDemoVaultSnapshot(snapshot: DemoVaultSnapshot) {
  if (!snapshot || !Array.isArray(snapshot.listings) || !Array.isArray(snapshot.events)) {
    throw new Error("Invalid demo vault snapshot.");
  }

  const normalizedListings = snapshot.listings.map((listing) =>
    createDemoListing(
      {
        ...listing,
        updatedAt: listing.updatedAt || new Date().toISOString(),
      },
      listing.source || "import"
    )
  );

  saveDemoListings(normalizedListings);
  saveDemoEvents(snapshot.events);

  recordDemoEvent("demo_data_imported", {
    sourcePage: "demo-vault",
    meta: {
      listingCount: normalizedListings.length,
      eventCount: snapshot.events.length,
    },
  });
}

export function importDemoVaultText(text: string) {
  const parsed = JSON.parse(text) as DemoVaultSnapshot;
  saveDemoVaultSnapshot(parsed);
  return parsed;
}

export function clearDemoVault() {
  if (!hasBrowserStorage()) return;

  window.localStorage.removeItem(DEMO_LISTINGS_KEY);
  window.localStorage.removeItem(DEMO_EVENTS_KEY);

  recordDemoEvent("demo_data_cleared", {
    sourcePage: "demo-vault",
  });
}

export function downloadDemoVaultSnapshot(filename = "navaxi-demo-vault.json") {
  const snapshot = getDemoVaultSnapshot();
  const blob = new Blob([JSON.stringify(snapshot, null, 2)], {
    type: "application/json",
  });

  const url = URL.createObjectURL(blob);
  const anchor = document.createElement("a");

  anchor.href = url;
  anchor.download = filename;
  anchor.click();

  URL.revokeObjectURL(url);

  recordDemoEvent("demo_data_exported", {
    sourcePage: "demo-vault",
    meta: {
      listingCount: snapshot.listings.length,
      eventCount: snapshot.events.length,
    },
  });
}

export function formatDemoDate(value: string) {
  try {
    return new Intl.DateTimeFormat("en-IN", {
      dateStyle: "medium",
      timeStyle: "short",
    }).format(new Date(value));
  } catch {
    return value;
  }
}
'@ | Set-Content -LiteralPath $vaultLib -Encoding UTF8

@'
"use client";

import { useEffect, useMemo, useState } from "react";
import {
  addDemoListing,
  clearDemoVault,
  createDemoListing,
  downloadDemoVaultSnapshot,
  formatDemoDate,
  getDemoVaultSnapshot,
  importDemoVaultText,
  incrementDemoListingCounter,
  loadDemoEvents,
  loadDemoListings,
  recordDemoEvent,
  type DemoActivityEvent,
  type DemoListing,
} from "@/lib/demoVault";

type StatCardProps = {
  label: string;
  value: string | number;
  helper: string;
};

function StatCard({ label, value, helper }: StatCardProps) {
  return (
    <article className="rounded-[1.5rem] bg-white p-4 shadow-sm ring-1 ring-slate-200">
      <p className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-400">{label}</p>
      <p className="mt-2 text-3xl font-black text-slate-950">{value}</p>
      <p className="mt-1 text-sm font-semibold text-slate-500">{helper}</p>
    </article>
  );
}

export default function DemoVaultPage() {
  const [listings, setListings] = useState<DemoListing[]>([]);
  const [events, setEvents] = useState<DemoActivityEvent[]>([]);
  const [importText, setImportText] = useState("");
  const [message, setMessage] = useState("Demo Vault ready.");

  function refreshVault() {
    setListings(loadDemoListings());
    setEvents(loadDemoEvents());
  }

  useEffect(() => {
    recordDemoEvent("vault_opened", {
      sourcePage: "demo-vault",
    });

    refreshVault();
  }, []);

  const stats = useMemo(() => {
    const totalOpens = listings.reduce((sum, listing) => sum + Number(listing.openCount || 0), 0);
    const totalShares = listings.reduce((sum, listing) => sum + Number(listing.shareCount || 0), 0);
    const today = new Date().toDateString();

    const postedToday = listings.filter(
      (listing) => new Date(listing.createdAt).toDateString() === today
    ).length;

    return {
      totalListings: listings.length,
      totalOpens,
      totalShares,
      postedToday,
      eventCount: events.length,
    };
  }, [events.length, listings]);

  function seedListing() {
    const listing = createDemoListing(
      {
        title: `Demo Lead ${listings.length + 1} - 2BHK Apartment`,
        location: "Demo Road, Jamshedpur",
        city: "Jamshedpur",
        price: `₹${28000 + listings.length * 1500}/month`,
        bedrooms: "2",
        area: "1200 sq.ft",
        image: `/property${(listings.length % 5) + 1}.jpg`,
        postedBy: "Demo Consultant",
        posterType: "consultant",
      },
      "manual_seed"
    );

    addDemoListing(listing);
    refreshVault();
    setMessage("Seed demo listing added to Demo Vault.");
  }

  function exportVault() {
    const stamp = new Date().toISOString().slice(0, 10);
    downloadDemoVaultSnapshot(`navaxi-demo-vault-${stamp}.json`);
    refreshVault();
    setMessage("Demo Vault exported as JSON.");
  }

  function importVault() {
    try {
      importDemoVaultText(importText);
      refreshVault();
      setImportText("");
      setMessage("Demo Vault imported successfully.");
    } catch (error) {
      setMessage(error instanceof Error ? error.message : "Import failed.");
    }
  }

  function clearVault() {
    const confirmed = window.confirm(
      "Clear demo listings and activity events from this browser? Export first if the data matters."
    );

    if (!confirmed) return;

    clearDemoVault();
    refreshVault();
    setMessage("Demo Vault cleared in this browser.");
  }

  function simulateOpen(listing: DemoListing) {
    incrementDemoListingCounter(listing.id, "openCount");
    recordDemoEvent("listing_opened", {
      listingId: listing.id,
      actorName: "Demo Admin",
      actorType: "admin",
      sourcePage: "demo-vault",
      meta: {
        title: listing.title,
      },
    });
    refreshVault();
  }

  function simulateShare(listing: DemoListing) {
    incrementDemoListingCounter(listing.id, "shareCount");
    recordDemoEvent("listing_shared", {
      listingId: listing.id,
      actorName: "Demo Admin",
      actorType: "admin",
      sourcePage: "demo-vault",
      meta: {
        title: listing.title,
      },
    });
    refreshVault();
  }

  function copySnapshotToImportBox() {
    setImportText(JSON.stringify(getDemoVaultSnapshot(), null, 2));
    setMessage("Current snapshot copied into import/review box.");
  }

  return (
    <main className="min-h-screen bg-slate-100 px-4 py-6 text-slate-950">
      <section className="mx-auto max-w-7xl">
        <div className="rounded-[2rem] bg-slate-950 p-5 text-white shadow-xl">
          <p className="text-[11px] font-black uppercase tracking-[0.24em] text-emerald-300">
            Navaxi AI Demo Foundation
          </p>
          <h1 className="mt-3 text-3xl font-black tracking-tight md:text-5xl">
            Demo Data Vault
          </h1>
          <p className="mt-3 max-w-3xl text-sm font-semibold leading-6 text-white/65">
            Preserve demo-created property leads, track basic activity, export/import JSON backups,
            and prepare seed data for the future production site.
          </p>

          <div className="mt-5 flex flex-wrap gap-2">
            <button
              type="button"
              onClick={seedListing}
              className="rounded-full bg-emerald-400 px-4 py-2 text-xs font-black text-slate-950 shadow-sm"
            >
              Add Seed Listing
            </button>
            <button
              type="button"
              onClick={exportVault}
              className="rounded-full bg-white px-4 py-2 text-xs font-black text-slate-950 shadow-sm"
            >
              Export JSON
            </button>
            <button
              type="button"
              onClick={copySnapshotToImportBox}
              className="rounded-full bg-white/10 px-4 py-2 text-xs font-black text-white ring-1 ring-white/15"
            >
              Review Snapshot
            </button>
            <button
              type="button"
              onClick={clearVault}
              className="rounded-full bg-red-400 px-4 py-2 text-xs font-black text-slate-950 shadow-sm"
            >
              Clear Local Vault
            </button>
          </div>

          <p className="mt-4 rounded-2xl bg-white/8 px-4 py-3 text-sm font-semibold text-white/75 ring-1 ring-white/10">
            {message}
          </p>
        </div>

        <section className="mt-5 grid gap-3 md:grid-cols-5">
          <StatCard label="Listings" value={stats.totalListings} helper="Saved demo leads" />
          <StatCard label="Posted Today" value={stats.postedToday} helper="Adoption pulse" />
          <StatCard label="Opens" value={stats.totalOpens} helper="Simulated/detail opens" />
          <StatCard label="Shares" value={stats.totalShares} helper="Share activity" />
          <StatCard label="Events" value={stats.eventCount} helper="Activity log count" />
        </section>

        <section className="mt-5 grid gap-5 lg:grid-cols-[minmax(0,1.5fr)_minmax(20rem,0.85fr)]">
          <div className="rounded-[2rem] bg-white p-4 shadow-sm ring-1 ring-slate-200">
            <div className="flex flex-wrap items-center justify-between gap-3">
              <div>
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
                  Listings Vault
                </p>
                <h2 className="mt-1 text-xl font-black">Saved demo property leads</h2>
              </div>
              <p className="rounded-full bg-slate-100 px-3 py-1 text-xs font-black text-slate-500">
                {listings.length} records
              </p>
            </div>

            <div className="mt-4 grid gap-3">
              {listings.length === 0 ? (
                <div className="rounded-[1.5rem] bg-slate-50 p-5 text-sm font-semibold text-slate-500">
                  No demo listings yet. Add a seed listing or wire the listing journey into this vault.
                </div>
              ) : (
                listings.map((listing) => (
                  <article
                    key={listing.id}
                    className="grid gap-3 rounded-[1.5rem] bg-slate-50 p-3 ring-1 ring-slate-200 md:grid-cols-[8rem_1fr]"
                  >
                    <img
                      src={listing.image}
                      alt={listing.title}
                      className="h-32 w-full rounded-[1rem] object-cover md:h-full"
                    />

                    <div>
                      <div className="flex flex-wrap items-start justify-between gap-2">
                        <div>
                          <h3 className="text-base font-black text-slate-950">{listing.title}</h3>
                          <p className="mt-1 text-sm font-semibold text-slate-500">
                            {listing.area} · {listing.location}, {listing.city}
                          </p>
                        </div>
                        <p className="rounded-full bg-blue-50 px-3 py-1 text-xs font-black text-blue-700">
                          {listing.price}
                        </p>
                      </div>

                      <div className="mt-3 grid gap-2 text-xs font-bold text-slate-500 sm:grid-cols-3">
                        <p>Posted by: {listing.postedBy}</p>
                        <p>Type: {listing.posterType}</p>
                        <p>Status: {listing.status}</p>
                        <p>Opens: {listing.openCount}</p>
                        <p>Shares: {listing.shareCount}</p>
                        <p>Created: {formatDemoDate(listing.createdAt)}</p>
                      </div>

                      <p className="mt-3 line-clamp-2 text-sm font-semibold leading-6 text-slate-600">
                        {listing.description}
                      </p>

                      <div className="mt-3 flex flex-wrap gap-2">
                        <button
                          type="button"
                          onClick={() => simulateOpen(listing)}
                          className="rounded-full bg-slate-950 px-3 py-2 text-xs font-black text-white"
                        >
                          Simulate Open
                        </button>
                        <button
                          type="button"
                          onClick={() => simulateShare(listing)}
                          className="rounded-full bg-white px-3 py-2 text-xs font-black text-slate-950 ring-1 ring-slate-200"
                        >
                          Simulate Share
                        </button>
                      </div>
                    </div>
                  </article>
                ))
              )}
            </div>
          </div>

          <aside className="grid gap-5">
            <section className="rounded-[2rem] bg-white p-4 shadow-sm ring-1 ring-slate-200">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
                Import / Restore
              </p>
              <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">
                Paste a previously exported Navaxi Demo Vault JSON file here to restore listings and
                activity into this browser.
              </p>

              <textarea
                value={importText}
                onChange={(event) => setImportText(event.target.value)}
                placeholder="Paste exported demo vault JSON here..."
                className="mt-3 min-h-48 w-full rounded-[1.25rem] border border-slate-200 bg-slate-50 p-3 font-mono text-xs outline-none focus:border-emerald-400"
              />

              <button
                type="button"
                onClick={importVault}
                className="mt-3 w-full rounded-full bg-emerald-400 px-4 py-3 text-xs font-black text-slate-950 shadow-sm"
              >
                Import JSON
              </button>
            </section>

            <section className="rounded-[2rem] bg-white p-4 shadow-sm ring-1 ring-slate-200">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
                Recent Activity
              </p>

              <div className="mt-3 grid gap-2">
                {events.length === 0 ? (
                  <p className="rounded-[1.25rem] bg-slate-50 p-3 text-sm font-semibold text-slate-500">
                    No activity yet.
                  </p>
                ) : (
                  events.slice(0, 12).map((event) => (
                    <div
                      key={event.id}
                      className="rounded-[1.25rem] bg-slate-50 p-3 ring-1 ring-slate-100"
                    >
                      <p className="text-xs font-black uppercase tracking-[0.12em] text-slate-700">
                        {event.type.replaceAll("_", " ")}
                      </p>
                      <p className="mt-1 text-xs font-semibold text-slate-500">
                        {formatDemoDate(event.timestamp)}
                      </p>
                      {event.actorName && (
                        <p className="mt-1 text-xs font-semibold text-slate-500">
                          Actor: {event.actorName}
                        </p>
                      )}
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
'@ | Set-Content -LiteralPath $vaultPage -Encoding UTF8

cmd /c "npm run build > `"$buildOut`" 2>&1"
$code = $LASTEXITCODE

Write-Host ""
Write-Host "Files written:"
Write-Host $vaultLib
Write-Host $vaultPage
Write-Host ""
Write-Host "Build output:"
Write-Host $buildOut
Write-Host ""

if ($code -ne 0) {
  Write-Host "Build failed. Open/send the build output file:"
  Write-Host $buildOut
  exit $code
}

Write-Host "Demo Data Vault Phase 1 created. Build green."
"use client";

type DemoPosterType = "regular" | "consultant" | "admin" | "unknown";

import DemoWorkspaceNav from "@/components/DemoWorkspaceNav";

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
import { fetchCentralDemoListings, type CentralDemoListing } from "@/lib/demoCentralStore";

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

function readCentralPayloadString(
  payload: Record<string, unknown>,
  key: string,
  fallback = ""
) {
  const value = payload[key];

  if (typeof value === "string" && value.trim().length > 0) {
    return value.trim();
  }

  return fallback;
}

function readCentralPayloadNumber(
  payload: Record<string, unknown>,
  key: string,
  fallback = 0
) {
  const value = payload[key];

  if (typeof value === "number" && Number.isFinite(value)) {
    return value;
  }

  if (typeof value === "string") {
    const parsed = Number(value);
    return Number.isFinite(parsed) ? parsed : fallback;
  }

  return fallback;
}

function normalizeCentralPosterType(value: unknown): DemoPosterType {
  if (value === "regular") return "regular";
  if (value === "consultant") return "consultant";
  if (value === "admin") return "admin";
  return "unknown";
}

function centralListingToDemoListing(row: CentralDemoListing): DemoListing {
  const payload = row.payload || {};
  const localListingId = readCentralPayloadString(payload, "localListingId");

  return {
    id: localListingId || `central-${row.id}`,
    title: row.title || readCentralPayloadString(payload, "title", "Untitled central listing"),
    location: readCentralPayloadString(payload, "location", "Location not provided"),
    city: row.city || readCentralPayloadString(payload, "city", "City not provided"),
    price: readCentralPayloadString(payload, "price", "Price not provided"),
    type: readCentralPayloadString(payload, "type", "Demo Listing"),
    bedrooms: readCentralPayloadString(payload, "bedrooms", "-"),
    area: readCentralPayloadString(payload, "area", "Area not provided"),
    image: readCentralPayloadString(payload, "image", "/property1.jpg"),
    description:
      readCentralPayloadString(payload, "description") ||
      readCentralPayloadString(payload, "note", "Central shared demo listing."),
    status: readCentralPayloadString(payload, "status", row.status || "demo_visible"),
    postedBy:
      row.submitted_by ||
      readCentralPayloadString(payload, "postedBy", "Demo Team Member"),
    posterType: normalizeCentralPosterType(payload.posterType),
    createdAt: row.created_at,
    updatedAt: row.updated_at || row.created_at,
    openCount: readCentralPayloadNumber(payload, "openCount", 0),
    shareCount: readCentralPayloadNumber(payload, "shareCount", 0),
    source: "import",
    notes: readCentralPayloadString(payload, "notes", "Central shared listing"),
  };
}

function mergeLocalAndCentralListings(
  localListings: DemoListing[],
  centralRows: CentralDemoListing[]
) {
  const localIds = new Set(localListings.map((listing) => listing.id));

  const centralListings = centralRows
    .map(centralListingToDemoListing)
    .filter((listing) => !localIds.has(listing.id));

  return [...centralListings, ...localListings];
}
export default function DemoVaultPage() {
  const [listings, setListings] = useState<DemoListing[]>([]);
  const [events, setEvents] = useState<DemoActivityEvent[]>([]);
  const [importText, setImportText] = useState("");
  const [message, setMessage] = useState("Demo Vault ready.");

  async function refreshVault() {
    const localListings = loadDemoListings();

    setListings(localListings);
    setEvents(loadDemoEvents());

    try {
      const centralRows = await fetchCentralDemoListings();
      setListings(mergeLocalAndCentralListings(localListings, centralRows));
    } catch (error) {
      console.error("Central demo vault load failed:", error);
      setMessage("Demo Vault loaded local fallback. Central shared listings did not load.");
    }
  }

  useEffect(() => {
    recordDemoEvent("vault_opened", {
      sourcePage: "demo-vault",
    });

    void refreshVault();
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
        price: `â‚¹${28000 + listings.length * 1500}/month`,
        bedrooms: "2",
        area: "1200 sq.ft",
        image: `/property${(listings.length % 5) + 1}.jpg`,
        postedBy: "Demo Consultant",
        posterType: "consultant",
      },
      "manual_seed"
    );

    addDemoListing(listing);
    void refreshVault();
    setMessage("Seed demo listing added to Demo Vault.");
  }

  function exportVault() {
    const stamp = new Date().toISOString().slice(0, 10);
    downloadDemoVaultSnapshot(`navaxi-demo-vault-${stamp}.json`);
    void refreshVault();
    setMessage("Demo Vault exported as JSON.");
  }

  function importVault() {
    try {
      importDemoVaultText(importText);
      void refreshVault();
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
    void refreshVault();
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
    void refreshVault();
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
    void refreshVault();
  }

  function copySnapshotToImportBox() {
    setImportText(JSON.stringify(getDemoVaultSnapshot(), null, 2));
    setMessage("Current snapshot copied into import/review box.");
  }

  return (
    <main className="min-h-screen bg-slate-100 px-4 py-6 text-slate-950">
      <DemoWorkspaceNav />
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
            <a
              href="/demo-fullscreen"
              className="rounded-full bg-emerald-300 px-4 py-2 text-xs font-black text-slate-950 shadow-sm"
            >
              Fullscreen Workspace
            </a>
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
                <h2 className="mt-1 text-xl font-black">Saved local + central demo property leads</h2>
              </div>
              <p className="rounded-full bg-slate-100 px-3 py-1 text-xs font-black text-slate-500">
                {listings.length} records
              </p>
            </div>

            <div className="mt-4 grid gap-3">
              {listings.length === 0 ? (
                <div className="rounded-[1.5rem] bg-slate-50 p-5 text-sm font-semibold text-slate-500">
                  No demo listings yet. Add a listing from the demo journey or create one in central storage.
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
                            {listing.area} Â· {listing.location}, {listing.city}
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






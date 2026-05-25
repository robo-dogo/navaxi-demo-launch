$ErrorActionPreference = "Stop"

$root = Get-Location

$libDir = Join-Path $root "lib"
$pageDir = Join-Path $root "app\demo-central-test"

New-Item -ItemType Directory -Force -Path $libDir | Out-Null
New-Item -ItemType Directory -Force -Path $pageDir | Out-Null

$libFile = Join-Path $libDir "demoCentralStore.ts"
$pageFile = Join-Path $pageDir "page.tsx"

@'
import { createClient } from "@supabase/supabase-js";

export type CentralDemoListing = {
  id: string;
  created_at: string;
  updated_at: string | null;
  title: string | null;
  city: string | null;
  submitted_by: string | null;
  status: string;
  source: string;
  payload: Record<string, unknown>;
};

function getSupabaseEnv() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const publishableKey =
    process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY ||
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

  if (!url || !publishableKey) {
    throw new Error(
      "Missing Supabase environment variables. Check .env.local for NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY, then restart npm run dev."
    );
  }

  return { url, publishableKey };
}

export function getSupabaseBrowserClient() {
  const { url, publishableKey } = getSupabaseEnv();

  return createClient(url, publishableKey);
}

function readStringField(payload: Record<string, unknown>, keys: string[]) {
  for (const key of keys) {
    const value = payload[key];

    if (typeof value === "string" && value.trim().length > 0) {
      return value.trim();
    }
  }

  return null;
}

export async function fetchCentralDemoListings(limit = 200) {
  const supabase = getSupabaseBrowserClient();

  const { data, error } = await supabase
    .from("demo_listings")
    .select("*")
    .order("created_at", { ascending: false })
    .limit(limit);

  if (error) {
    throw new Error(error.message);
  }

  return (data || []) as CentralDemoListing[];
}

export async function saveCentralDemoListing(
  payload: Record<string, unknown>,
  submittedBy = "Demo Team Member"
) {
  const supabase = getSupabaseBrowserClient();

  const title = readStringField(payload, ["title", "propertyTitle", "name"]);
  const city = readStringField(payload, ["city", "locationCity", "propertyCity"]);

  const row = {
    title,
    city,
    submitted_by: submittedBy,
    status: "demo_visible",
    source: "demo",
    payload,
  };

  const { data, error } = await supabase
    .from("demo_listings")
    .insert(row)
    .select("*")
    .single();

  if (error) {
    throw new Error(error.message);
  }

  return data as CentralDemoListing;
}

export function normalizeImportedListings(input: unknown) {
  if (Array.isArray(input)) {
    return input;
  }

  if (input && typeof input === "object") {
    const objectInput = input as Record<string, unknown>;

    if (Array.isArray(objectInput.listings)) return objectInput.listings;
    if (Array.isArray(objectInput.data)) return objectInput.data;
    if (Array.isArray(objectInput.items)) return objectInput.items;
  }

  return [];
}

export async function importCentralDemoListings(input: unknown) {
  const supabase = getSupabaseBrowserClient();
  const items = normalizeImportedListings(input);

  if (items.length === 0) {
    throw new Error("No listing array found in imported JSON.");
  }

  const rows = items.map((item, index) => {
    const payload =
      item && typeof item === "object"
        ? (item as Record<string, unknown>)
        : { value: item };

    const title =
      readStringField(payload, ["title", "propertyTitle", "name"]) ||
      `Imported Listing ${index + 1}`;

    const city = readStringField(payload, ["city", "locationCity", "propertyCity"]);

    return {
      title,
      city,
      submitted_by: "Bulk Import",
      status: "demo_visible",
      source: "bulk_import",
      payload,
    };
  });

  const { data, error } = await supabase
    .from("demo_listings")
    .insert(rows)
    .select("*");

  if (error) {
    throw new Error(error.message);
  }

  return (data || []) as CentralDemoListing[];
}
'@ | Set-Content -Path $libFile -Encoding UTF8

@'
"use client";

import { useEffect, useState } from "react";
import {
  CentralDemoListing,
  fetchCentralDemoListings,
  importCentralDemoListings,
  saveCentralDemoListing,
} from "@/lib/demoCentralStore";

export default function DemoCentralTestPage() {
  const [listings, setListings] = useState<CentralDemoListing[]>([]);
  const [status, setStatus] = useState("Central storage test page loaded.");
  const [importText, setImportText] = useState("");
  const [submittedBy, setSubmittedBy] = useState("Navaxi Demo Tester");

  async function loadListings() {
    try {
      setStatus("Loading shared listings...");
      const rows = await fetchCentralDemoListings();
      setListings(rows);
      setStatus(`Loaded ${rows.length} shared listings.`);
    } catch (error) {
      setStatus(error instanceof Error ? error.message : "Failed to load listings.");
    }
  }

  async function createTestListing() {
    try {
      setStatus("Creating central test listing...");

      await saveCentralDemoListing(
        {
          title: `Central Test Listing ${new Date().toLocaleTimeString()}`,
          city: "Jamshedpur",
          price: "Demo Price",
          note: "This is a central storage test listing.",
          createdFrom: "/demo-central-test",
        },
        submittedBy
      );

      await loadListings();
      setStatus("Central test listing created.");
    } catch (error) {
      setStatus(error instanceof Error ? error.message : "Failed to create listing.");
    }
  }

  function exportListings() {
    const exportData = {
      app: "Navaxi AI Central Demo Export",
      exportedAt: new Date().toISOString(),
      listingCount: listings.length,
      listings,
    };

    const text = JSON.stringify(exportData, null, 2);
    const blob = new Blob([text], { type: "application/json" });
    const url = URL.createObjectURL(blob);
    const stamp = new Date().toISOString().replace(/[:.]/g, "-");

    const link = document.createElement("a");
    link.href = url;
    link.download = `navaxi-central-demo-listings-${stamp}.json`;
    link.click();

    URL.revokeObjectURL(url);
    setStatus(`Exported ${listings.length} listings as JSON.`);
  }

  async function importListings() {
    try {
      const parsed = JSON.parse(importText);
      setStatus("Importing bulk listings...");

      const imported = await importCentralDemoListings(parsed);

      setImportText("");
      await loadListings();
      setStatus(`Imported ${imported.length} listings into central storage.`);
    } catch (error) {
      setStatus(error instanceof Error ? error.message : "Import failed.");
    }
  }

  useEffect(() => {
    loadListings();
  }, []);

  return (
    <main className="min-h-screen bg-slate-950 px-4 py-6 text-slate-100">
      <section className="mx-auto max-w-6xl space-y-6">
        <div className="rounded-3xl border border-emerald-400/20 bg-slate-900 p-5 shadow-2xl">
          <p className="text-xs font-semibold uppercase tracking-[0.3em] text-emerald-300">
            Navaxi AI Central Storage
          </p>

          <h1 className="mt-2 text-3xl font-black tracking-tight">
            Shared Demo Listing Test
          </h1>

          <p className="mt-3 max-w-3xl text-sm leading-6 text-slate-300">
            This page tests the shared central storage layer. Once this works,
            the real listing form can save here so the whole team sees the same
            listings.
          </p>

          <div className="mt-5 rounded-2xl border border-emerald-300/20 bg-emerald-300/10 px-4 py-3 text-sm font-semibold text-emerald-100">
            {status}
          </div>
        </div>

        <div className="grid gap-6 lg:grid-cols-[0.9fr_1.1fr]">
          <section className="space-y-6">
            <div className="rounded-3xl border border-white/10 bg-slate-900 p-5">
              <h2 className="text-xl font-bold">Central actions</h2>

              <label className="mt-4 block text-sm font-semibold text-slate-300">
                Submitted by
              </label>

              <input
                value={submittedBy}
                onChange={(event) => setSubmittedBy(event.target.value)}
                className="mt-2 w-full rounded-2xl border border-white/10 bg-slate-950 px-4 py-3 text-sm outline-none"
              />

              <div className="mt-4 grid gap-3">
                <button
                  onClick={createTestListing}
                  className="rounded-2xl bg-emerald-400 px-4 py-3 text-sm font-black text-slate-950 hover:bg-emerald-300"
                >
                  Create Central Test Listing
                </button>

                <button
                  onClick={loadListings}
                  className="rounded-2xl border border-white/15 px-4 py-3 text-sm font-bold text-slate-200 hover:bg-white/10"
                >
                  Refresh Shared Listings
                </button>

                <button
                  onClick={exportListings}
                  className="rounded-2xl border border-emerald-300/40 px-4 py-3 text-sm font-bold text-emerald-200 hover:bg-emerald-300/10"
                >
                  Download All Shared Listings JSON
                </button>
              </div>
            </div>

            <div className="rounded-3xl border border-amber-300/20 bg-slate-900 p-5">
              <h2 className="text-xl font-bold">Bulk import JSON</h2>

              <p className="mt-2 text-sm leading-6 text-slate-400">
                Paste an array of listings, or an object containing listings,
                data, or items.
              </p>

              <textarea
                value={importText}
                onChange={(event) => setImportText(event.target.value)}
                placeholder='Example: [{"title":"2BHK Demo","city":"Jamshedpur"}]'
                className="mt-4 h-40 w-full rounded-2xl border border-white/10 bg-slate-950 p-3 text-xs text-slate-200 outline-none placeholder:text-slate-600"
              />

              <button
                onClick={importListings}
                className="mt-3 rounded-2xl bg-amber-300 px-4 py-3 text-sm font-black text-slate-950 hover:bg-amber-200"
              >
                Import Bulk Listings
              </button>
            </div>
          </section>

          <section className="rounded-3xl border border-white/10 bg-slate-900 p-5">
            <div className="flex items-center justify-between gap-3">
              <h2 className="text-xl font-bold">Shared listings</h2>
              <p className="rounded-full bg-white/5 px-3 py-1 text-xs font-bold text-slate-300">
                {listings.length} loaded
              </p>
            </div>

            <div className="mt-4 space-y-3">
              {listings.length === 0 ? (
                <div className="rounded-2xl border border-white/10 bg-white/5 p-5 text-sm text-slate-400">
                  No central listings loaded yet.
                </div>
              ) : (
                listings.map((listing) => (
                  <article
                    key={listing.id}
                    className="rounded-2xl border border-white/10 bg-slate-950/70 p-4"
                  >
                    <div className="flex flex-wrap items-start justify-between gap-3">
                      <div>
                        <h3 className="font-bold text-slate-100">
                          {listing.title || "Untitled Listing"}
                        </h3>

                        <p className="mt-1 text-sm text-slate-400">
                          {listing.city || "City not provided"} ·{" "}
                          {listing.submitted_by || "Unknown submitter"}
                        </p>
                      </div>

                      <span className="rounded-full bg-emerald-300/10 px-3 py-1 text-xs font-bold text-emerald-200">
                        {listing.status}
                      </span>
                    </div>

                    <p className="mt-3 text-xs text-slate-500">
                      Created: {new Date(listing.created_at).toLocaleString()}
                    </p>

                    <details className="mt-3">
                      <summary className="cursor-pointer text-xs font-bold text-emerald-200">
                        View payload
                      </summary>

                      <pre className="mt-2 max-h-52 overflow-auto rounded-xl bg-black/30 p-3 text-xs text-slate-300">
                        {JSON.stringify(listing.payload, null, 2)}
                      </pre>
                    </details>
                  </article>
                ))
              )}
            </div>
          </section>
        </div>
      </section>
    </main>
  );
}
'@ | Set-Content -Path $pageFile -Encoding UTF8

Write-Host "Created lib\demoCentralStore.ts"
Write-Host "Created app\demo-central-test\page.tsx"
Write-Host "Open: http://localhost:3000/demo-central-test"
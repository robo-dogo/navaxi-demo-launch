$ErrorActionPreference = "Stop"

$root = Get-Location

$libDir = Join-Path $root "lib"
$pageDir = Join-Path $root "app\demo-admin-data-tools"

New-Item -ItemType Directory -Force -Path $libDir | Out-Null
New-Item -ItemType Directory -Force -Path $pageDir | Out-Null

$leadStoreFile = Join-Path $libDir "demoLeadStore.ts"
$pageFile = Join-Path $pageDir "page.tsx"

@'
import { createClient } from "@supabase/supabase-js";

export type CentralDemoLead = {
  id: string;
  created_at: string;
  updated_at: string | null;
  customer_name: string | null;
  phone: string | null;
  requirement: string | null;
  budget: string | null;
  preferred_location: string | null;
  assigned_to: string | null;
  status: string;
  source: string;
  notes: string | null;
  payload: Record<string, unknown>;
};

export type DemoLeadInput = {
  customer_name?: string;
  phone?: string;
  requirement?: string;
  budget?: string;
  preferred_location?: string;
  assigned_to?: string;
  status?: string;
  source?: string;
  notes?: string;
  payload?: Record<string, unknown>;
};

function getSupabaseEnv() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const publishableKey =
    process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY ||
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

  if (!url || !publishableKey) {
    throw new Error(
      "Missing Supabase environment variables. Check .env.local, then restart npm run dev."
    );
  }

  return { url, publishableKey };
}

function getSupabaseBrowserClient() {
  const { url, publishableKey } = getSupabaseEnv();
  return createClient(url, publishableKey);
}

function cleanString(value: unknown) {
  if (typeof value !== "string") return null;
  const trimmed = value.trim();
  return trimmed.length > 0 ? trimmed : null;
}

function leadInputToRow(input: DemoLeadInput) {
  const payload = input.payload || {};

  return {
    customer_name: cleanString(input.customer_name),
    phone: cleanString(input.phone),
    requirement: cleanString(input.requirement),
    budget: cleanString(input.budget),
    preferred_location: cleanString(input.preferred_location),
    assigned_to: cleanString(input.assigned_to),
    status: cleanString(input.status) || "new",
    source: cleanString(input.source) || "admin_input",
    notes: cleanString(input.notes),
    payload: {
      ...payload,
      importedAt: new Date().toISOString(),
    },
  };
}

export async function fetchCentralDemoLeads(limit = 300) {
  const supabase = getSupabaseBrowserClient();

  const { data, error } = await supabase
    .from("demo_leads")
    .select("*")
    .order("created_at", { ascending: false })
    .limit(limit);

  if (error) {
    throw new Error(error.message);
  }

  return (data || []) as CentralDemoLead[];
}

export async function saveCentralDemoLead(input: DemoLeadInput) {
  const supabase = getSupabaseBrowserClient();

  const { data, error } = await supabase
    .from("demo_leads")
    .insert(leadInputToRow(input))
    .select("*")
    .single();

  if (error) {
    throw new Error(error.message);
  }

  return data as CentralDemoLead;
}

export function normalizeImportedLeads(input: unknown) {
  if (Array.isArray(input)) return input;

  if (input && typeof input === "object") {
    const objectInput = input as Record<string, unknown>;

    if (Array.isArray(objectInput.leads)) return objectInput.leads;
    if (Array.isArray(objectInput.data)) return objectInput.data;
    if (Array.isArray(objectInput.items)) return objectInput.items;
  }

  return [];
}

export async function importCentralDemoLeads(input: unknown) {
  const supabase = getSupabaseBrowserClient();
  const items = normalizeImportedLeads(input);

  if (items.length === 0) {
    throw new Error("No lead array found in imported JSON.");
  }

  const rows = items.map((item) => {
    const payload =
      item && typeof item === "object"
        ? (item as Record<string, unknown>)
        : { value: item };

    return leadInputToRow({
      customer_name: cleanString(payload.customer_name) || cleanString(payload.name) || "",
      phone: cleanString(payload.phone) || cleanString(payload.contact) || "",
      requirement: cleanString(payload.requirement) || cleanString(payload.need) || "",
      budget: cleanString(payload.budget) || "",
      preferred_location:
        cleanString(payload.preferred_location) ||
        cleanString(payload.location) ||
        cleanString(payload.area) ||
        "",
      assigned_to:
        cleanString(payload.assigned_to) ||
        cleanString(payload.assignedConsultant) ||
        cleanString(payload.agent) ||
        "",
      status: cleanString(payload.status) || "new",
      source: cleanString(payload.source) || "bulk_import",
      notes: cleanString(payload.notes) || "",
      payload,
    });
  });

  const { data, error } = await supabase
    .from("demo_leads")
    .insert(rows)
    .select("*");

  if (error) {
    throw new Error(error.message);
  }

  return (data || []) as CentralDemoLead[];
}
'@ | Set-Content -Path $leadStoreFile -Encoding UTF8

@'
"use client";

import { useEffect, useMemo, useState } from "react";
import {
  fetchCentralDemoListings,
  importCentralDemoListings,
  type CentralDemoListing,
} from "@/lib/demoCentralStore";
import {
  fetchCentralDemoLeads,
  importCentralDemoLeads,
  saveCentralDemoLead,
  type CentralDemoLead,
  type DemoLeadInput,
} from "@/lib/demoLeadStore";

type LeadForm = {
  customer_name: string;
  phone: string;
  requirement: string;
  budget: string;
  preferred_location: string;
  assigned_to: string;
  status: string;
  notes: string;
};

const initialLeadForm: LeadForm = {
  customer_name: "",
  phone: "",
  requirement: "",
  budget: "",
  preferred_location: "",
  assigned_to: "",
  status: "new",
  notes: "",
};

function downloadJson(filename: string, data: unknown) {
  const text = JSON.stringify(data, null, 2);
  const blob = new Blob([text], { type: "application/json" });
  const url = URL.createObjectURL(blob);

  const link = document.createElement("a");
  link.href = url;
  link.download = filename;
  link.click();

  URL.revokeObjectURL(url);
}

function stamp() {
  return new Date().toISOString().replace(/[:.]/g, "-");
}

function parseBulkLeadText(text: string): DemoLeadInput[] {
  const trimmed = text.trim();

  if (!trimmed) return [];

  try {
    const parsed = JSON.parse(trimmed);

    if (Array.isArray(parsed)) {
      return parsed as DemoLeadInput[];
    }

    if (parsed && typeof parsed === "object") {
      const objectParsed = parsed as Record<string, unknown>;

      if (Array.isArray(objectParsed.leads)) {
        return objectParsed.leads as DemoLeadInput[];
      }

      if (Array.isArray(objectParsed.data)) {
        return objectParsed.data as DemoLeadInput[];
      }

      if (Array.isArray(objectParsed.items)) {
        return objectParsed.items as DemoLeadInput[];
      }
    }
  } catch {
    // Continue to CSV-like parser.
  }

  const lines = trimmed
    .split(/\r?\n/)
    .map((line) => line.trim())
    .filter(Boolean);

  if (lines.length === 0) return [];

  const firstLine = lines[0].toLowerCase();
  const hasHeader =
    firstLine.includes("name") ||
    firstLine.includes("phone") ||
    firstLine.includes("requirement") ||
    firstLine.includes("budget");

  const headers = hasHeader
    ? lines[0].split(",").map((part) => part.trim().toLowerCase())
    : [
        "customer_name",
        "phone",
        "requirement",
        "budget",
        "preferred_location",
        "assigned_to",
        "notes",
      ];

  const dataLines = hasHeader ? lines.slice(1) : lines;

  return dataLines.map((line) => {
    const parts = line.split(",").map((part) => part.trim());
    const row: Record<string, string> = {};

    headers.forEach((header, index) => {
      row[header] = parts[index] || "";
    });

    return {
      customer_name: row.customer_name || row.name || row.customer || "",
      phone: row.phone || row.contact || row.whatsapp || "",
      requirement: row.requirement || row.need || row.query || "",
      budget: row.budget || "",
      preferred_location:
        row.preferred_location || row.location || row.area || row.city || "",
      assigned_to:
        row.assigned_to || row.assigned || row.consultant || row.agent || "",
      status: row.status || "new",
      source: "bulk_text_input",
      notes: row.notes || "",
      payload: row,
    };
  });
}

export default function DemoAdminDataToolsPage() {
  const [listings, setListings] = useState<CentralDemoListing[]>([]);
  const [leads, setLeads] = useState<CentralDemoLead[]>([]);
  const [listingImportText, setListingImportText] = useState("");
  const [leadBulkText, setLeadBulkText] = useState("");
  const [leadForm, setLeadForm] = useState<LeadForm>(initialLeadForm);
  const [status, setStatus] = useState("Central admin data tools ready.");

  async function loadAll() {
    try {
      setStatus("Loading central listings and leads...");

      const [listingRows, leadRows] = await Promise.all([
        fetchCentralDemoListings(),
        fetchCentralDemoLeads(),
      ]);

      setListings(listingRows);
      setLeads(leadRows);
      setStatus(`Loaded ${listingRows.length} listings and ${leadRows.length} leads.`);
    } catch (error) {
      setStatus(error instanceof Error ? error.message : "Could not load central data.");
    }
  }

  useEffect(() => {
    loadAll();
  }, []);

  const leadStats = useMemo(() => {
    const assigned = leads.filter((lead) => Boolean(lead.assigned_to)).length;
    const newLeads = leads.filter((lead) => lead.status === "new").length;

    return {
      total: leads.length,
      assigned,
      newLeads,
    };
  }, [leads]);

  async function handleImportListings() {
    try {
      const parsed = JSON.parse(listingImportText);
      setStatus("Importing shared listings...");

      const imported = await importCentralDemoListings(parsed);

      setListingImportText("");
      await loadAll();
      setStatus(`Imported ${imported.length} listings into central storage.`);
    } catch (error) {
      setStatus(error instanceof Error ? error.message : "Listing import failed.");
    }
  }

  async function handleSaveLead() {
    try {
      if (!leadForm.customer_name.trim() && !leadForm.phone.trim()) {
        setStatus("Lead needs at least a name or phone/contact.");
        return;
      }

      setStatus("Saving lead...");

      await saveCentralDemoLead({
        ...leadForm,
        source: "admin_manual_input",
        payload: {
          createdFrom: "/demo-admin-data-tools",
        },
      });

      setLeadForm(initialLeadForm);
      await loadAll();
      setStatus("Lead saved to central storage.");
    } catch (error) {
      setStatus(error instanceof Error ? error.message : "Lead save failed.");
    }
  }

  async function handleBulkLeadImport() {
    try {
      const parsedLeads = parseBulkLeadText(leadBulkText);

      if (parsedLeads.length === 0) {
        setStatus("No valid leads found in bulk input.");
        return;
      }

      setStatus(`Importing ${parsedLeads.length} leads...`);

      const imported = await importCentralDemoLeads(parsedLeads);

      setLeadBulkText("");
      await loadAll();
      setStatus(`Imported ${imported.length} leads into central storage.`);
    } catch (error) {
      setStatus(error instanceof Error ? error.message : "Bulk lead import failed.");
    }
  }

  return (
    <main className="min-h-screen bg-slate-950 px-4 py-6 text-slate-100">
      <section className="mx-auto max-w-7xl space-y-6">
        <div className="rounded-3xl border border-emerald-400/20 bg-slate-900 p-5 shadow-2xl">
          <p className="text-xs font-black uppercase tracking-[0.28em] text-emerald-300">
            Navaxi AI Central Admin
          </p>

          <h1 className="mt-2 text-3xl font-black tracking-tight md:text-5xl">
            Data Tools: Listings + Leads
          </h1>

          <p className="mt-3 max-w-4xl text-sm font-semibold leading-6 text-slate-300">
            Clean central storage tools for the demo. Listings and leads are kept separate.
            Later, assignments can connect leads/listings to consultants without mixing the data.
          </p>

          <div className="mt-5 flex flex-wrap gap-2">
            <a
              href="/demo-admin"
              className="rounded-full bg-white px-4 py-2 text-xs font-black text-slate-950"
            >
              Back to Demo Admin
            </a>

            <a
              href="/demo-listing"
              className="rounded-full bg-emerald-400 px-4 py-2 text-xs font-black text-slate-950"
            >
              Create Listing
            </a>

            <button
              type="button"
              onClick={loadAll}
              className="rounded-full bg-white/10 px-4 py-2 text-xs font-black text-white ring-1 ring-white/15"
            >
              Refresh Central Data
            </button>
          </div>

          <p className="mt-4 rounded-2xl bg-white/8 px-4 py-3 text-sm font-semibold text-white/75 ring-1 ring-white/10">
            {status}
          </p>
        </div>

        <section className="grid gap-4 md:grid-cols-4">
          <div className="rounded-2xl border border-white/10 bg-white/5 p-4">
            <p className="text-xs font-bold text-slate-400">Shared listings</p>
            <p className="mt-1 text-3xl font-black">{listings.length}</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/5 p-4">
            <p className="text-xs font-bold text-slate-400">Total leads</p>
            <p className="mt-1 text-3xl font-black">{leadStats.total}</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/5 p-4">
            <p className="text-xs font-bold text-slate-400">Assigned leads</p>
            <p className="mt-1 text-3xl font-black">{leadStats.assigned}</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/5 p-4">
            <p className="text-xs font-bold text-slate-400">New leads</p>
            <p className="mt-1 text-3xl font-black">{leadStats.newLeads}</p>
          </div>
        </section>

        <section className="grid gap-6 lg:grid-cols-2">
          <div className="space-y-6">
            <section className="rounded-3xl border border-white/10 bg-slate-900 p-5">
              <p className="text-xs font-black uppercase tracking-[0.2em] text-emerald-300">
                Listings
              </p>

              <h2 className="mt-2 text-2xl font-black">Shared listing export/import</h2>

              <div className="mt-4 grid gap-3 sm:grid-cols-2">
                <button
                  type="button"
                  onClick={() =>
                    downloadJson(`navaxi-shared-listings-${stamp()}.json`, {
                      app: "Navaxi AI Shared Listings Export",
                      exportedAt: new Date().toISOString(),
                      listingCount: listings.length,
                      listings,
                    })
                  }
                  className="rounded-2xl bg-emerald-400 px-4 py-3 text-sm font-black text-slate-950"
                >
                  Download All Shared Listings
                </button>

                <button
                  type="button"
                  onClick={handleImportListings}
                  className="rounded-2xl border border-emerald-300/40 px-4 py-3 text-sm font-black text-emerald-200"
                >
                  Import Listings JSON
                </button>
              </div>

              <textarea
                value={listingImportText}
                onChange={(event) => setListingImportText(event.target.value)}
                placeholder='Paste listings JSON: [{"title":"2BHK Demo","city":"Jamshedpur"}]'
                className="mt-4 h-44 w-full rounded-2xl border border-white/10 bg-slate-950 p-3 font-mono text-xs text-slate-200 outline-none placeholder:text-slate-600"
              />
            </section>

            <section className="rounded-3xl border border-white/10 bg-slate-900 p-5">
              <p className="text-xs font-black uppercase tracking-[0.2em] text-amber-300">
                Bulk Leads
              </p>

              <h2 className="mt-2 text-2xl font-black">Bulk input leads for agents</h2>

              <p className="mt-2 text-sm font-semibold leading-6 text-slate-400">
                Paste JSON or simple comma-separated rows. Format:
                Name, Phone, Requirement, Budget, Location, Assigned Consultant, Notes
              </p>

              <textarea
                value={leadBulkText}
                onChange={(event) => setLeadBulkText(event.target.value)}
                placeholder={`Raj, 98765xxxxx, 2BHK rental, 18000, Sakchi, Amit, urgent\nPriya, 91234xxxxx, PG for women, 8000, Bistupur, Neha, vegetarian`}
                className="mt-4 h-52 w-full rounded-2xl border border-white/10 bg-slate-950 p-3 font-mono text-xs text-slate-200 outline-none placeholder:text-slate-600"
              />

              <button
                type="button"
                onClick={handleBulkLeadImport}
                className="mt-3 rounded-2xl bg-amber-300 px-4 py-3 text-sm font-black text-slate-950"
              >
                Import Bulk Leads
              </button>
            </section>
          </div>

          <div className="space-y-6">
            <section className="rounded-3xl border border-white/10 bg-slate-900 p-5">
              <p className="text-xs font-black uppercase tracking-[0.2em] text-emerald-300">
                Single Lead
              </p>

              <h2 className="mt-2 text-2xl font-black">Add one lead</h2>

              <div className="mt-4 grid gap-3 sm:grid-cols-2">
                {[
                  ["customer_name", "Customer name"],
                  ["phone", "Phone / WhatsApp"],
                  ["requirement", "Requirement"],
                  ["budget", "Budget"],
                  ["preferred_location", "Preferred location"],
                  ["assigned_to", "Assigned consultant"],
                  ["status", "Status"],
                  ["notes", "Notes"],
                ].map(([key, label]) => (
                  <label key={key} className="block">
                    <span className="text-xs font-black uppercase tracking-[0.14em] text-slate-400">
                      {label}
                    </span>
                    <input
                      value={leadForm[key as keyof LeadForm]}
                      onChange={(event) =>
                        setLeadForm((current) => ({
                          ...current,
                          [key]: event.target.value,
                        }))
                      }
                      className="mt-1 w-full rounded-2xl border border-white/10 bg-slate-950 px-4 py-3 text-sm font-semibold text-slate-100 outline-none"
                    />
                  </label>
                ))}
              </div>

              <button
                type="button"
                onClick={handleSaveLead}
                className="mt-4 rounded-2xl bg-emerald-400 px-4 py-3 text-sm font-black text-slate-950"
              >
                Save Lead
              </button>
            </section>

            <section className="rounded-3xl border border-white/10 bg-slate-900 p-5">
              <div className="flex flex-wrap items-center justify-between gap-3">
                <div>
                  <p className="text-xs font-black uppercase tracking-[0.2em] text-emerald-300">
                    Leads
                  </p>
                  <h2 className="mt-2 text-2xl font-black">Central lead desk</h2>
                </div>

                <button
                  type="button"
                  onClick={() =>
                    downloadJson(`navaxi-shared-leads-${stamp()}.json`, {
                      app: "Navaxi AI Shared Leads Export",
                      exportedAt: new Date().toISOString(),
                      leadCount: leads.length,
                      leads,
                    })
                  }
                  className="rounded-2xl border border-emerald-300/40 px-4 py-3 text-xs font-black text-emerald-200"
                >
                  Download Leads JSON
                </button>
              </div>

              <div className="mt-4 grid gap-3">
                {leads.length === 0 ? (
                  <div className="rounded-2xl border border-white/10 bg-white/5 p-4 text-sm font-semibold text-slate-400">
                    No leads yet.
                  </div>
                ) : (
                  leads.slice(0, 8).map((lead) => (
                    <article
                      key={lead.id}
                      className="rounded-2xl border border-white/10 bg-slate-950/70 p-4"
                    >
                      <div className="flex flex-wrap items-start justify-between gap-3">
                        <div>
                          <h3 className="font-black text-slate-100">
                            {lead.customer_name || "Unnamed lead"}
                          </h3>
                          <p className="mt-1 text-sm font-semibold text-slate-400">
                            {lead.phone || "No phone"} ·{" "}
                            {lead.preferred_location || "No location"}
                          </p>
                        </div>

                        <span className="rounded-full bg-emerald-300/10 px-3 py-1 text-xs font-black text-emerald-200">
                          {lead.status}
                        </span>
                      </div>

                      <p className="mt-3 text-sm font-semibold leading-6 text-slate-300">
                        {lead.requirement || "No requirement entered."}
                      </p>

                      <div className="mt-3 grid gap-2 text-xs font-bold text-slate-500 sm:grid-cols-2">
                        <p>Budget: {lead.budget || "-"}</p>
                        <p>Assigned: {lead.assigned_to || "Unassigned"}</p>
                        <p>Source: {lead.source}</p>
                        <p>Created: {new Date(lead.created_at).toLocaleString()}</p>
                      </div>

                      {lead.notes ? (
                        <p className="mt-3 text-xs font-semibold text-slate-500">
                          Notes: {lead.notes}
                        </p>
                      ) : null}
                    </article>
                  ))
                )}
              </div>
            </section>
          </div>
        </section>
      </section>
    </main>
  );
}
'@ | Set-Content -Path $pageFile -Encoding UTF8

Write-Host "Created lib\demoLeadStore.ts"
Write-Host "Created app\demo-admin-data-tools\page.tsx"
Write-Host "Open: http://localhost:3000/demo-admin-data-tools"
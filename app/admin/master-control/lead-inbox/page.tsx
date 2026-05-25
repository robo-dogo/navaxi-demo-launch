"use client";

import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { saveCentralDemoListing } from "@/lib/demoCentralStore";
import {
  demoLeadStatuses,
  fetchCentralDemoLeads,
  updateCentralDemoLead,
  type CentralDemoLead,
  type DemoLeadStatus,
} from "@/lib/demoLeadStore";

type StatusTone = {
  bg: string;
  text: string;
  border: string;
};

const statusTones: Record<DemoLeadStatus, StatusTone> = {
  Raw: { bg: "bg-slate-100", text: "text-slate-700", border: "border-slate-200" },
  "Needs Review": { bg: "bg-amber-100", text: "text-amber-700", border: "border-amber-200" },
  "Needs Verification": { bg: "bg-orange-100", text: "text-orange-700", border: "border-orange-200" },
  Contacted: { bg: "bg-blue-100", text: "text-blue-700", border: "border-blue-200" },
  "Converted To Listing": { bg: "bg-emerald-100", text: "text-emerald-700", border: "border-emerald-200" },
  "Archived / Rejected": { bg: "bg-rose-100", text: "text-rose-700", border: "border-rose-200" },
};

function asPayload(value: unknown): Record<string, unknown> {
  if (!value || typeof value !== "object" || Array.isArray(value)) return {};
  return value as Record<string, unknown>;
}

function readText(value: unknown, fallback = "") {
  if (typeof value !== "string") return fallback;
  const trimmed = value.trim();
  return trimmed.length > 0 ? trimmed : fallback;
}

function readHistory(lead: CentralDemoLead) {
  const payload = asPayload(lead.payload);
  const history = payload.activityHistory;
  if (!Array.isArray(history)) return [] as Record<string, unknown>[];
  return history.filter((item) => item && typeof item === "object") as Record<string, unknown>[];
}

function appendHistory(
  lead: CentralDemoLead,
  eventType: string,
  details: Record<string, unknown>
) {
  const history = readHistory(lead);
  return [
    {
      eventType,
      at: new Date().toISOString(),
      by: "Admin",
      ...details,
    },
    ...history,
  ];
}

export default function LeadInboxPage() {
  const [leads, setLeads] = useState<CentralDemoLead[]>([]);
  const [statusMessage, setStatusMessage] = useState("Loading central leads...");
  const [noteDrafts, setNoteDrafts] = useState<Record<string, string>>({});
  const [busyLeadId, setBusyLeadId] = useState("");

  async function loadLeads() {
    try {
      setStatusMessage("Loading central leads...");
      const rows = await fetchCentralDemoLeads(400);
      setLeads(rows);
      setStatusMessage(`Loaded ${rows.length} leads.`);
    } catch (error) {
      setStatusMessage(error instanceof Error ? error.message : "Could not load leads.");
    }
  }

  useEffect(() => {
    loadLeads();
  }, []);

  const counts = useMemo(() => {
    const byStatus = new Map<string, number>();
    for (const status of demoLeadStatuses) {
      byStatus.set(status, 0);
    }

    for (const lead of leads) {
      const key = demoLeadStatuses.includes(lead.status as DemoLeadStatus)
        ? lead.status
        : "Raw";
      byStatus.set(key, (byStatus.get(key) || 0) + 1);
    }

    return {
      total: leads.length,
      raw: byStatus.get("Raw") || 0,
      needsReview: byStatus.get("Needs Review") || 0,
      needsVerification: byStatus.get("Needs Verification") || 0,
      contacted: byStatus.get("Contacted") || 0,
      converted: byStatus.get("Converted To Listing") || 0,
      archived: byStatus.get("Archived / Rejected") || 0,
    };
  }, [leads]);

  async function handleStatusChange(lead: CentralDemoLead, nextStatus: DemoLeadStatus) {
    setBusyLeadId(lead.id);
    try {
      const history = appendHistory(lead, "status_change", {
        from: lead.status,
        to: nextStatus,
      });

      await updateCentralDemoLead(lead.id, {
        customer_name: lead.customer_name || "",
        phone: lead.phone || "",
        requirement: lead.requirement || "",
        budget: lead.budget || "",
        preferred_location: lead.preferred_location || "",
        assigned_to: lead.assigned_to || "",
        status: nextStatus,
        source: lead.source,
        notes: lead.notes || "",
        payload: {
          ...asPayload(lead.payload),
          activityHistory: history,
        },
      });

      await loadLeads();
    } catch (error) {
      setStatusMessage(error instanceof Error ? error.message : "Could not update lead status.");
    } finally {
      setBusyLeadId("");
    }
  }

  async function handleAddAdminNote(lead: CentralDemoLead) {
    const note = readText(noteDrafts[lead.id]);
    if (!note) return;

    setBusyLeadId(lead.id);
    try {
      const mergedNotes = [readText(lead.notes), note].filter(Boolean).join("\n\n");
      const history = appendHistory(lead, "admin_note", { note });

      await updateCentralDemoLead(lead.id, {
        customer_name: lead.customer_name || "",
        phone: lead.phone || "",
        requirement: lead.requirement || "",
        budget: lead.budget || "",
        preferred_location: lead.preferred_location || "",
        assigned_to: lead.assigned_to || "",
        status: lead.status,
        source: lead.source,
        notes: mergedNotes,
        payload: {
          ...asPayload(lead.payload),
          activityHistory: history,
        },
      });

      setNoteDrafts((current) => ({ ...current, [lead.id]: "" }));
      await loadLeads();
    } catch (error) {
      setStatusMessage(error instanceof Error ? error.message : "Could not save admin note.");
    } finally {
      setBusyLeadId("");
    }
  }

  async function handleConvertToListing(lead: CentralDemoLead) {
    setBusyLeadId(lead.id);
    try {
      const payload = asPayload(lead.payload);
      const listingPayload: Record<string, unknown> = {
        title: readText(lead.requirement, "Converted lead listing"),
        city: readText(lead.preferred_location, "City pending"),
        area: readText(payload.area),
        location: readText(lead.preferred_location),
        price: readText(lead.budget),
        description: readText(lead.notes),
        contactName: readText(lead.customer_name, "Lead Contact"),
        contactPhone: readText(lead.phone),
        status: "Needs Review",
        sourceLeadId: lead.id,
      };

      await saveCentralDemoListing(listingPayload, "Admin Lead Inbox");

      const history = appendHistory(lead, "converted_to_listing", {
        listingTitle: listingPayload.title,
      });

      await updateCentralDemoLead(lead.id, {
        customer_name: lead.customer_name || "",
        phone: lead.phone || "",
        requirement: lead.requirement || "",
        budget: lead.budget || "",
        preferred_location: lead.preferred_location || "",
        assigned_to: lead.assigned_to || "",
        status: "Converted To Listing",
        source: lead.source,
        notes: lead.notes || "",
        payload: {
          ...payload,
          convertedAt: new Date().toISOString(),
          activityHistory: history,
        },
      });

      await loadLeads();
    } catch (error) {
      setStatusMessage(error instanceof Error ? error.message : "Could not convert lead to listing.");
    } finally {
      setBusyLeadId("");
    }
  }

  return (
    <main className="min-h-screen bg-gray-950 px-4 py-8 text-white">
      <div className="mx-auto max-w-7xl space-y-6">
        <section className="flex flex-wrap items-center justify-between gap-2">
          <div>
            <p className="text-sm font-semibold text-blue-300">Master Control</p>
            <h1 className="text-3xl font-bold">Admin Lead Inbox</h1>
            <p className="mt-2 max-w-4xl text-sm text-gray-300">
              Central raw leads desk for triage, verification, notes, and conversion to listing.
            </p>
          </div>
          <div className="flex flex-wrap gap-2">
            <Link
              href="/admin/master-control"
              className="rounded-xl border border-white/20 bg-white/10 px-4 py-2 text-sm font-semibold hover:bg-white/20"
            >
              Back to Master Control
            </Link>
            <button
              type="button"
              onClick={loadLeads}
              className="rounded-xl border border-white/20 bg-white/10 px-4 py-2 text-sm font-semibold hover:bg-white/20"
            >
              Refresh Leads
            </button>
          </div>
        </section>

        <section className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4 xl:grid-cols-7">
          <div className="rounded-2xl border border-white/10 bg-white/10 p-4">
            <p className="text-xs text-gray-300">Total</p>
            <p className="mt-1 text-2xl font-black">{counts.total}</p>
          </div>
          <div className="rounded-2xl border border-white/10 bg-white/10 p-4">
            <p className="text-xs text-gray-300">Raw</p>
            <p className="mt-1 text-2xl font-black">{counts.raw}</p>
          </div>
          <div className="rounded-2xl border border-white/10 bg-white/10 p-4">
            <p className="text-xs text-gray-300">Needs Review</p>
            <p className="mt-1 text-2xl font-black">{counts.needsReview}</p>
          </div>
          <div className="rounded-2xl border border-white/10 bg-white/10 p-4">
            <p className="text-xs text-gray-300">Needs Verification</p>
            <p className="mt-1 text-2xl font-black">{counts.needsVerification}</p>
          </div>
          <div className="rounded-2xl border border-white/10 bg-white/10 p-4">
            <p className="text-xs text-gray-300">Contacted</p>
            <p className="mt-1 text-2xl font-black">{counts.contacted}</p>
          </div>
          <div className="rounded-2xl border border-white/10 bg-white/10 p-4">
            <p className="text-xs text-gray-300">Converted</p>
            <p className="mt-1 text-2xl font-black">{counts.converted}</p>
          </div>
          <div className="rounded-2xl border border-white/10 bg-white/10 p-4">
            <p className="text-xs text-gray-300">Archived / Rejected</p>
            <p className="mt-1 text-2xl font-black">{counts.archived}</p>
          </div>
        </section>

        <section className="rounded-2xl border border-blue-400/30 bg-blue-400/10 p-4 text-sm text-blue-100">
          {statusMessage}
        </section>

        <section className="space-y-4">
          {leads.length === 0 ? (
            <div className="rounded-2xl border border-white/10 bg-white/10 p-6 text-sm text-gray-300">
              No leads found in shared storage.
            </div>
          ) : (
            leads.map((lead) => {
              const status = demoLeadStatuses.includes(lead.status as DemoLeadStatus)
                ? (lead.status as DemoLeadStatus)
                : "Raw";
              const tone = statusTones[status];
              const history = readHistory(lead);
              const isBusy = busyLeadId === lead.id;

              return (
                <article key={lead.id} className="rounded-2xl border border-white/10 bg-white/10 p-4">
                  <div className="flex flex-col gap-4 lg:flex-row lg:items-start lg:justify-between">
                    <div className="min-w-0 flex-1">
                      <div className="flex flex-wrap items-center gap-2">
                        <p className="font-mono text-xs text-gray-400">{lead.id}</p>
                        <span
                          className={`rounded-full border px-3 py-1 text-xs font-bold ${tone.bg} ${tone.text} ${tone.border}`}
                        >
                          {status}
                        </span>
                      </div>

                      <h2 className="mt-2 text-xl font-bold">{lead.customer_name || "Unnamed lead"}</h2>
                      <p className="mt-1 text-sm text-gray-400">
                        {lead.phone || "No phone"} · {lead.preferred_location || "No location"}
                      </p>
                      <p className="mt-2 text-sm text-gray-300">
                        Requirement: {lead.requirement || "No requirement"}
                      </p>

                      {lead.notes ? (
                        <p className="mt-2 whitespace-pre-wrap text-sm leading-6 text-gray-300">{lead.notes}</p>
                      ) : null}
                    </div>

                    <div className="w-full rounded-xl bg-black/30 p-4 text-sm lg:w-[340px]">
                      <p className="text-gray-400">Source</p>
                      <p className="font-semibold">{lead.source}</p>

                      <p className="mt-3 text-gray-400">Assigned To</p>
                      <p className="font-semibold">{lead.assigned_to || "Unassigned"}</p>

                      <p className="mt-3 text-gray-400">Budget</p>
                      <p className="font-semibold">{lead.budget || "-"}</p>

                      <p className="mt-3 text-gray-400">Created</p>
                      <p className="font-semibold">{new Date(lead.created_at).toLocaleString()}</p>
                    </div>
                  </div>

                  <div className="mt-4 grid gap-3 lg:grid-cols-[1fr_auto] lg:items-end">
                    <label className="block">
                      <span className="text-xs font-black uppercase tracking-[0.14em] text-gray-400">
                        Add Admin Note
                      </span>
                      <textarea
                        value={noteDrafts[lead.id] || ""}
                        onChange={(event) =>
                          setNoteDrafts((current) => ({ ...current, [lead.id]: event.target.value }))
                        }
                        rows={2}
                        className="mt-1 w-full rounded-xl border border-white/20 bg-black/40 px-3 py-2 text-sm text-white outline-none"
                      />
                    </label>

                    <div className="flex flex-wrap gap-2">
                      <select
                        value={status}
                        disabled={isBusy}
                        onChange={(event) =>
                          handleStatusChange(lead, event.target.value as DemoLeadStatus)
                        }
                        className="rounded-xl border border-white/20 bg-black/40 px-3 py-2 text-sm font-semibold text-white"
                      >
                        {demoLeadStatuses.map((item) => (
                          <option key={item} value={item}>
                            {item}
                          </option>
                        ))}
                      </select>

                      <button
                        type="button"
                        disabled={isBusy}
                        onClick={() => handleAddAdminNote(lead)}
                        className="rounded-xl bg-white/10 px-3 py-2 text-sm font-semibold hover:bg-white/20 disabled:opacity-60"
                      >
                        Save Note
                      </button>

                      <button
                        type="button"
                        disabled={isBusy || status === "Converted To Listing"}
                        onClick={() => handleConvertToListing(lead)}
                        className="rounded-xl bg-emerald-500 px-3 py-2 text-sm font-semibold text-white hover:bg-emerald-600 disabled:opacity-60"
                      >
                        Convert To Listing
                      </button>
                    </div>
                  </div>

                  <div className="mt-4 rounded-xl border border-white/10 bg-black/20 p-3">
                    <p className="text-xs font-black uppercase tracking-[0.14em] text-gray-400">Activity History</p>
                    {history.length === 0 ? (
                      <p className="mt-2 text-xs text-gray-400">No activity entries yet.</p>
                    ) : (
                      <div className="mt-2 space-y-2">
                        {history.slice(0, 5).map((item, index) => (
                          <div key={`${lead.id}-history-${index}`} className="rounded-lg bg-black/30 px-3 py-2 text-xs">
                            <p className="font-semibold text-gray-200">{readText(item.eventType, "event")}</p>
                            <p className="mt-1 text-gray-400">{readText(item.at)}</p>
                          </div>
                        ))}
                      </div>
                    )}
                  </div>
                </article>
              );
            })
          )}
        </section>
      </div>
    </main>
  );
}

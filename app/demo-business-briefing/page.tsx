"use client";

import { useEffect, useMemo, useState } from "react";
import DemoWorkspaceNav from "@/components/DemoWorkspaceNav";
import { fetchCentralDemoListings, type CentralDemoListing } from "@/lib/demoCentralStore";
import { fetchCentralDemoLeads, type CentralDemoLead } from "@/lib/demoLeadStore";
import { fetchDemoEvents, summarizeDemoEvents, type DemoEventRow } from "@/lib/demoEventStore";

function countBy<T>(items: T[], getKey: (item: T) => string | null | undefined) {
  const map = new Map<string, number>();

  for (const item of items) {
    const key = getKey(item);

    if (!key) continue;

    map.set(key, (map.get(key) || 0) + 1);
  }

  return Array.from(map.entries())
    .map(([name, count]) => ({ name, count }))
    .sort((a, b) => b.count - a.count);
}

function payloadText(listing: CentralDemoListing) {
  return JSON.stringify(listing.payload || {}).toLowerCase();
}

export default function DemoBusinessBriefingPage() {
  const [listings, setListings] = useState<CentralDemoListing[]>([]);
  const [leads, setLeads] = useState<CentralDemoLead[]>([]);
  const [events, setEvents] = useState<DemoEventRow[]>([]);
  const [status, setStatus] = useState("Business briefing ready.");

  async function loadBriefing() {
    try {
      setStatus("Loading business briefing data...");

      const [listingRows, leadRows, eventRows] = await Promise.all([
        fetchCentralDemoListings(),
        fetchCentralDemoLeads(),
        fetchDemoEvents(),
      ]);

      setListings(listingRows);
      setLeads(leadRows);
      setEvents(eventRows);
      setStatus(
        `Loaded ${listingRows.length} listings, ${leadRows.length} leads, and ${eventRows.length} behavior events.`
      );
    } catch (error) {
      setStatus(error instanceof Error ? error.message : "Could not load briefing.");
    }
  }

  useEffect(() => {
    loadBriefing();
  }, []);

  const briefing = useMemo(() => {
    const eventSummary = summarizeDemoEvents(events);
    const cityCounts = countBy(listings, (listing) => listing.city || "City not provided");
    const leadLocationCounts = countBy(leads, (lead) => lead.preferred_location || "Location not provided");

    const luxuryCount = listings.filter((listing) => {
      const text = `${listing.title || ""} ${listing.city || ""} ${payloadText(listing)}`;
      return (
        text.includes("luxury") ||
        text.includes("premium") ||
        text.includes("villa") ||
        text.includes("bungalow")
      );
    }).length;

    const assignedLeads = leads.filter((lead) => Boolean(lead.assigned_to)).length;
    const newLeads = leads.filter((lead) => lead.status === "new").length;

    return {
      totalListings: listings.length,
      totalLeads: leads.length,
      luxuryCount,
      assignedLeads,
      newLeads,
      cityCounts,
      leadLocationCounts,
      eventSummary,
    };
  }, [listings, leads, events]);

  return (
    <main className="min-h-screen bg-slate-950 px-4 py-6 text-white">
      <DemoWorkspaceNav />

      <section className="mx-auto max-w-7xl space-y-6">
        <div className="rounded-3xl border border-amber-300/20 bg-slate-900 p-5 shadow-2xl">
          <p className="text-xs font-black uppercase tracking-[0.3em] text-amber-300">
            Admin Business Briefing
          </p>

          <h1 className="mt-2 text-3xl font-black tracking-tight md:text-5xl">
            Quick Visual Business Scope
          </h1>

          <p className="mt-3 max-w-4xl text-sm font-semibold leading-6 text-slate-300">
            A meeting-friendly control board for one-on-one discussions, team reviews,
            board-style briefings, and business potential conversations.
          </p>

          <div className="mt-5 flex flex-wrap gap-2">
            <button
              type="button"
              onClick={loadBriefing}
              className="rounded-full bg-amber-300 px-4 py-2 text-xs font-black text-slate-950"
            >
              Refresh Briefing
            </button>

            <a
              href="/demo-analytics"
              className="rounded-full bg-emerald-300 px-4 py-2 text-xs font-black text-slate-950"
            >
              Open Analytics
            </a>

            <a
              href="/demo-admin"
              className="rounded-full bg-white/10 px-4 py-2 text-xs font-black text-white ring-1 ring-white/15"
            >
              Back to Admin
            </a>
          </div>

          <p className="mt-4 rounded-2xl bg-white/8 px-4 py-3 text-sm font-semibold text-white/75 ring-1 ring-white/10">
            {status}
          </p>
        </div>

        <section className="grid gap-4 md:grid-cols-5">
          <div className="rounded-3xl border border-white/10 bg-white/5 p-5">
            <p className="text-3xl">ðŸ—ï¸</p>
            <p className="mt-3 text-xs font-black uppercase tracking-[0.18em] text-slate-400">
              Inventory
            </p>
            <p className="mt-1 text-4xl font-black">{briefing.totalListings}</p>
          </div>

          <div className="rounded-3xl border border-white/10 bg-white/5 p-5">
            <p className="text-3xl">ðŸ™ï¸</p>
            <p className="mt-3 text-xs font-black uppercase tracking-[0.18em] text-slate-400">
              Luxury / Premium
            </p>
            <p className="mt-1 text-4xl font-black">{briefing.luxuryCount}</p>
          </div>

          <div className="rounded-3xl border border-white/10 bg-white/5 p-5">
            <p className="text-3xl">ðŸ“‹</p>
            <p className="mt-3 text-xs font-black uppercase tracking-[0.18em] text-slate-400">
              Leads
            </p>
            <p className="mt-1 text-4xl font-black">{briefing.totalLeads}</p>
          </div>

          <div className="rounded-3xl border border-white/10 bg-white/5 p-5">
            <p className="text-3xl">ðŸ‘·</p>
            <p className="mt-3 text-xs font-black uppercase tracking-[0.18em] text-slate-400">
              Assigned Leads
            </p>
            <p className="mt-1 text-4xl font-black">{briefing.assignedLeads}</p>
          </div>

          <div className="rounded-3xl border border-white/10 bg-white/5 p-5">
            <p className="text-3xl">ðŸ“¡</p>
            <p className="mt-3 text-xs font-black uppercase tracking-[0.18em] text-slate-400">
              Behavior Events
            </p>
            <p className="mt-1 text-4xl font-black">{briefing.eventSummary.totalEvents}</p>
          </div>
        </section>

        <section className="grid gap-6 lg:grid-cols-3">
          <div className="rounded-3xl border border-white/10 bg-slate-900 p-5">
            <h2 className="text-2xl font-black">Inventory by city</h2>

            <div className="mt-4 grid gap-3">
              {briefing.cityCounts.slice(0, 8).map((item) => (
                <div key={item.name} className="rounded-2xl bg-slate-950/70 p-4 ring-1 ring-white/10">
                  <div className="flex items-center justify-between gap-3">
                    <p className="font-black text-slate-100">{item.name}</p>
                    <p className="text-2xl font-black text-emerald-200">{item.count}</p>
                  </div>
                </div>
              ))}
            </div>
          </div>

          <div className="rounded-3xl border border-white/10 bg-slate-900 p-5">
            <h2 className="text-2xl font-black">Lead demand</h2>

            <div className="mt-4 grid gap-3">
              {briefing.leadLocationCounts.slice(0, 8).map((item) => (
                <div key={item.name} className="rounded-2xl bg-slate-950/70 p-4 ring-1 ring-white/10">
                  <div className="flex items-center justify-between gap-3">
                    <p className="font-black text-slate-100">{item.name}</p>
                    <p className="text-2xl font-black text-amber-200">{item.count}</p>
                  </div>
                </div>
              ))}
            </div>
          </div>

          <div className="rounded-3xl border border-white/10 bg-slate-900 p-5">
            <h2 className="text-2xl font-black">Intent pulse</h2>

            <div className="mt-4 grid gap-3">
              {briefing.eventSummary.byIntent.slice(0, 8).map((item) => (
                <div key={item.name} className="rounded-2xl bg-slate-950/70 p-4 ring-1 ring-white/10">
                  <div className="flex items-center justify-between gap-3">
                    <p className="font-black capitalize text-slate-100">
                      {item.name.replaceAll("_", " ")}
                    </p>
                    <p className="text-2xl font-black text-sky-200">{item.count}</p>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </section>

        <section className="rounded-3xl border border-emerald-300/20 bg-emerald-300/10 p-5">
          <h2 className="text-2xl font-black text-emerald-100">Briefing purpose</h2>
          <p className="mt-3 max-w-5xl text-sm font-semibold leading-6 text-emerald-50/80">
            This page is the first version of the adminâ€™s boardroom reference: inventory,
            demand, workforce assignment, user behavior, and intent signal at a glance. Later it
            can become the visual Control Room with maps, pictographic construction-style icons,
            service modules, hotels, consultants, and project/build activity.
          </p>
        </section>
      </section>
    </main>
  );
}

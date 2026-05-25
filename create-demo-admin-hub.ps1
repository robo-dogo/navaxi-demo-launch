$ErrorActionPreference = "Stop"

$root = Get-Location

$pageDir = Join-Path $root "app\demo-admin-hub"
$pageFile = Join-Path $pageDir "page.tsx"

New-Item -ItemType Directory -Force -Path $pageDir | Out-Null

@'
"use client";

import { useEffect, useMemo, useState } from "react";
import DemoWorkspaceNav from "@/components/DemoWorkspaceNav";
import { fetchCentralDemoListings, type CentralDemoListing } from "@/lib/demoCentralStore";
import { fetchCentralDemoLeads, type CentralDemoLead } from "@/lib/demoLeadStore";
import { fetchDemoEvents, summarizeDemoEvents, type DemoEventRow } from "@/lib/demoEventStore";

type HubCard = {
  title: string;
  label: string;
  href: string;
  icon: string;
  description: string;
  tone: "emerald" | "amber" | "sky" | "orange" | "slate";
};

const hubCards: HubCard[] = [
  {
    title: "Listing Desk",
    label: "Inventory",
    href: "/demo-admin",
    icon: "🏗️",
    description: "Review shared property inventory, recent listing activity, and top listing signals.",
    tone: "emerald",
  },
  {
    title: "Lead Desk",
    label: "Demand",
    href: "/demo-admin-data-tools",
    icon: "📋",
    description: "Add, bulk import, assign, and export customer or business leads.",
    tone: "amber",
  },
  {
    title: "Analytics Board",
    label: "Intent",
    href: "/demo-analytics",
    icon: "📡",
    description: "See behavior events, page attention, intent signals, and journey movement.",
    tone: "sky",
  },
  {
    title: "Business Briefing",
    label: "Meeting View",
    href: "/demo-business-briefing",
    icon: "🏙️",
    description: "Quick boardroom-style visual reference for inventory, leads, demand, and scope.",
    tone: "orange",
  },
  {
    title: "Data Vault",
    label: "Backup",
    href: "/demo-vault",
    icon: "🧰",
    description: "View shared demo listings, local fallback listings, and saved demo inventory.",
    tone: "slate",
  },
  {
    title: "Create Listing",
    label: "Intake",
    href: "/demo-listing",
    icon: "🚧",
    description: "Open the listing journey to add new property supply into the shared workspace.",
    tone: "emerald",
  },
  {
    title: "Fullscreen Workspace",
    label: "Presentation",
    href: "/demo-fullscreen",
    icon: "🖥️",
    description: "Open the immersive command-center view for demos and shared browsing.",
    tone: "sky",
  },
  {
    title: "Readiness Gate",
    label: "Pre-flight",
    href: "/demo-readiness",
    icon: "✅",
    description: "Check central storage, key links, demo status, and deployment readiness.",
    tone: "amber",
  },
];

function toneClasses(tone: HubCard["tone"]) {
  if (tone === "emerald") return "border-emerald-300/25 bg-emerald-300/10 text-emerald-100";
  if (tone === "amber") return "border-amber-300/25 bg-amber-300/10 text-amber-100";
  if (tone === "sky") return "border-sky-300/25 bg-sky-300/10 text-sky-100";
  if (tone === "orange") return "border-orange-300/25 bg-orange-300/10 text-orange-100";
  return "border-white/10 bg-white/5 text-white";
}

function countLuxuryListings(listings: CentralDemoListing[]) {
  return listings.filter((listing) => {
    const text = `${listing.title || ""} ${listing.city || ""} ${JSON.stringify(
      listing.payload || {}
    )}`.toLowerCase();

    return (
      text.includes("luxury") ||
      text.includes("premium") ||
      text.includes("villa") ||
      text.includes("bungalow")
    );
  }).length;
}

function countAssignedLeads(leads: CentralDemoLead[]) {
  return leads.filter((lead) => Boolean(lead.assigned_to)).length;
}

export default function DemoAdminHubPage() {
  const [listings, setListings] = useState<CentralDemoListing[]>([]);
  const [leads, setLeads] = useState<CentralDemoLead[]>([]);
  const [events, setEvents] = useState<DemoEventRow[]>([]);
  const [status, setStatus] = useState("Admin Domain Hub ready.");

  async function loadHubData() {
    try {
      setStatus("Loading control-room summary...");

      const [listingRows, leadRows, eventRows] = await Promise.all([
        fetchCentralDemoListings(),
        fetchCentralDemoLeads(),
        fetchDemoEvents(),
      ]);

      setListings(listingRows);
      setLeads(leadRows);
      setEvents(eventRows);
      setStatus(
        `Loaded ${listingRows.length} listings, ${leadRows.length} leads, and ${eventRows.length} events.`
      );
    } catch (error) {
      setStatus(error instanceof Error ? error.message : "Could not load admin hub data.");
    }
  }

  useEffect(() => {
    loadHubData();
  }, []);

  const summary = useMemo(() => {
    const eventSummary = summarizeDemoEvents(events);

    return {
      listings: listings.length,
      leads: leads.length,
      luxury: countLuxuryListings(listings),
      assignedLeads: countAssignedLeads(leads),
      events: eventSummary.totalEvents,
      sessions: eventSummary.uniqueSessions,
      topIntent: eventSummary.byIntent[0]?.name || "unknown",
    };
  }, [listings, leads, events]);

  return (
    <main className="min-h-screen bg-slate-950 px-4 py-6 text-white">
      <DemoWorkspaceNav />

      <section className="mx-auto max-w-7xl space-y-6">
        <div className="overflow-hidden rounded-[2rem] border border-amber-300/20 bg-slate-900 shadow-2xl">
          <div className="border-b border-white/10 bg-[linear-gradient(135deg,rgba(251,191,36,0.18),rgba(16,185,129,0.12),rgba(15,23,42,0.6))] p-5">
            <div className="flex flex-wrap items-start justify-between gap-4">
              <div>
                <p className="text-xs font-black uppercase tracking-[0.32em] text-amber-300">
                  Navaxi Admin Domain
                </p>

                <h1 className="mt-2 text-3xl font-black tracking-tight md:text-5xl">
                  Control Room Hub
                </h1>

                <p className="mt-3 max-w-4xl text-sm font-semibold leading-6 text-slate-200/80">
                  A clear admin front-door for business operation, data control, intent analytics,
                  and meeting-ready business visibility.
                </p>
              </div>

              <button
                type="button"
                onClick={loadHubData}
                className="rounded-full bg-amber-300 px-4 py-2 text-xs font-black text-slate-950 shadow-lg"
              >
                Refresh Control Room
              </button>
            </div>

            <p className="mt-4 rounded-2xl bg-slate-950/40 px-4 py-3 text-sm font-semibold text-white/75 ring-1 ring-white/10">
              {status}
            </p>
          </div>

          <div className="grid gap-3 p-5 md:grid-cols-3 lg:grid-cols-6">
            <div className="rounded-2xl border border-white/10 bg-slate-950/70 p-4">
              <p className="text-xs font-black uppercase tracking-[0.18em] text-slate-400">
                Listings
              </p>
              <p className="mt-1 text-3xl font-black">{summary.listings}</p>
            </div>

            <div className="rounded-2xl border border-white/10 bg-slate-950/70 p-4">
              <p className="text-xs font-black uppercase tracking-[0.18em] text-slate-400">
                Leads
              </p>
              <p className="mt-1 text-3xl font-black">{summary.leads}</p>
            </div>

            <div className="rounded-2xl border border-white/10 bg-slate-950/70 p-4">
              <p className="text-xs font-black uppercase tracking-[0.18em] text-slate-400">
                Premium
              </p>
              <p className="mt-1 text-3xl font-black">{summary.luxury}</p>
            </div>

            <div className="rounded-2xl border border-white/10 bg-slate-950/70 p-4">
              <p className="text-xs font-black uppercase tracking-[0.18em] text-slate-400">
                Assigned
              </p>
              <p className="mt-1 text-3xl font-black">{summary.assignedLeads}</p>
            </div>

            <div className="rounded-2xl border border-white/10 bg-slate-950/70 p-4">
              <p className="text-xs font-black uppercase tracking-[0.18em] text-slate-400">
                Events
              </p>
              <p className="mt-1 text-3xl font-black">{summary.events}</p>
            </div>

            <div className="rounded-2xl border border-white/10 bg-slate-950/70 p-4">
              <p className="text-xs font-black uppercase tracking-[0.18em] text-slate-400">
                Sessions
              </p>
              <p className="mt-1 text-3xl font-black">{summary.sessions}</p>
            </div>
          </div>
        </div>

        <section className="grid gap-4 md:grid-cols-2 xl:grid-cols-4">
          {hubCards.map((card) => (
            <a
              key={card.href}
              href={card.href}
              className={`group rounded-[1.75rem] border p-5 shadow-xl transition hover:-translate-y-0.5 hover:shadow-2xl ${toneClasses(
                card.tone
              )}`}
            >
              <div className="flex items-start justify-between gap-4">
                <div className="grid h-14 w-14 place-items-center rounded-2xl bg-slate-950/50 text-3xl ring-1 ring-white/10">
                  {card.icon}
                </div>

                <span className="rounded-full bg-slate-950/60 px-3 py-1 text-[10px] font-black uppercase tracking-[0.16em] text-white/70">
                  {card.label}
                </span>
              </div>

              <h2 className="mt-5 text-2xl font-black text-white">{card.title}</h2>

              <p className="mt-3 min-h-[4.5rem] text-sm font-semibold leading-6 text-white/65">
                {card.description}
              </p>

              <div className="mt-4 inline-flex rounded-full bg-white px-4 py-2 text-xs font-black text-slate-950 transition group-hover:bg-amber-300">
                Enter Section →
              </div>
            </a>
          ))}
        </section>

        <section className="grid gap-6 lg:grid-cols-[1.1fr_0.9fr]">
          <div className="rounded-[2rem] border border-white/10 bg-slate-900 p-5">
            <p className="text-xs font-black uppercase tracking-[0.24em] text-emerald-300">
              Admin Map
            </p>

            <h2 className="mt-2 text-2xl font-black">Office-room metaphor, without chaos</h2>

            <div className="mt-5 grid gap-3 sm:grid-cols-2">
              {[
                ["🏗️", "Listing Desk", "Property supply, verification readiness, inventory quality."],
                ["📋", "Lead Desk", "Demand intake, follow-up readiness, consultant handoff."],
                ["📡", "Analytics Board", "Behavior, intent, conversion, attention signals."],
                ["🏙️", "Briefing Room", "Meeting-ready business scope and potential."],
              ].map(([icon, title, body]) => (
                <div key={title} className="rounded-2xl bg-slate-950/70 p-4 ring-1 ring-white/10">
                  <p className="text-3xl">{icon}</p>
                  <h3 className="mt-3 font-black text-white">{title}</h3>
                  <p className="mt-2 text-sm font-semibold leading-6 text-slate-400">{body}</p>
                </div>
              ))}
            </div>
          </div>

          <div className="rounded-[2rem] border border-amber-300/20 bg-amber-300/10 p-5">
            <p className="text-xs font-black uppercase tracking-[0.24em] text-amber-200">
              Current Intent Pulse
            </p>

            <h2 className="mt-2 text-2xl font-black text-amber-50">
              {summary.topIntent.replaceAll("_", " ")}
            </h2>

            <p className="mt-3 text-sm font-semibold leading-6 text-amber-50/75">
              This is the early intent signal from the demo event log. As the team browses,
              lists, filters, shares, and adds leads, the platform starts forming a clearer
              business intelligence picture.
            </p>

            <a
              href="/demo-analytics"
              className="mt-5 inline-flex rounded-full bg-amber-300 px-4 py-2 text-xs font-black text-slate-950"
            >
              Open Intent Analytics
            </a>
          </div>
        </section>
      </section>
    </main>
  );
}
'@ | Set-Content -Path $pageFile -Encoding UTF8

Write-Host "Created app\demo-admin-hub\page.tsx"
Write-Host "Open: http://localhost:3000/demo-admin-hub"
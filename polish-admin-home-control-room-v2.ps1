$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\demo-admin-hub\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.admin-home-polish-v2-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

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
  tone: "sky" | "slate";
};

type StatCard = {
  label: string;
  value: number | string;
  movement: "up" | "down";
  helper: string;
};

const hubCards: HubCard[] = [
  {
    title: "Listing Desk",
    label: "Inventory",
    href: "/demo-admin-listings",
    icon: "SITE",
    description: "Review shared property inventory, listing readiness, city spread, and activity signals.",
    tone: "sky",
  },
  {
    title: "Lead Desk",
    label: "Demand",
    href: "/demo-admin-data-tools",
    icon: "LEAD",
    description: "Add leads, bulk import leads, export lead data, and prepare consultant handoff.",
    tone: "sky",
  },
  {
    title: "Analytics Board",
    label: "Intent",
    href: "/demo-analytics",
    icon: "SCAN",
    description: "Read behavior events, page attention, intent signals, and journey movement.",
    tone: "sky",
  },
  {
    title: "Business Briefing",
    label: "Meeting",
    href: "/demo-business-briefing",
    icon: "BRIEF",
    description: "Open the boardroom-style quick reference for inventory, leads, demand, and scope.",
    tone: "sky",
  },
  {
    title: "Data Vault",
    label: "Backup",
    href: "/demo-vault",
    icon: "VAULT",
    description: "View shared demo listings, local fallback listings, and saved demo inventory.",
    tone: "sky",
  },
  {
    title: "Create Listing",
    label: "Intake",
    href: "/demo-listing",
    icon: "POST",
    description: "Open the listing journey and add new property supply into the shared workspace.",
    tone: "sky",
  },
  {
    title: "Fullscreen Workspace",
    label: "Present",
    href: "/demo-fullscreen",
    icon: "FULL",
    description: "Open the immersive workspace mode for demos, walkthroughs, and shared browsing.",
    tone: "sky",
  },
  {
    title: "Readiness Gate",
    label: "Check",
    href: "/demo-readiness",
    icon: "CHECK",
    description: "Check central storage, key links, demo status, and deployment readiness.",
    tone: "sky",
  },
];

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

function cardClasses(tone: HubCard["tone"]) {
  if (tone === "sky") {
    return "border-sky-200 bg-sky-300 text-slate-950";
  }

  return "border-slate-200 bg-slate-100 text-slate-950";
}

export default function DemoAdminHubPage() {
  const [listings, setListings] = useState<CentralDemoListing[]>([]);
  const [leads, setLeads] = useState<CentralDemoLead[]>([]);
  const [events, setEvents] = useState<DemoEventRow[]>([]);
  const [status, setStatus] = useState("Admin Home ready.");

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
      setStatus(error instanceof Error ? error.message : "Could not load admin home data.");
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
      unassignedLeads: Math.max(leads.length - countAssignedLeads(leads), 0),
      events: eventSummary.totalEvents,
      sessions: eventSummary.uniqueSessions,
      topIntent: eventSummary.byIntent[0]?.name || "unknown",
    };
  }, [listings, leads, events]);

  const statCards: StatCard[] = [
    {
      label: "Listings",
      value: summary.listings,
      movement: "up",
      helper: "Inventory",
    },
    {
      label: "Leads",
      value: summary.leads,
      movement: "up",
      helper: "Demand",
    },
    {
      label: "Premium",
      value: summary.luxury,
      movement: summary.luxury > 0 ? "up" : "down",
      helper: "Luxury",
    },
    {
      label: "Assigned",
      value: summary.assignedLeads,
      movement: summary.assignedLeads > 0 ? "up" : "down",
      helper: "Handoff",
    },
    {
      label: "Events",
      value: summary.events,
      movement: "up",
      helper: "Tracking",
    },
    {
      label: "Sessions",
      value: summary.sessions,
      movement: "up",
      helper: "Traffic",
    },
    {
      label: "Open Leads",
      value: summary.unassignedLeads,
      movement: summary.unassignedLeads > 0 ? "down" : "up",
      helper: "Needs work",
    },
    {
      label: "Intent",
      value: summary.topIntent.replaceAll("_", " ").slice(0, 10),
      movement: summary.topIntent === "unknown" ? "down" : "up",
      helper: "Signal",
    },
  ];

  return (
    <main className="min-h-screen bg-slate-950 px-3 py-4 text-white sm:px-4 md:px-6">
      <DemoWorkspaceNav />

      <section className="mx-auto max-w-7xl space-y-4 pb-20">
        <section className="rounded-[1.6rem] border border-orange-300/30 bg-slate-900 p-3 shadow-2xl md:p-4">
          <div className="grid gap-3 md:grid-cols-[1fr_13rem]">
            <div className="rounded-[1.25rem] bg-slate-950/70 p-4 ring-1 ring-white/10">
              <p className="text-[10px] font-black uppercase tracking-[0.28em] text-orange-300">
                Navaxi Admin Domain
              </p>

              <h1 className="mt-2 text-2xl font-black tracking-tight text-white md:text-4xl">
                Admin Home / Control Room
              </h1>

              <p className="mt-2 max-w-4xl text-sm font-semibold leading-6 text-slate-300">
                Main control desk for inventory, leads, analytics, data tools, briefing, and
                demo readiness.
              </p>
            </div>

            <div className="rounded-[1.25rem] bg-orange-950/70 p-3 ring-1 ring-orange-300/30">
              <p className="mb-2 text-[10px] font-black uppercase tracking-[0.22em] text-yellow-200">
                Buttons
              </p>

              <div className="grid gap-2">
                <button
                  type="button"
                  onClick={loadHubData}
                  className="rounded-xl bg-yellow-300 px-3 py-2 text-xs font-black text-slate-950"
                >
                  Refresh
                </button>

                <a
                  href="/demo-fullscreen"
                  className="rounded-xl bg-white px-3 py-2 text-center text-xs font-black text-slate-950"
                >
                  Fullscreen
                </a>

                <a
                  href="/demo-readiness"
                  className="rounded-xl bg-white/10 px-3 py-2 text-center text-xs font-black text-white ring-1 ring-white/15"
                >
                  Readiness
                </a>
              </div>
            </div>
          </div>

          <div className="mt-3 rounded-[1.25rem] bg-orange-950/55 p-3 ring-1 ring-orange-300/20">
            <p className="text-[10px] font-black uppercase tracking-[0.22em] text-yellow-200">
              Message
            </p>
            <p className="mt-1 text-sm font-bold leading-5 text-yellow-100">
              {status}
            </p>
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
                  <p className="line-clamp-1 text-[9px] font-black uppercase tracking-[0.12em] sm:text-[10px]">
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

                <p className="line-clamp-1 text-xl font-black sm:text-2xl md:text-3xl">
                  {card.value}
                </p>

                <p className="line-clamp-1 text-[9px] font-bold text-yellow-100/70 sm:text-[10px]">
                  {card.helper}
                </p>
              </div>
            </article>
          ))}
        </section>

        <section className="grid grid-cols-2 gap-3 md:grid-cols-3">
          {hubCards.map((card) => (
            <a
              key={card.href}
              href={card.href}
              className={`group flex min-h-[11.5rem] flex-col justify-between rounded-[1.35rem] border p-3 shadow-lg transition hover:-translate-y-0.5 hover:shadow-2xl md:min-h-[12.5rem] md:p-4 ${cardClasses(
                card.tone
              )}`}
            >
              <div>
                <div className="flex items-start justify-between gap-2">
                  <div>
                    <p className="text-[10px] font-black uppercase tracking-[0.16em] text-slate-700">
                      {card.title}
                    </p>
                    <p className="mt-1 text-xs font-black uppercase tracking-[0.16em] text-slate-950/70">
                      {card.label}
                    </p>
                  </div>

                  <span className="rounded-md bg-slate-950 px-2 py-1 text-[10px] font-black tracking-[0.14em] text-yellow-300">
                    {card.icon}
                  </span>
                </div>

                <p className="mt-3 line-clamp-3 text-xs font-bold leading-5 text-slate-800 md:text-sm">
                  {card.description}
                </p>
              </div>

              <div className="mt-3 inline-flex w-fit rounded-full bg-slate-950 px-3 py-2 text-[11px] font-black text-white transition group-hover:bg-orange-900">
                Enter -&gt;
              </div>
            </a>
          ))}
        </section>

        <section className="grid gap-3 lg:grid-cols-[1.1fr_0.9fr]">
          <div className="rounded-[1.5rem] border border-white/10 bg-slate-900 p-4">
            <p className="text-[10px] font-black uppercase tracking-[0.24em] text-emerald-300">
              Admin Map
            </p>

            <h2 className="mt-2 text-xl font-black">Office rooms without confusion</h2>

            <p className="mt-2 text-sm font-semibold leading-6 text-slate-400">
              Each room represents a clear backend function. This keeps the admin domain easy
              to explain in meetings and easy to operate during daily work.
            </p>

            <div className="mt-4 grid grid-cols-2 gap-2">
              {[
                ["SITE", "Listing Desk", "Supply and verification readiness."],
                ["LEAD", "Lead Desk", "Demand intake and consultant handoff."],
                ["SCAN", "Analytics", "Behavior, intent, and attention signals."],
                ["BRIEF", "Briefing", "Meeting-ready business scope."],
              ].map(([icon, title, body]) => (
                <div key={title} className="rounded-xl bg-slate-950/70 p-3 ring-1 ring-white/10">
                  <span className="inline-flex rounded-md bg-yellow-300 px-2 py-1 text-[10px] font-black tracking-[0.14em] text-slate-950">
                    {icon}
                  </span>
                  <h3 className="mt-2 text-sm font-black text-white">{title}</h3>
                  <p className="mt-1 text-xs font-semibold leading-5 text-slate-400">{body}</p>
                </div>
              ))}
            </div>
          </div>

          <div className="rounded-[1.5rem] border border-orange-300/20 bg-orange-950/40 p-4">
            <p className="text-[10px] font-black uppercase tracking-[0.24em] text-yellow-200">
              Current Intent Pulse
            </p>

            <h2 className="mt-2 text-xl font-black capitalize text-yellow-100">
              {summary.topIntent.replaceAll("_", " ")}
            </h2>

            <p className="mt-2 text-sm font-semibold leading-6 text-yellow-100/75">
              Early intent signal from the demo event log. As users browse, list, filter, share,
              and add leads, the platform forms a clearer business intelligence picture.
            </p>

            <div className="mt-4 grid gap-2 sm:grid-cols-2">
              <a
                href="/demo-analytics"
                className="rounded-xl bg-yellow-300 px-4 py-2 text-center text-xs font-black text-slate-950"
              >
                Intent Analytics
              </a>

              <a
                href="/demo-business-briefing"
                className="rounded-xl bg-white/10 px-4 py-2 text-center text-xs font-black text-white ring-1 ring-white/15"
              >
                Briefing
              </a>
            </div>
          </div>
        </section>
      </section>
    </main>
  );
}
'@ | Set-Content -Path $file -Encoding UTF8

Write-Host "Polished app\demo-admin-hub\page.tsx with backend top slab, square stats, and compact cards."
Write-Host "Backup created:"
Write-Host $backup
$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\demo-admin-hub\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.portal-rules-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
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
  },
  {
    title: "Lead Desk",
    label: "Demand",
    href: "/demo-admin-data-tools",
    icon: "LEAD",
    description: "Add leads, bulk import leads, export lead data, and prepare consultant handoff.",
  },
  {
    title: "Analytics Board",
    label: "Intent",
    href: "/demo-analytics",
    icon: "SCAN",
    description: "Read behavior events, page attention, intent signals, and journey movement.",
  },
  {
    title: "Business Briefing",
    label: "Meeting",
    href: "/demo-business-briefing",
    icon: "BRIEF",
    description: "Open the boardroom-style quick reference for inventory, leads, demand, and scope.",
  },
  {
    title: "Data Vault",
    label: "Backup",
    href: "/demo-vault",
    icon: "VAULT",
    description: "View shared demo listings, local fallback listings, and saved demo inventory.",
  },
  {
    title: "Create Listing",
    label: "Intake",
    href: "/demo-listing",
    icon: "POST",
    description: "Open the listing journey and add new property supply into the shared workspace.",
  },
  {
    title: "Fullscreen Workspace",
    label: "Present",
    href: "/demo-fullscreen",
    icon: "FULL",
    description: "Open the immersive workspace mode for demos, walkthroughs, and shared browsing.",
  },
  {
    title: "Readiness Gate",
    label: "Check",
    href: "/demo-readiness",
    icon: "CHECK",
    description: "Check central storage, key links, demo status, and deployment readiness.",
  },
];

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
  const [status, setStatus] = useState("Admin-Control Room ready.");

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
      setStatus(error instanceof Error ? error.message : "Could not load admin control room data.");
    }
  }

  useEffect(() => {
    loadHubData();
  }, []);

  const summary = useMemo(() => {
    const eventSummary = summarizeDemoEvents(events);
    const assignedLeads = countAssignedLeads(leads);

    return {
      listings: listings.length,
      leads: leads.length,
      luxury: countLuxuryListings(listings),
      assignedLeads,
      unassignedLeads: Math.max(leads.length - assignedLeads, 0),
      events: eventSummary.totalEvents,
      sessions: eventSummary.uniqueSessions,
      topIntent: eventSummary.byIntent[0]?.name || "unknown",
    };
  }, [listings, leads, events]);

  const statCards: StatCard[] = [
    { label: "Listings", value: summary.listings, movement: "up", helper: "Inventory" },
    { label: "Leads", value: summary.leads, movement: "up", helper: "Demand" },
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
    { label: "Events", value: summary.events, movement: "up", helper: "Tracking" },
    { label: "Sessions", value: summary.sessions, movement: "up", helper: "Traffic" },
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
                Admin-Control Room
              </h1>

              <details className="mt-2 rounded-xl bg-white/5 p-2 ring-1 ring-white/10">
                <summary className="cursor-pointer text-[10px] font-black uppercase tracking-[0.18em] text-yellow-200">
                  Open guide
                </summary>

                <p className="mt-2 text-xs font-semibold leading-5 text-purple-100/80 md:text-sm">
                  Use this page as the admin front door. Check the message, read the quick
                  briefing, scan the stat cards, use the Office Map portal to jump to the correct
                  backend room, then open the larger section cards when deeper work is needed.
                </p>
              </details>
            </div>

            <div className="rounded-[1.25rem] bg-orange-950/70 p-2 ring-1 ring-orange-300/30">
              <p className="mb-1 text-[9px] font-black uppercase tracking-[0.18em] text-yellow-200">
                Actions
              </p>

              <div className="grid grid-cols-3 gap-1.5">
                <button
                  type="button"
                  onClick={loadHubData}
                  className="min-h-10 rounded-lg bg-yellow-300 px-2 py-2 text-[10px] font-black text-slate-950"
                >
                  Refresh
                </button>

                <a
                  href="/demo-fullscreen"
                  className="grid min-h-10 place-items-center rounded-lg bg-white px-2 py-2 text-center text-[10px] font-black text-slate-950"
                >
                  Full
                </a>

                <a
                  href="/demo-readiness"
                  className="grid min-h-10 place-items-center rounded-lg bg-white/10 px-2 py-2 text-center text-[10px] font-black text-white ring-1 ring-white/15"
                >
                  Check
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

        <section className="rounded-[1.35rem] border border-yellow-300/25 bg-[#2b1452] p-3 shadow-lg">
          <div className="grid gap-3 md:grid-cols-[1fr_13rem]">
            <div>
              <p className="text-[10px] font-black uppercase tracking-[0.24em] text-yellow-200">
                Business Briefing
              </p>

              <h2 className="mt-1 text-lg font-black text-white md:text-2xl">
                Quick boardroom view before numbers
              </h2>

              <details className="mt-2 rounded-xl bg-white/5 p-2 ring-1 ring-white/10">
                <summary className="cursor-pointer text-[10px] font-black uppercase tracking-[0.18em] text-yellow-200">
                  Open briefing note
                </summary>

                <p className="mt-2 text-xs font-semibold leading-5 text-purple-100/75 md:text-sm">
                  Use this section when explaining the business quickly: inventory, leads, traffic,
                  intent signals, and current opportunity at a glance.
                </p>
              </details>
            </div>

            <div className="grid gap-2">
              <a
                href="/demo-business-briefing"
                className="rounded-xl bg-yellow-300 px-4 py-2 text-center text-xs font-black text-slate-950"
              >
                Open Briefing
              </a>

              <a
                href="/demo-analytics"
                className="rounded-xl bg-white/10 px-4 py-2 text-center text-xs font-black text-white ring-1 ring-white/15"
              >
                Intent Analytics
              </a>
            </div>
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

        <section className="grid grid-cols-2 gap-3 md:grid-cols-3">
          {hubCards.map((card) => (
            <a
              key={card.href}
              href={card.href}
              className="group flex min-h-[11.5rem] flex-col justify-between rounded-[1.35rem] border border-sky-200 bg-sky-300 p-3 text-slate-950 shadow-lg transition hover:-translate-y-0.5 hover:shadow-2xl md:min-h-[12.5rem] md:p-4"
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

        <section className="rounded-[1.25rem] border border-orange-300/20 bg-orange-950/35 p-3">
          <div className="flex flex-wrap items-start justify-between gap-2">
            <div>
              <p className="text-[9px] font-black uppercase tracking-[0.22em] text-yellow-200">
                Intent Pulse
              </p>

              <h2 className="mt-1 text-base font-black capitalize text-yellow-100">
                {summary.topIntent.replaceAll("_", " ")}
              </h2>
            </div>

            <div className="grid grid-cols-2 gap-1.5">
              <a
                href="/demo-analytics"
                className="rounded-lg bg-yellow-300 px-3 py-2 text-center text-[10px] font-black text-slate-950"
              >
                Analytics
              </a>

              <a
                href="/demo-business-briefing"
                className="rounded-lg bg-white/10 px-3 py-2 text-center text-[10px] font-black text-white ring-1 ring-white/15"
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

Write-Host "Patched Admin-Control Room with collapsible guide sections and Office Portal placement."
Write-Host "Backup created:"
Write-Host $backup
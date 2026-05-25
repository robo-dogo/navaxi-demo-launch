$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\demo-admin-hub\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.admin-home-polish-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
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
  tone: "emerald" | "amber" | "sky" | "orange" | "slate";
};

const hubCards: HubCard[] = [
  {
    title: "Listing Desk",
    label: "Inventory",
    href: "/demo-admin-listings",
    icon: "SITE",
    description: "Review shared property inventory, listing readiness, city spread, and activity signals.",
    tone: "emerald",
  },
  {
    title: "Lead Desk",
    label: "Demand",
    href: "/demo-admin-data-tools",
    icon: "LEAD",
    description: "Add leads, bulk import leads, export lead data, and prepare consultant handoff.",
    tone: "amber",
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
    label: "Meeting View",
    href: "/demo-business-briefing",
    icon: "BRIEF",
    description: "Open the boardroom-style quick reference for inventory, leads, demand, and scope.",
    tone: "orange",
  },
  {
    title: "Data Vault",
    label: "Backup",
    href: "/demo-vault",
    icon: "VAULT",
    description: "View shared demo listings, local fallback listings, and saved demo inventory.",
    tone: "slate",
  },
  {
    title: "Create Listing",
    label: "Intake",
    href: "/demo-listing",
    icon: "POST",
    description: "Open the listing journey and add new property supply into the shared workspace.",
    tone: "emerald",
  },
  {
    title: "Fullscreen Workspace",
    label: "Presentation",
    href: "/demo-fullscreen",
    icon: "FULL",
    description: "Open the immersive workspace mode for demos, walkthroughs, and shared browsing.",
    tone: "sky",
  },
  {
    title: "Readiness Gate",
    label: "Pre-flight",
    href: "/demo-readiness",
    icon: "CHECK",
    description: "Check central storage, key links, demo status, and deployment readiness.",
    tone: "amber",
  },
];

function toneClasses(tone: HubCard["tone"]) {
  if (tone === "emerald") return "border-emerald-300/30 bg-emerald-300/10 text-emerald-100";
  if (tone === "amber") return "border-amber-300/30 bg-amber-300/10 text-amber-100";
  if (tone === "sky") return "border-sky-300/30 bg-sky-300/10 text-sky-100";
  if (tone === "orange") return "border-orange-300/30 bg-orange-300/10 text-orange-100";
  return "border-white/10 bg-white/5 text-white";
}

function badgeClasses(tone: HubCard["tone"]) {
  if (tone === "emerald") return "bg-emerald-300 text-slate-950";
  if (tone === "amber") return "bg-amber-300 text-slate-950";
  if (tone === "sky") return "bg-sky-300 text-slate-950";
  if (tone === "orange") return "bg-orange-300 text-slate-950";
  return "bg-white text-slate-950";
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
      events: eventSummary.totalEvents,
      sessions: eventSummary.uniqueSessions,
      topIntent: eventSummary.byIntent[0]?.name || "unknown",
    };
  }, [listings, leads, events]);

  return (
    <main className="min-h-screen bg-slate-950 px-4 py-5 text-white">
      <DemoWorkspaceNav />

      <section className="mx-auto max-w-7xl space-y-5 pb-20">
        <div className="overflow-hidden rounded-[2rem] border border-amber-300/20 bg-slate-900 shadow-2xl">
          <div className="border-b border-white/10 bg-[linear-gradient(135deg,rgba(251,191,36,0.18),rgba(16,185,129,0.12),rgba(15,23,42,0.75))] p-5 md:p-6">
            <div className="flex flex-wrap items-start justify-between gap-4">
              <div className="max-w-4xl">
                <p className="text-[11px] font-black uppercase tracking-[0.32em] text-amber-300">
                  Navaxi Admin Domain
                </p>

                <h1 className="mt-2 text-3xl font-black tracking-tight md:text-5xl">
                  Admin Home / Control Room
                </h1>

                <p className="mt-3 text-sm font-semibold leading-6 text-slate-200/80 md:text-base">
                  Main control desk for inventory, leads, analytics, data tools, briefing, and
                  demo readiness. Use this as the admin front door before entering any room.
                </p>
              </div>

              <div className="flex flex-wrap gap-2">
                <button
                  type="button"
                  onClick={loadHubData}
                  className="rounded-full bg-amber-300 px-4 py-2 text-xs font-black text-slate-950 shadow-lg"
                >
                  Refresh Control Room
                </button>

                <a
                  href="/demo-fullscreen"
                  className="rounded-full bg-white/10 px-4 py-2 text-xs font-black text-white ring-1 ring-white/15"
                >
                  Open Fullscreen
                </a>
              </div>
            </div>

            <p className="mt-4 rounded-2xl bg-slate-950/45 px-4 py-3 text-sm font-semibold text-white/75 ring-1 ring-white/10">
              {status}
            </p>
          </div>

          <div className="grid gap-3 p-4 sm:grid-cols-2 md:p-5 lg:grid-cols-6">
            {[
              ["Listings", summary.listings],
              ["Leads", summary.leads],
              ["Premium", summary.luxury],
              ["Assigned", summary.assignedLeads],
              ["Events", summary.events],
              ["Sessions", summary.sessions],
            ].map(([label, value]) => (
              <div
                key={label}
                className="rounded-2xl border border-white/10 bg-slate-950/70 p-4"
              >
                <p className="text-[10px] font-black uppercase tracking-[0.18em] text-slate-400">
                  {label}
                </p>
                <p className="mt-1 text-3xl font-black">{value}</p>
              </div>
            ))}
          </div>
        </div>

        <section className="grid gap-4 md:grid-cols-2 xl:grid-cols-4">
          {hubCards.map((card) => (
            <a
              key={card.href}
              href={card.href}
              className={`group flex min-h-[17rem] flex-col justify-between rounded-[1.75rem] border p-5 shadow-xl transition hover:-translate-y-0.5 hover:shadow-2xl ${toneClasses(
                card.tone
              )}`}
            >
              <div>
                <div className="flex items-start justify-between gap-4">
                  <div className="grid h-16 w-16 place-items-center rounded-2xl border border-white/15 bg-slate-950/70 shadow-inner">
                    <span className="rounded-md bg-amber-300 px-2 py-1 text-[11px] font-black tracking-[0.16em] text-slate-950">
                      {card.icon}
                    </span>
                  </div>

                  <span
                    className={`rounded-full px-3 py-1 text-[10px] font-black uppercase tracking-[0.16em] ${badgeClasses(
                      card.tone
                    )}`}
                  >
                    {card.label}
                  </span>
                </div>

                <h2 className="mt-5 text-2xl font-black text-white">{card.title}</h2>

                <p className="mt-3 text-sm font-semibold leading-6 text-white/68">
                  {card.description}
                </p>
              </div>

              <div className="mt-5 inline-flex w-fit rounded-full bg-white px-4 py-2 text-xs font-black text-slate-950 transition group-hover:bg-amber-300">
                Enter Section -&gt;
              </div>
            </a>
          ))}
        </section>

        <section className="grid gap-5 lg:grid-cols-[1.1fr_0.9fr]">
          <div className="rounded-[2rem] border border-white/10 bg-slate-900 p-5">
            <p className="text-[11px] font-black uppercase tracking-[0.24em] text-emerald-300">
              Admin Map
            </p>

            <h2 className="mt-2 text-2xl font-black">Office rooms without confusion</h2>

            <p className="mt-2 text-sm font-semibold leading-6 text-slate-400">
              Each room represents a clear admin function. This keeps the backend easy to explain
              in meetings and easy to operate during daily work.
            </p>

            <div className="mt-5 grid gap-3 sm:grid-cols-2">
              {[
                ["SITE", "Listing Desk", "Property supply, verification readiness, inventory quality."],
                ["LEAD", "Lead Desk", "Demand intake, follow-up readiness, consultant handoff."],
                ["SCAN", "Analytics Board", "Behavior, intent, conversion, attention signals."],
                ["BRIEF", "Briefing Room", "Meeting-ready business scope and potential."],
              ].map(([icon, title, body]) => (
                <div key={title} className="rounded-2xl bg-slate-950/70 p-4 ring-1 ring-white/10">
                  <span className="inline-flex rounded-md bg-amber-300 px-2 py-1 text-[11px] font-black tracking-[0.16em] text-slate-950">
                    {icon}
                  </span>
                  <h3 className="mt-3 font-black text-white">{title}</h3>
                  <p className="mt-2 text-sm font-semibold leading-6 text-slate-400">{body}</p>
                </div>
              ))}
            </div>
          </div>

          <div className="rounded-[2rem] border border-amber-300/20 bg-amber-300/10 p-5">
            <p className="text-[11px] font-black uppercase tracking-[0.24em] text-amber-200">
              Current Intent Pulse
            </p>

            <h2 className="mt-2 text-2xl font-black capitalize text-amber-50">
              {summary.topIntent.replaceAll("_", " ")}
            </h2>

            <p className="mt-3 text-sm font-semibold leading-6 text-amber-50/75">
              This is the early intent signal from the demo event log. As the team browses,
              lists, filters, shares, and adds leads, the platform forms a clearer business
              intelligence picture.
            </p>

            <div className="mt-5 flex flex-wrap gap-2">
              <a
                href="/demo-analytics"
                className="rounded-full bg-amber-300 px-4 py-2 text-xs font-black text-slate-950"
              >
                Open Intent Analytics
              </a>

              <a
                href="/demo-business-briefing"
                className="rounded-full bg-white/10 px-4 py-2 text-xs font-black text-white ring-1 ring-white/15"
              >
                Open Briefing
              </a>
            </div>
          </div>
        </section>
      </section>
    </main>
  );
}
'@ | Set-Content -Path $file -Encoding UTF8

Write-Host "Polished app\demo-admin-hub\page.tsx"
Write-Host "Backup created:"
Write-Host $backup
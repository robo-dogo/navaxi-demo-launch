$ErrorActionPreference = "Stop"

$root = Get-Location

$libDir = Join-Path $root "lib"
$componentsDir = Join-Path $root "components"
$analyticsDir = Join-Path $root "app\demo-analytics"
$briefingDir = Join-Path $root "app\demo-business-briefing"

New-Item -ItemType Directory -Force -Path $libDir | Out-Null
New-Item -ItemType Directory -Force -Path $componentsDir | Out-Null
New-Item -ItemType Directory -Force -Path $analyticsDir | Out-Null
New-Item -ItemType Directory -Force -Path $briefingDir | Out-Null

$eventStoreFile = Join-Path $libDir "demoEventStore.ts"
$trackerFile = Join-Path $componentsDir "DemoEventTracker.tsx"
$analyticsPage = Join-Path $analyticsDir "page.tsx"
$briefingPage = Join-Path $briefingDir "page.tsx"

@'
import { createClient } from "@supabase/supabase-js";

export type DemoIntentCategory =
  | "browse_general"
  | "rental_search"
  | "luxury_search"
  | "investment_search"
  | "sell_property"
  | "agent_inventory_push"
  | "lead_management"
  | "admin_operations"
  | "service_discovery"
  | "fullscreen_workspace"
  | "unknown";

export type DemoEventInput = {
  event_type: string;
  page?: string;
  mode?: string;
  journey?: string;
  stage?: string;
  entity_type?: string;
  entity_id?: string;
  actor_role?: string;
  actor_name?: string;
  intent_category?: DemoIntentCategory;
  intent_strength?: number;
  metadata?: Record<string, unknown>;
};

export type DemoEventRow = {
  id: string;
  created_at: string;
  session_id: string | null;
  actor_role: string | null;
  actor_name: string | null;
  event_type: string;
  page: string | null;
  mode: string | null;
  journey: string | null;
  stage: string | null;
  entity_type: string | null;
  entity_id: string | null;
  intent_category: DemoIntentCategory | null;
  intent_strength: number | null;
  metadata: Record<string, unknown>;
};

function getSupabaseEnv() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const publishableKey =
    process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY ||
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

  if (!url || !publishableKey) {
    throw new Error("Missing Supabase environment variables for demo event store.");
  }

  return { url, publishableKey };
}

function getSupabaseBrowserClient() {
  const { url, publishableKey } = getSupabaseEnv();
  return createClient(url, publishableKey);
}

function hasBrowserStorage() {
  return typeof window !== "undefined" && typeof window.localStorage !== "undefined";
}

export function getDemoSessionId() {
  if (!hasBrowserStorage()) return "server-session";

  const key = "navaxi.demo.session.v1";
  const existing = window.localStorage.getItem(key);

  if (existing) return existing;

  const generated =
    typeof crypto !== "undefined" && "randomUUID" in crypto
      ? crypto.randomUUID()
      : `demo-session-${Date.now()}-${Math.random().toString(16).slice(2)}`;

  window.localStorage.setItem(key, generated);
  return generated;
}

export function inferDemoIntent(input: DemoEventInput): DemoIntentCategory {
  const joined = [
    input.event_type,
    input.page,
    input.mode,
    input.journey,
    input.stage,
    input.entity_type,
    JSON.stringify(input.metadata || {}),
  ]
    .join(" ")
    .toLowerCase();

  if (joined.includes("luxury") || joined.includes("premium") || joined.includes("villa")) {
    return "luxury_search";
  }

  if (joined.includes("investment") || joined.includes("invest")) {
    return "investment_search";
  }

  if (joined.includes("rent") || joined.includes("rental") || joined.includes("pg")) {
    return "rental_search";
  }

  if (joined.includes("lead")) {
    return "lead_management";
  }

  if (joined.includes("admin") || joined.includes("export") || joined.includes("import")) {
    return "admin_operations";
  }

  if (joined.includes("fullscreen")) {
    return "fullscreen_workspace";
  }

  if (joined.includes("listing") || joined.includes("save") || joined.includes("post")) {
    return "sell_property";
  }

  if (joined.includes("browse") || joined.includes("property_opened") || joined.includes("city")) {
    return "browse_general";
  }

  if (joined.includes("service")) {
    return "service_discovery";
  }

  return "unknown";
}

export function inferIntentStrength(input: DemoEventInput) {
  const eventType = input.event_type.toLowerCase();

  if (
    eventType.includes("saved") ||
    eventType.includes("shared") ||
    eventType.includes("exported") ||
    eventType.includes("imported")
  ) {
    return 0.9;
  }

  if (
    eventType.includes("opened") ||
    eventType.includes("selected") ||
    eventType.includes("review")
  ) {
    return 0.7;
  }

  if (eventType.includes("page")) {
    return 0.4;
  }

  return 0.5;
}

export async function saveDemoEvent(input: DemoEventInput) {
  const supabase = getSupabaseBrowserClient();

  const inferredIntent = input.intent_category || inferDemoIntent(input);
  const inferredStrength =
    typeof input.intent_strength === "number"
      ? input.intent_strength
      : inferIntentStrength(input);

  const row = {
    session_id: getDemoSessionId(),
    actor_role: input.actor_role || "unknown",
    actor_name: input.actor_name || null,
    event_type: input.event_type,
    page: input.page || null,
    mode: input.mode || null,
    journey: input.journey || null,
    stage: input.stage || null,
    entity_type: input.entity_type || null,
    entity_id: input.entity_id || null,
    intent_category: inferredIntent,
    intent_strength: inferredStrength,
    metadata: {
      ...(input.metadata || {}),
      userAgent:
        typeof navigator !== "undefined" ? navigator.userAgent.slice(0, 180) : "unknown",
      recordedAt: new Date().toISOString(),
    },
  };

  const { data, error } = await supabase
    .from("demo_events")
    .insert(row)
    .select("*")
    .single();

  if (error) {
    throw new Error(error.message);
  }

  return data as DemoEventRow;
}

export async function fetchDemoEvents(limit = 500) {
  const supabase = getSupabaseBrowserClient();

  const { data, error } = await supabase
    .from("demo_events")
    .select("*")
    .order("created_at", { ascending: false })
    .limit(limit);

  if (error) {
    throw new Error(error.message);
  }

  return (data || []) as DemoEventRow[];
}

export function summarizeDemoEvents(events: DemoEventRow[]) {
  const byType = new Map<string, number>();
  const byIntent = new Map<string, number>();
  const byPage = new Map<string, number>();
  const byJourney = new Map<string, number>();

  for (const event of events) {
    byType.set(event.event_type, (byType.get(event.event_type) || 0) + 1);

    if (event.intent_category) {
      byIntent.set(event.intent_category, (byIntent.get(event.intent_category) || 0) + 1);
    }

    if (event.page) {
      byPage.set(event.page, (byPage.get(event.page) || 0) + 1);
    }

    if (event.journey) {
      byJourney.set(event.journey, (byJourney.get(event.journey) || 0) + 1);
    }
  }

  const toSortedArray = (map: Map<string, number>) =>
    Array.from(map.entries())
      .map(([name, count]) => ({ name, count }))
      .sort((a, b) => b.count - a.count);

  return {
    totalEvents: events.length,
    uniqueSessions: new Set(events.map((event) => event.session_id).filter(Boolean)).size,
    byType: toSortedArray(byType),
    byIntent: toSortedArray(byIntent),
    byPage: toSortedArray(byPage),
    byJourney: toSortedArray(byJourney),
  };
}
'@ | Set-Content -Path $eventStoreFile -Encoding UTF8

@'
"use client";

import { useEffect, useRef } from "react";
import { usePathname } from "next/navigation";
import { saveDemoEvent } from "@/lib/demoEventStore";

type DemoEventTrackerProps = {
  mode?: string;
  actorRole?: string;
};

function inferPageMode(pathname: string) {
  if (pathname.includes("fullscreen")) return "fullscreen";
  if (pathname.includes("admin")) return "admin";
  if (pathname.includes("vault")) return "vault";
  if (pathname.includes("listing")) return "listing";
  if (pathname.includes("shellpage")) return "shellpage";
  if (pathname.includes("accounts")) return "accounts";
  return "page";
}

export default function DemoEventTracker({
  mode,
  actorRole = "unknown",
}: DemoEventTrackerProps) {
  const pathname = usePathname();
  const lastPath = useRef("");

  useEffect(() => {
    if (!pathname || lastPath.current === pathname) return;

    lastPath.current = pathname;

    void saveDemoEvent({
      event_type: "page_opened",
      page: pathname,
      mode: mode || inferPageMode(pathname),
      journey: "demo_workspace",
      stage: "page_entry",
      actor_role: actorRole,
      metadata: {
        source: "DemoEventTracker",
      },
    }).catch((error) => {
      console.error("Demo page event failed:", error);
    });
  }, [pathname, mode, actorRole]);

  return null;
}
'@ | Set-Content -Path $trackerFile -Encoding UTF8

@'
"use client";

import { useEffect, useMemo, useState } from "react";
import DemoWorkspaceNav from "@/components/DemoWorkspaceNav";
import { fetchDemoEvents, summarizeDemoEvents, type DemoEventRow } from "@/lib/demoEventStore";

function cardTitle(text: string) {
  return text.replaceAll("_", " ");
}

export default function DemoAnalyticsPage() {
  const [events, setEvents] = useState<DemoEventRow[]>([]);
  const [status, setStatus] = useState("Analytics page ready.");

  async function loadEvents() {
    try {
      setStatus("Loading demo behavior events...");
      const rows = await fetchDemoEvents();
      setEvents(rows);
      setStatus(`Loaded ${rows.length} behavior events.`);
    } catch (error) {
      setStatus(error instanceof Error ? error.message : "Could not load events.");
    }
  }

  useEffect(() => {
    loadEvents();
  }, []);

  const summary = useMemo(() => summarizeDemoEvents(events), [events]);

  const listingJourneyEvents = events.filter((event) =>
    ["listing_started", "listing_image_selected", "listing_review_opened", "listing_saved", "page_opened"].includes(
      event.event_type
    )
  );

  const browseEvents = events.filter((event) =>
    ["browse_opened", "city_selected", "area_selected", "property_opened", "property_shared", "page_opened"].includes(
      event.event_type
    )
  );

  return (
    <main className="min-h-screen bg-slate-950 px-4 py-6 text-white">
      <DemoWorkspaceNav />

      <section className="mx-auto max-w-7xl space-y-6">
        <div className="rounded-3xl border border-emerald-400/20 bg-slate-900 p-5 shadow-2xl">
          <p className="text-xs font-black uppercase tracking-[0.3em] text-emerald-300">
            Navaxi Intent Intelligence
          </p>

          <h1 className="mt-2 text-3xl font-black tracking-tight md:text-5xl">
            Demo Analytics + Intent Signals
          </h1>

          <p className="mt-3 max-w-4xl text-sm font-semibold leading-6 text-slate-300">
            This is the first behavior/intention spine. It records platform events to understand
            user journeys, conversion points, and intent signals without selling user data.
          </p>

          <div className="mt-5 flex flex-wrap gap-2">
            <button
              type="button"
              onClick={loadEvents}
              className="rounded-full bg-emerald-300 px-4 py-2 text-xs font-black text-slate-950"
            >
              Refresh Analytics
            </button>

            <a
              href="/demo-business-briefing"
              className="rounded-full bg-amber-300 px-4 py-2 text-xs font-black text-slate-950"
            >
              Business Briefing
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

        <section className="grid gap-4 md:grid-cols-4">
          <div className="rounded-2xl border border-white/10 bg-white/5 p-4">
            <p className="text-xs font-bold text-slate-400">Events logged</p>
            <p className="mt-1 text-3xl font-black">{summary.totalEvents}</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/5 p-4">
            <p className="text-xs font-bold text-slate-400">Sessions</p>
            <p className="mt-1 text-3xl font-black">{summary.uniqueSessions}</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/5 p-4">
            <p className="text-xs font-bold text-slate-400">Listing journey events</p>
            <p className="mt-1 text-3xl font-black">{listingJourneyEvents.length}</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/5 p-4">
            <p className="text-xs font-bold text-slate-400">Browse journey events</p>
            <p className="mt-1 text-3xl font-black">{browseEvents.length}</p>
          </div>
        </section>

        <section className="grid gap-6 lg:grid-cols-2">
          <div className="rounded-3xl border border-white/10 bg-slate-900 p-5">
            <h2 className="text-2xl font-black">Intent categories</h2>

            <div className="mt-4 grid gap-3">
              {summary.byIntent.length === 0 ? (
                <p className="rounded-2xl bg-white/5 p-4 text-sm font-semibold text-slate-400">
                  No intent data yet.
                </p>
              ) : (
                summary.byIntent.slice(0, 10).map((item) => (
                  <div key={item.name} className="rounded-2xl bg-slate-950/70 p-4 ring-1 ring-white/10">
                    <div className="flex items-center justify-between gap-3">
                      <p className="text-sm font-black capitalize text-emerald-200">
                        {cardTitle(item.name)}
                      </p>
                      <p className="text-xl font-black">{item.count}</p>
                    </div>
                  </div>
                ))
              )}
            </div>
          </div>

          <div className="rounded-3xl border border-white/10 bg-slate-900 p-5">
            <h2 className="text-2xl font-black">Page attention</h2>

            <div className="mt-4 grid gap-3">
              {summary.byPage.length === 0 ? (
                <p className="rounded-2xl bg-white/5 p-4 text-sm font-semibold text-slate-400">
                  No page data yet.
                </p>
              ) : (
                summary.byPage.slice(0, 10).map((item) => (
                  <div key={item.name} className="rounded-2xl bg-slate-950/70 p-4 ring-1 ring-white/10">
                    <div className="flex items-center justify-between gap-3">
                      <p className="text-sm font-black text-slate-100">{item.name}</p>
                      <p className="text-xl font-black">{item.count}</p>
                    </div>
                  </div>
                ))
              )}
            </div>
          </div>
        </section>

        <section className="rounded-3xl border border-white/10 bg-slate-900 p-5">
          <h2 className="text-2xl font-black">Recent behavior log</h2>

          <div className="mt-4 grid gap-3">
            {events.slice(0, 12).map((event) => (
              <article
                key={event.id}
                className="rounded-2xl border border-white/10 bg-slate-950/70 p-4"
              >
                <div className="flex flex-wrap items-start justify-between gap-3">
                  <div>
                    <p className="text-sm font-black text-emerald-200">
                      {cardTitle(event.event_type)}
                    </p>
                    <p className="mt-1 text-xs font-semibold text-slate-500">
                      {event.page || "unknown page"} · {event.mode || "unknown mode"}
                    </p>
                  </div>

                  <span className="rounded-full bg-white/10 px-3 py-1 text-[10px] font-black uppercase tracking-[0.14em] text-white">
                    {event.intent_category || "unknown"}
                  </span>
                </div>

                <p className="mt-3 text-xs font-semibold text-slate-500">
                  {new Date(event.created_at).toLocaleString()}
                </p>
              </article>
            ))}
          </div>
        </section>
      </section>
    </main>
  );
}
'@ | Set-Content -Path $analyticsPage -Encoding UTF8

@'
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
            <p className="text-3xl">🏗️</p>
            <p className="mt-3 text-xs font-black uppercase tracking-[0.18em] text-slate-400">
              Inventory
            </p>
            <p className="mt-1 text-4xl font-black">{briefing.totalListings}</p>
          </div>

          <div className="rounded-3xl border border-white/10 bg-white/5 p-5">
            <p className="text-3xl">🏙️</p>
            <p className="mt-3 text-xs font-black uppercase tracking-[0.18em] text-slate-400">
              Luxury / Premium
            </p>
            <p className="mt-1 text-4xl font-black">{briefing.luxuryCount}</p>
          </div>

          <div className="rounded-3xl border border-white/10 bg-white/5 p-5">
            <p className="text-3xl">📋</p>
            <p className="mt-3 text-xs font-black uppercase tracking-[0.18em] text-slate-400">
              Leads
            </p>
            <p className="mt-1 text-4xl font-black">{briefing.totalLeads}</p>
          </div>

          <div className="rounded-3xl border border-white/10 bg-white/5 p-5">
            <p className="text-3xl">👷</p>
            <p className="mt-3 text-xs font-black uppercase tracking-[0.18em] text-slate-400">
              Assigned Leads
            </p>
            <p className="mt-1 text-4xl font-black">{briefing.assignedLeads}</p>
          </div>

          <div className="rounded-3xl border border-white/10 bg-white/5 p-5">
            <p className="text-3xl">📡</p>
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
            This page is the first version of the admin’s boardroom reference: inventory,
            demand, workforce assignment, user behavior, and intent signal at a glance. Later it
            can become the visual Control Room with maps, pictographic construction-style icons,
            service modules, hotels, consultants, and project/build activity.
          </p>
        </section>
      </section>
    </main>
  );
}
'@ | Set-Content -Path $briefingPage -Encoding UTF8

# Patch DemoWorkspaceNav: add tracker import, mount tracker, add Analytics + Briefing links.
$navFile = Join-Path $componentsDir "DemoWorkspaceNav.tsx"

if (Test-Path $navFile) {
  $backup = "$navFile.intent-nav-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
  Copy-Item $navFile $backup

  $nav = Get-Content $navFile -Raw

  if (-not $nav.Contains('DemoEventTracker')) {
    $nav = $nav.Replace(
      'import { usePathname } from "next/navigation";',
      'import { usePathname } from "next/navigation";' + "`r`n" + 'import DemoEventTracker from "@/components/DemoEventTracker";'
    )
  }

  if (-not $nav.Contains('href: "/demo-analytics"')) {
    $nav = $nav.Replace(
      '  { href: "/demo-admin-data-tools", label: "Data Tools" },',
@'
  { href: "/demo-admin-data-tools", label: "Data Tools" },
  { href: "/demo-analytics", label: "Analytics" },
  { href: "/demo-business-briefing", label: "Briefing" },
'@
    )
  }

  if (-not $nav.Contains('<DemoEventTracker')) {
    $nav = $nav.Replace(
      '  return (',
      '  return (' + "`r`n" + '    <>' + "`r`n" + '      <DemoEventTracker />'
    )

    $nav = $nav.Replace(
      '    </nav>' + "`r`n" + '  );',
      '    </nav>' + "`r`n" + '    </>' + "`r`n" + '  );'
    )
  }

  Set-Content -Path $navFile -Value $nav -Encoding UTF8
  Write-Host "Patched DemoWorkspaceNav."
  Write-Host "Backup: $backup"
} else {
  Write-Host "DemoWorkspaceNav missing. Skipped nav patch."
}

# Patch demo-fullscreen: mount tracker + add Analytics/Briefing quick links.
$fullscreenFile = Join-Path $root "app\demo-fullscreen\page.tsx"

if (Test-Path $fullscreenFile) {
  $backup = "$fullscreenFile.intent-links-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
  Copy-Item $fullscreenFile $backup

  $full = Get-Content $fullscreenFile -Raw

  if (-not $full.Contains('DemoEventTracker')) {
    $full = $full.Replace(
      'import ShellPage from "../shellpage/page";',
      'import ShellPage from "../shellpage/page";' + "`r`n" + 'import DemoEventTracker from "@/components/DemoEventTracker";'
    )
  }

  if (-not $full.Contains('<DemoEventTracker mode="fullscreen"')) {
    $full = $full.Replace(
      '<main className="fixed inset-0 z-[9999] h-screen w-screen overflow-hidden bg-slate-950 text-white">',
      '<main className="fixed inset-0 z-[9999] h-screen w-screen overflow-hidden bg-slate-950 text-white">' + "`r`n" + '      <DemoEventTracker mode="fullscreen" />'
    )
  }

  if (-not $full.Contains('href="/demo-analytics"')) {
    $anchor = @'
        <a
          href="/demo-admin-data-tools"
          className="rounded-full bg-amber-300 px-3 py-2 text-[11px] font-black text-slate-950"
        >
          Data Tools
        </a>
'@

    $extra = @'

        <a
          href="/demo-analytics"
          className="rounded-full bg-sky-300 px-3 py-2 text-[11px] font-black text-slate-950"
        >
          Analytics
        </a>

        <a
          href="/demo-business-briefing"
          className="rounded-full bg-orange-300 px-3 py-2 text-[11px] font-black text-slate-950"
        >
          Briefing
        </a>
'@

    $full = $full.Replace($anchor, $anchor + $extra)
  }

  Set-Content -Path $fullscreenFile -Value $full -Encoding UTF8
  Write-Host "Patched demo-fullscreen."
  Write-Host "Backup: $backup"
} else {
  Write-Host "demo-fullscreen missing. Skipped fullscreen patch."
}

Write-Host ""
Write-Host "Created:"
Write-Host "lib\demoEventStore.ts"
Write-Host "components\DemoEventTracker.tsx"
Write-Host "app\demo-analytics\page.tsx"
Write-Host "app\demo-business-briefing\page.tsx"
Write-Host ""
Write-Host "Open:"
Write-Host "http://localhost:3000/demo-analytics"
Write-Host "http://localhost:3000/demo-business-briefing"
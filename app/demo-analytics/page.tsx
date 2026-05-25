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
                      {event.page || "unknown page"} Â· {event.mode || "unknown mode"}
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

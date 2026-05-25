"use client";

import PublicAIShell from "@/components/PublicAIShell";

function LockedListingShellPreview() {
  return (
    <div className="flex h-full min-h-0 w-full flex-col overflow-hidden rounded-[1.15rem] bg-slate-950 text-white">
      <div className="shrink-0 border-b border-white/10 px-4 py-3">
        <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-300">
          Locked Shell Reference
        </p>
        <h1 className="mt-1 text-xl font-black tracking-tight">
          Listing Form shell behavior
        </h1>
        <p className="mt-1 max-w-2xl text-xs font-semibold leading-5 text-white/55">
          This page is the fallback reference. The shell must stay fixed. Only this inner
          payload area may scroll.
        </p>
      </div>

      <div className="min-h-0 flex-1 overflow-y-auto p-3">
        <div className="grid gap-3">
          {[
            "Agreement and human verification",
            "Category and listing type",
            "Location and Google pin",
            "Price and availability",
            "Rooms, features, and dimensions",
            "Media upload standards",
            "Legal notes and owner contact",
            "Final review and submit",
          ].map((item, index) => (
            <div
              key={item}
              className="rounded-3xl bg-white/8 p-4 ring-1 ring-white/10"
            >
              <div className="flex items-center justify-between gap-3">
                <div>
                  <p className="text-[11px] font-black uppercase tracking-[0.18em] text-white/40">
                    Step {index + 1}
                  </p>
                  <h2 className="mt-1 text-sm font-black text-white">{item}</h2>
                </div>

                <div className="grid h-9 w-9 shrink-0 place-items-center rounded-full bg-emerald-300 text-xs font-black text-slate-950">
                  {index + 1}
                </div>
              </div>

              <p className="mt-3 text-xs font-semibold leading-5 text-white/55">
                Test card. Scroll inside this panel only. The chatbot shell and promptbar
                must not move when this content grows.
              </p>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}

export default function ShellPage() {
  return (
    <>
      <PublicAIShell
        defaultOpen
        compactLabel="SF"
        placeholder="Test the locked shell behavior..."
        listingJourney={<LockedListingShellPreview />}
        listingJourneyLabel="Shell Lock"
      />

      <main className="min-h-screen bg-slate-950 px-4 py-28 text-white">
        <section className="mx-auto max-w-5xl rounded-[2rem] bg-white/5 p-6 ring-1 ring-white/10">
          <p className="text-[11px] font-black uppercase tracking-[0.25em] text-emerald-300">
            StayFinder Shellpage
          </p>
          <h1 className="mt-3 text-3xl font-black tracking-tight">
            Shell scripture reference
          </h1>
          <p className="mt-3 max-w-2xl text-sm font-semibold leading-6 text-white/60">
            Use this page when shell behavior drifts. The visible AI shell should stay
            bottom-anchored and stable. The listing payload must scroll internally.
          </p>
        </section>
      </main>
    </>
  );
}

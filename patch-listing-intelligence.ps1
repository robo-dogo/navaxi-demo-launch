$path = "app\admin\master-control\listing-intelligence\page.tsx"

$newFile = @'
import Link from "next/link";
import { aiListingQualityGate, mediaStandards } from "@/data/adminExpansion";
import {
  listingSignals,
  rankingRules,
  searchFilterControls,
} from "@/data/listingIntelligence";

const priorityClasses: Record<string, string> = {
  High: "bg-red-100 text-red-700 border-red-200",
  Medium: "bg-yellow-100 text-yellow-700 border-yellow-200",
  Low: "bg-green-100 text-green-700 border-green-200",
};

const statusClasses: Record<string, string> = {
  Active: "bg-green-100 text-green-700 border-green-200",
  Planned: "bg-gray-100 text-gray-700 border-gray-200",
  Recommended: "bg-blue-100 text-blue-700 border-blue-200",
  Review: "bg-yellow-100 text-yellow-700 border-yellow-200",
};

function getPriorityClass(priority: string) {
  return (
    priorityClasses[priority] || "bg-gray-100 text-gray-700 border-gray-200"
  );
}

function getStatusClass(status: string) {
  return statusClasses[status] || "bg-gray-100 text-gray-700 border-gray-200";
}

export default function ListingIntelligencePage() {
  return (
    <main className="min-h-screen bg-gray-950 px-4 py-8 text-white">
      <div className="mx-auto max-w-7xl">
        <div className="mb-6 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <p className="text-sm font-semibold text-blue-300">
              Master Control
            </p>
            <h1 className="text-3xl font-bold">
              Listing Intelligence Control
            </h1>
            <p className="mt-2 max-w-4xl text-sm text-gray-300">
              AI-ready control screen for property discovery, listing quality,
              media readiness, search/filter logic, ranking rules, service
              opportunities, and lead routing.
            </p>
          </div>

          <div className="flex flex-wrap gap-2">
            <Link
              href="/admin/master-control"
              className="rounded-xl border border-white/20 bg-white/10 px-4 py-2 text-sm font-semibold hover:bg-white/20"
            >
              Back to Master Control
            </Link>

            <Link
              href="/admin/modules"
              className="rounded-xl border border-white/20 bg-white/10 px-4 py-2 text-sm font-semibold hover:bg-white/20"
            >
              Modules
            </Link>
          </div>
        </div>

        <section className="mb-6 grid gap-4 md:grid-cols-3 xl:grid-cols-6">
          <div className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <p className="text-sm text-gray-300">Signals</p>
            <p className="mt-2 text-3xl font-bold">{listingSignals.length}</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <p className="text-sm text-gray-300">Filters</p>
            <p className="mt-2 text-3xl font-bold">
              {searchFilterControls.length}
            </p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <p className="text-sm text-gray-300">Ranking Rules</p>
            <p className="mt-2 text-3xl font-bold">{rankingRules.length}</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <p className="text-sm text-gray-300">Quality Gates</p>
            <p className="mt-2 text-3xl font-bold">
              {aiListingQualityGate.length}
            </p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <p className="text-sm text-gray-300">Media Standards</p>
            <p className="mt-2 text-3xl font-bold">{mediaStandards.length}</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <p className="text-sm text-gray-300">Mode</p>
            <p className="mt-2 text-2xl font-bold">Mock UI</p>
          </div>
        </section>

        <section className="mb-6 rounded-2xl border border-blue-400/30 bg-blue-400/10 p-5">
          <h2 className="text-lg font-bold text-blue-200">
            Builder-Controlled Intelligence Rule
          </h2>
          <p className="mt-2 text-sm leading-6 text-blue-100">
            Business owner can tune business variables later. Core AI ranking,
            listing quality rules, brand identity, template behavior, and unsafe
            marketplace transformation stay locked to the builder/framework-owner
            layer.
          </p>
        </section>

        <section className="mb-6 rounded-2xl border border-white/10 bg-white/10 shadow-sm">
          <div className="border-b border-white/10 p-5">
            <h2 className="text-xl font-bold">AI Listing Quality Gate</h2>
            <p className="mt-1 text-sm text-gray-300">
              These future checks turn messy property input into structured,
              searchable, trusted listing data before it weakens customer search.
            </p>
          </div>

          <div className="grid gap-4 p-5 lg:grid-cols-3">
            {aiListingQualityGate.map((gate) => (
              <article
                key={gate.title}
                className="rounded-2xl border border-white/10 bg-black/30 p-5"
              >
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <h3 className="text-lg font-bold">{gate.title}</h3>
                  <span className="rounded-full border border-emerald-300/30 bg-emerald-400/10 px-3 py-1 text-xs font-bold text-emerald-200">
                    {gate.status}
                  </span>
                </div>

                <p className="mt-3 text-sm leading-6 text-gray-300">
                  {gate.description}
                </p>

                <ul className="mt-4 space-y-2">
                  {gate.checks.map((check) => (
                    <li
                      key={check}
                      className="rounded-xl bg-white/10 px-3 py-2 text-xs text-gray-300"
                    >
                      {check}
                    </li>
                  ))}
                </ul>
              </article>
            ))}
          </div>
        </section>

        <section className="mb-6 rounded-2xl border border-white/10 bg-white/10 shadow-sm">
          <div className="border-b border-white/10 p-5">
            <h2 className="text-xl font-bold">Media Readiness Standards</h2>
            <p className="mt-1 text-sm text-gray-300">
              Future upload rules for property photos and walkthrough videos.
              This creates consistent perspective and stronger trust.
            </p>
          </div>

          <div className="grid gap-4 p-5 lg:grid-cols-3">
            {mediaStandards.map((standard) => (
              <article
                key={standard.title}
                className="rounded-2xl border border-white/10 bg-black/30 p-5"
              >
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <h3 className="text-lg font-bold">{standard.title}</h3>
                  <span className="rounded-full border border-purple-300/30 bg-purple-400/10 px-3 py-1 text-xs font-bold text-purple-200">
                    {standard.status}
                  </span>
                </div>

                <p className="mt-3 text-sm leading-6 text-gray-300">
                  {standard.description}
                </p>

                <ul className="mt-4 space-y-2">
                  {standard.items.map((item) => (
                    <li
                      key={item}
                      className="rounded-xl bg-white/10 px-3 py-2 text-xs text-gray-300"
                    >
                      {item}
                    </li>
                  ))}
                </ul>
              </article>
            ))}
          </div>
        </section>

        <section className="mb-6 rounded-2xl border border-white/10 bg-white/10 shadow-sm">
          <div className="border-b border-white/10 p-5">
            <h2 className="text-xl font-bold">Listing Signals</h2>
            <p className="mt-1 text-sm text-gray-300">
              Early intelligence cards for what the system should notice.
            </p>
          </div>

          <div className="grid gap-4 p-5 md:grid-cols-2">
            {listingSignals.map((signal) => (
              <article
                key={signal.id}
                className="rounded-2xl border border-white/10 bg-black/30 p-5"
              >
                <div className="flex flex-wrap items-center gap-2">
                  <p className="font-mono text-xs text-gray-400">
                    {signal.id}
                  </p>

                  <span
                    className={`rounded-full border px-3 py-1 text-xs font-bold ${getPriorityClass(
                      signal.priority
                    )}`}
                  >
                    {signal.priority}
                  </span>
                </div>

                <h3 className="mt-3 text-xl font-bold">{signal.title}</h3>

                <p className="mt-1 text-sm text-gray-400">
                  {signal.category} · {signal.city}
                </p>

                <p className="mt-3 text-sm text-gray-300">{signal.impact}</p>

                <div className="mt-4 rounded-xl bg-white/10 p-4">
                  <p className="text-sm font-semibold text-blue-200">
                    Suggested Action
                  </p>
                  <p className="mt-1 text-sm text-gray-300">
                    {signal.suggestedAction}
                  </p>
                </div>
              </article>
            ))}
          </div>
        </section>

        <section className="mb-6 grid gap-4 lg:grid-cols-2">
          <article className="rounded-2xl border border-white/10 bg-white/10 p-5 shadow-sm">
            <h2 className="text-xl font-bold">Search / Filter Controls</h2>

            <div className="mt-5 space-y-3">
              {searchFilterControls.map((control) => (
                <div
                  key={control.name}
                  className="rounded-xl border border-white/10 bg-black/30 p-4"
                >
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <p className="font-semibold">{control.name}</p>

                    <span
                      className={`rounded-full border px-3 py-1 text-xs font-bold ${getStatusClass(
                        control.status
                      )}`}
                    >
                      {control.status}
                    </span>
                  </div>

                  <p className="mt-2 text-sm text-gray-300">{control.notes}</p>

                  <p className="mt-2 text-xs text-gray-400">
                    Owner editable: {control.ownerEditable ? "Yes" : "No"}
                  </p>
                </div>
              ))}
            </div>
          </article>

          <article className="rounded-2xl border border-white/10 bg-white/10 p-5 shadow-sm">
            <h2 className="text-xl font-bold">Ranking Rules</h2>

            <div className="mt-5 space-y-3">
              {rankingRules.map((item) => (
                <div
                  key={item.rule}
                  className="rounded-xl border border-white/10 bg-black/30 p-4"
                >
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <p className="font-semibold">{item.rule}</p>

                    <span
                      className={`rounded-full border px-3 py-1 text-xs font-bold ${getStatusClass(
                        item.status
                      )}`}
                    >
                      {item.status}
                    </span>
                  </div>

                  <p className="mt-2 text-sm text-gray-300">{item.reason}</p>
                </div>
              ))}
            </div>
          </article>
        </section>

        <section className="rounded-2xl border border-white/10 bg-white/10 p-5 shadow-sm">
          <h2 className="text-xl font-bold">Future Actions</h2>

          <div className="mt-5 grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            <button className="rounded-xl bg-blue-500 px-4 py-3 text-sm font-semibold text-white hover:bg-blue-600">
              Save Intelligence Draft
            </button>

            <button className="rounded-xl border border-white/20 px-4 py-3 text-sm font-semibold hover:bg-white/10">
              Review Quality Gate
            </button>

            <button className="rounded-xl border border-white/20 px-4 py-3 text-sm font-semibold hover:bg-white/10">
              Simulate Ranking
            </button>

            <button className="rounded-xl border border-white/20 px-4 py-3 text-sm font-semibold hover:bg-white/10">
              Connect Lead Routing
            </button>
          </div>
        </section>
      </div>
    </main>
  );
}
'@

Set-Content -Path $path -Value $newFile -Encoding UTF8

Write-Host "Listing Intelligence page patched successfully."
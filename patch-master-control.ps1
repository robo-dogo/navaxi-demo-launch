$path = "app\admin\master-control\page.tsx"

$newFile = @'
import Link from "next/link";
import {
  adminPermissionRoles,
  aiListingQualityGate,
  auditLogs,
  masterAnalytics,
  mediaStandards,
  performanceScores,
  platformMoatCards,
  roleBasedAICopilots,
} from "@/data/adminExpansion";

type AuditLog = {
  id: string;
  time: string;
  timestamp: string;
  actor: string;
  area: string;
  action: string;
  severity: "Info" | "Tracked";
  status: string;
  immutable: boolean;
  details: string;
};

const typedAuditLogs = auditLogs as readonly AuditLog[];

export default function MasterControlPage() {
  return (
    <main className="min-h-screen bg-gray-950 px-4 py-8 text-white">
      <div className="mx-auto max-w-7xl">
        <div className="mb-6 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <p className="text-sm font-semibold text-blue-300">Admin Command</p>
            <h1 className="text-3xl font-bold">Master Control Room</h1>
            <p className="mt-2 max-w-4xl text-sm text-gray-300">
              Advanced operations view for analytics, AI-assisted listing
              quality, HumanAgent performance, service performance, role-based
              AI copilots, and immutable admin activity logs.
            </p>
          </div>

          <Link
            href="/admin/modules"
            className="rounded-xl border border-white/20 bg-white/10 px-4 py-2 text-sm font-semibold hover:bg-white/20"
          >
            Back to Modules
          </Link>
        </div>

        <section className="mb-6 grid gap-4 md:grid-cols-4">
          {masterAnalytics.map((item) => (
            <article
              key={item.label}
              className="rounded-2xl border border-white/10 bg-white/10 p-5 shadow-sm"
            >
              <p className="text-sm text-gray-300">{item.label}</p>
              <p className="mt-2 text-3xl font-bold">{item.value}</p>
              <p className="mt-2 text-xs text-gray-400">{item.note}</p>
            </article>
          ))}
        </section>

        <section className="mb-6 rounded-2xl border border-blue-400/20 bg-blue-400/10 p-5 shadow-sm">
          <p className="text-sm font-semibold uppercase tracking-wide text-blue-300">
            Platform Thesis
          </p>
          <h2 className="mt-2 text-2xl font-bold">
            AI-standardized real estate operating platform
          </h2>
          <p className="mt-2 max-w-4xl text-sm leading-6 text-gray-300">
            The strongest moat is structured property intake controlled by AI:
            better listing data creates better search, better trust, and better
            lead conversion.
          </p>

          <div className="mt-5 grid gap-4 lg:grid-cols-3">
            {platformMoatCards.map((card) => (
              <article
                key={card.title}
                className="rounded-2xl border border-white/10 bg-black/30 p-4"
              >
                <div className="flex items-start justify-between gap-3">
                  <h3 className="font-bold">{card.title}</h3>
                  <span className="rounded-full bg-blue-400/20 px-3 py-1 text-xs font-semibold text-blue-200">
                    {card.status}
                  </span>
                </div>

                <p className="mt-3 text-sm leading-6 text-gray-300">
                  {card.description}
                </p>

                <ul className="mt-4 space-y-2">
                  {card.points.map((point) => (
                    <li
                      key={point}
                      className="rounded-xl bg-white/5 px-3 py-2 text-xs text-gray-300"
                    >
                      {point}
                    </li>
                  ))}
                </ul>
              </article>
            ))}
          </div>
        </section>

        <section className="mb-6 grid gap-4 lg:grid-cols-2">
          <article className="rounded-2xl border border-white/10 bg-white/10 p-5 shadow-sm">
            <div className="flex flex-col gap-3 sm:flex-row sm:items-start sm:justify-between">
              <div>
                <h2 className="text-xl font-bold">
                  AI Listing / Search / Filter Control
                </h2>
                <p className="mt-2 text-sm text-gray-300">
                  Future control room for natural-language listing search, smart
                  filters, ranking rules, service recommendations, and
                  lead-routing logic.
                </p>
              </div>

              <div className="flex flex-col gap-2">
                <Link
                  href="/admin/master-control/listing-intelligence"
                  className="inline-flex rounded-xl bg-blue-500 px-4 py-2 text-sm font-semibold text-white hover:bg-blue-600"
                >
                  Listing Intelligence
                </Link>

                <Link
                  href="/admin/master-control/lead-routing"
                  className="inline-flex rounded-xl border border-white/20 px-4 py-2 text-sm font-semibold text-white hover:bg-white/10"
                >
                  Lead Routing
                </Link>

                <Link
                  href="/admin/master-control/lead-inbox"
                  className="inline-flex rounded-xl border border-white/20 px-4 py-2 text-sm font-semibold text-white hover:bg-white/10"
                >
                  Lead Inbox
                </Link>
              </div>
            </div>

            <div className="mt-5 space-y-3">
              <div className="rounded-xl bg-black/30 p-4">
                <p className="text-sm font-semibold">Search Intelligence</p>
                <p className="mt-1 text-xs text-gray-400">
                  Improve city, budget, property type, PG, rental, and service
                  matching.
                </p>
              </div>

              <div className="rounded-xl bg-black/30 p-4">
                <p className="text-sm font-semibold">Lead Routing</p>
                <p className="mt-1 text-xs text-gray-400">
                  Route inquiries to owner, HumanAgent, service partner, or
                  WhatsApp contact.
                </p>
              </div>

              <div className="rounded-xl bg-black/30 p-4">
                <p className="text-sm font-semibold">Operational Rules</p>
                <p className="mt-1 text-xs text-gray-400">
                  Keep business controls powerful while locking brand and design
                  identity.
                </p>
              </div>
            </div>
          </article>

          <article className="rounded-2xl border border-white/10 bg-white/10 p-5 shadow-sm">
            <h2 className="text-xl font-bold">Performance Overview</h2>

            <div className="mt-5 space-y-5">
              {performanceScores.map((item) => (
                <div key={item.name}>
                  <div className="mb-2 flex items-center justify-between text-sm">
                    <span>{item.name}</span>
                    <span className="font-semibold">{item.score}%</span>
                  </div>

                  <div className="h-3 rounded-full bg-black/40">
                    <div
                      className="h-3 rounded-full bg-blue-400"
                      style={{ width: `${item.score}%` }}
                    />
                  </div>
                </div>
              ))}
            </div>
          </article>
        </section>

        <section className="mb-6 rounded-2xl border border-white/10 bg-white/10 p-5 shadow-sm">
          <h2 className="text-xl font-bold">AI Listing Quality Gate</h2>
          <p className="mt-2 max-w-4xl text-sm text-gray-300">
            Future listing quality checks should turn messy human property input
            into structured, searchable, trusted listing data.
          </p>

          <div className="mt-5 grid gap-4 lg:grid-cols-3">
            {aiListingQualityGate.map((gate) => (
              <article
                key={gate.title}
                className="rounded-2xl border border-white/10 bg-black/30 p-4"
              >
                <div className="flex items-start justify-between gap-3">
                  <h3 className="font-bold">{gate.title}</h3>
                  <span className="rounded-full bg-emerald-400/20 px-3 py-1 text-xs font-semibold text-emerald-200">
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
                      className="rounded-xl bg-white/5 px-3 py-2 text-xs text-gray-300"
                    >
                      {check}
                    </li>
                  ))}
                </ul>
              </article>
            ))}
          </div>
        </section>

        <section className="mb-6 rounded-2xl border border-white/10 bg-white/10 p-5 shadow-sm">
          <h2 className="text-xl font-bold">Media Standardization</h2>
          <p className="mt-2 max-w-4xl text-sm text-gray-300">
            Property photos and walkthrough videos should follow a minimum
            standard so customers see every listing from a consistent, trusted
            perspective.
          </p>

          <div className="mt-5 grid gap-4 lg:grid-cols-3">
            {mediaStandards.map((standard) => (
              <article
                key={standard.title}
                className="rounded-2xl border border-white/10 bg-black/30 p-4"
              >
                <div className="flex items-start justify-between gap-3">
                  <h3 className="font-bold">{standard.title}</h3>
                  <span className="rounded-full bg-purple-400/20 px-3 py-1 text-xs font-semibold text-purple-200">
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
                      className="rounded-xl bg-white/5 px-3 py-2 text-xs text-gray-300"
                    >
                      {item}
                    </li>
                  ))}
                </ul>
              </article>
            ))}
          </div>
        </section>

        <section className="mb-6 rounded-2xl border border-white/10 bg-white/10 p-5 shadow-sm">
          <h2 className="text-xl font-bold">Role-Based AI Copilots</h2>
          <p className="mt-2 max-w-4xl text-sm text-gray-300">
            Do not build one generic chatbot. Each AI assistant should operate
            through role permissions, verified platform data, and audit logging.
          </p>

          <div className="mt-5 grid gap-4 md:grid-cols-2 xl:grid-cols-3">
            {roleBasedAICopilots.map((copilot) => (
              <article
                key={copilot.role}
                className="rounded-2xl border border-white/10 bg-black/30 p-4"
              >
                <h3 className="font-bold">{copilot.role}</h3>
                <p className="mt-2 text-sm leading-6 text-gray-300">
                  {copilot.purpose}
                </p>

                <ul className="mt-4 space-y-2">
                  {copilot.permissions.map((permission) => (
                    <li
                      key={permission}
                      className="rounded-xl bg-white/5 px-3 py-2 text-xs text-gray-300"
                    >
                      {permission}
                    </li>
                  ))}
                </ul>
              </article>
            ))}
          </div>
        </section>

        <section className="mb-6 rounded-2xl border border-white/10 bg-white/10 p-5 shadow-sm">
          <h2 className="text-xl font-bold">Admin Roles & Permission Locks</h2>
          <p className="mt-2 max-w-4xl text-sm text-gray-300">
            Some controls should be available, some should be hidden, and some
            should be locked behind Super Admin / Builder access.
          </p>

          <div className="mt-5 grid gap-4 md:grid-cols-2 xl:grid-cols-3">
            {adminPermissionRoles.map((role) => (
              <article
                key={role.role}
                className="rounded-2xl border border-white/10 bg-black/30 p-4"
              >
                <h3 className="font-bold">{role.role}</h3>
                <p className="mt-2 text-sm leading-6 text-gray-300">
                  {role.access}
                </p>

                {role.lockedAreas.length > 0 ? (
                  <ul className="mt-4 space-y-2">
                    {role.lockedAreas.map((area) => (
                      <li
                        key={area}
                        className="rounded-xl bg-red-400/10 px-3 py-2 text-xs text-red-100"
                      >
                        Locked: {area}
                      </li>
                    ))}
                  </ul>
                ) : (
                  <p className="mt-4 rounded-xl bg-emerald-400/10 px-3 py-2 text-xs text-emerald-100">
                    No locked areas in current prototype.
                  </p>
                )}
              </article>
            ))}
          </div>
        </section>

        <section className="rounded-2xl border border-white/10 bg-white/10 shadow-sm">
          <div className="flex flex-col gap-3 border-b border-white/10 p-5 sm:flex-row sm:items-center sm:justify-between">
            <div>
              <h2 className="text-xl font-bold">Immutable Admin Activity Log</h2>
              <p className="mt-1 text-sm text-gray-300">
                Append-only audit trail preview. Normal admins should not edit
                or delete these records.
              </p>
            </div>

            <Link
              href="/admin/master-control/audit-log"
              className="rounded-xl bg-blue-500 px-4 py-2 text-sm font-semibold text-white hover:bg-blue-600"
            >
              Open Full Log
            </Link>
          </div>

          <div className="divide-y divide-white/10">
            {typedAuditLogs.slice(0, 4).map((log) => (
              <article
                key={log.id}
                className="grid gap-3 p-5 md:grid-cols-[140px_120px_1fr_100px]"
              >
                <p className="text-sm text-gray-400">{log.time}</p>
                <p className="text-sm font-semibold">{log.actor}</p>
                <p className="text-sm text-gray-200">{log.action}</p>
                <p className="text-sm font-semibold text-blue-300">
                  {log.severity}
                </p>
              </article>
            ))}
          </div>
        </section>
      </div>
    </main>
  );
}
'@

Set-Content -Path $path -Value $newFile -Encoding UTF8

Write-Host "Master Control page patched successfully."
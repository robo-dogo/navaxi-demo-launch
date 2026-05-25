$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\app\admin\modules\page.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (!(Test-Path $file)) {
  Write-Host "Admin modules page not found:"
  Write-Host $file
  exit 1
}

Copy-Item $file "$backupDir\admin-modules.before-metro-station-$timestamp.tsx" -Force

$content = @'
import Link from "next/link";
import { adminModules } from "@/data/adminExpansion";

const statusClasses: Record<string, string> = {
  Active:
    "border-emerald-200 bg-emerald-50 text-emerald-800 dark:border-emerald-400/20 dark:bg-emerald-400/10 dark:text-emerald-200",
  Planned:
    "border-amber-200 bg-amber-50 text-amber-800 dark:border-amber-400/20 dark:bg-amber-400/10 dark:text-amber-200",
};

function getStatusClass(status: string) {
  return (
    statusClasses[status] ||
    "border-slate-200 bg-slate-50 text-slate-700 dark:border-white/10 dark:bg-white/10 dark:text-slate-200"
  );
}

const activeModules = adminModules.filter(
  (moduleItem) => moduleItem.status === "Active"
).length;

const plannedModules = adminModules.filter(
  (moduleItem) => moduleItem.status === "Planned"
).length;

const operationalShortcuts = [
  {
    title: "Master Control Room",
    href: "/admin/master-control",
    code: "MC",
    description:
      "Advanced command center for analytics, audit logs, listing intelligence, lead routing, and operational views.",
  },
  {
    title: "Listing Intelligence",
    href: "/admin/master-control/listing-intelligence",
    code: "LI",
    description:
      "AI-ready listing quality, search/filter control, media standards, and ranking logic.",
  },
  {
    title: "Lead Inbox",
    href: "/admin/master-control/lead-inbox",
    code: "IN",
    description:
      "Central view for property inquiries, service leads, HumanAgent assignment, and lead handling.",
  },
  {
    title: "Lead Routing",
    href: "/admin/master-control/lead-routing",
    code: "LR",
    description:
      "Control how leads route to owners, admins, HumanAgents, vendors, or service partners.",
  },
  {
    title: "Services",
    href: "/admin/services",
    code: "SV",
    description:
      "Manage modular business services, homepage availability, lead forms, and service workflows.",
  },
  {
    title: "HumanAgents",
    href: "/admin/human-agents",
    code: "HA",
    description:
      "Manage affiliate, referral, and field-agent architecture without touching public shell code.",
  },
  {
    title: "Homepage Sections",
    href: "/admin/homepage-sections",
    code: "HS",
    description:
      "Control safe homepage business variables without changing the locked visual identity.",
  },
  {
    title: "Audit Log",
    href: "/admin/master-control/audit-log",
    code: "AL",
    description:
      "Display immutable admin activity records and future append-only operational history.",
  },
] as const;

const roadmapCards = [
  {
    title: "Shell Propagation",
    status: "Active",
    description:
      "Public shell is locked. Admin uses a metro-station hub pattern to protect sensitive workrooms.",
  },
  {
    title: "AI Listing Quality Gate",
    status: "Planned",
    description:
      "Standardize property intake, required fields, media quality, and search readiness before listings become trusted.",
  },
  {
    title: "Role-Based AI Copilots",
    status: "Planned",
    description:
      "Separate Customer AI, Owner AI, HumanAgent AI, Admin AI, Vendor AI, and Builder AI by permission level.",
  },
  {
    title: "Immutable Audit System",
    status: "Planned",
    description:
      "Record important admin, lead, listing, service, module, and permission-sensitive actions in append-only logs.",
  },
] as const;

export default function AdminModulesPage() {
  return (
    <main className="min-h-screen bg-[#f8fafc] px-4 pb-16 pt-24 text-slate-950 dark:bg-slate-950 dark:text-white md:px-6 md:pt-28">
      <div className="mx-auto max-w-7xl space-y-6">
        <section className="overflow-hidden rounded-[2rem] bg-slate-950 p-6 text-white shadow-2xl ring-1 ring-slate-900/10 dark:ring-white/10 md:p-8">
          <div className="grid gap-6 lg:grid-cols-[1.15fr_0.85fr] lg:items-end">
            <div>
              <p className="text-xs font-black uppercase tracking-[0.25em] text-emerald-300">
                Admin Metro Station
              </p>

              <h1 className="mt-3 text-3xl font-black tracking-tight md:text-5xl">
                Module Controls
              </h1>

              <p className="mt-4 max-w-3xl text-sm font-semibold leading-6 text-slate-300 md:text-base">
                Safe routing hub for StayFinder admin workrooms. This page
                calls the advanced admin terminals without forcing the public
                shell into sensitive pages.
              </p>
            </div>

            <div className="grid grid-cols-3 gap-3">
              <div className="rounded-3xl bg-white/10 p-4 ring-1 ring-white/10">
                <p className="text-xs font-bold text-slate-300">Total</p>
                <p className="mt-2 text-3xl font-black">
                  {adminModules.length}
                </p>
              </div>

              <div className="rounded-3xl bg-emerald-400/10 p-4 ring-1 ring-emerald-400/20">
                <p className="text-xs font-bold text-emerald-200">Active</p>
                <p className="mt-2 text-3xl font-black">{activeModules}</p>
              </div>

              <div className="rounded-3xl bg-amber-400/10 p-4 ring-1 ring-amber-400/20">
                <p className="text-xs font-bold text-amber-200">Planned</p>
                <p className="mt-2 text-3xl font-black">{plannedModules}</p>
              </div>
            </div>
          </div>
        </section>

        <section className="rounded-[2rem] bg-white/80 p-5 shadow-sm ring-1 ring-slate-200/70 backdrop-blur dark:bg-white/5 dark:ring-white/10 md:p-6">
          <div className="mb-5 flex flex-col gap-2 md:flex-row md:items-end md:justify-between">
            <div>
              <p className="text-xs font-black uppercase tracking-[0.2em] text-blue-700 dark:text-blue-300">
                Platform routing
              </p>

              <h2 className="mt-2 text-2xl font-black">
                Control-room shortcuts
              </h2>

              <p className="mt-2 max-w-3xl text-sm font-semibold leading-6 text-slate-600 dark:text-slate-300">
                Enter the right admin workroom from here. Each room remains
                specialized and protected.
              </p>
            </div>

            <Link
              href="/admin"
              className="inline-flex rounded-full bg-slate-950 px-5 py-3 text-sm font-black text-white transition hover:bg-slate-800 dark:bg-white dark:text-slate-950"
            >
              Back to Main Admin
            </Link>
          </div>

          <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            {operationalShortcuts.map((shortcut) => (
              <Link
                key={shortcut.href}
                href={shortcut.href}
                className="group rounded-3xl border border-slate-200 bg-[#f8fafc] p-4 transition hover:-translate-y-0.5 hover:border-blue-300 hover:bg-white hover:shadow-lg dark:border-white/10 dark:bg-white/5 dark:hover:bg-white/10"
              >
                <div className="flex items-start gap-3">
                  <span className="grid h-11 w-11 shrink-0 place-items-center rounded-2xl bg-slate-950 text-xs font-black text-white transition group-hover:bg-blue-600 dark:bg-white dark:text-slate-950">
                    {shortcut.code}
                  </span>

                  <div>
                    <h3 className="font-black text-slate-950 dark:text-white">
                      {shortcut.title}
                    </h3>

                    <p className="mt-2 text-xs font-semibold leading-5 text-slate-600 dark:text-slate-300">
                      {shortcut.description}
                    </p>
                  </div>
                </div>
              </Link>
            ))}
          </div>
        </section>

        <section className="rounded-[2rem] bg-white/80 p-5 shadow-sm ring-1 ring-slate-200/70 backdrop-blur dark:bg-white/5 dark:ring-white/10 md:p-6">
          <div className="mb-5">
            <p className="text-xs font-black uppercase tracking-[0.2em] text-emerald-700 dark:text-emerald-300">
              Registered modules
            </p>

            <h2 className="mt-2 text-2xl font-black">Module Registry</h2>

            <p className="mt-2 max-w-3xl text-sm font-semibold leading-6 text-slate-600 dark:text-slate-300">
              Safe module cards connected to existing advanced admin pages.
            </p>
          </div>

          <div className="grid gap-4 md:grid-cols-2">
            {adminModules.map((moduleItem) => (
              <article
                key={moduleItem.name}
                className="rounded-3xl border border-slate-200 bg-[#f8fafc] p-5 shadow-sm dark:border-white/10 dark:bg-white/5"
              >
                <div className="flex items-start justify-between gap-4">
                  <div>
                    <h3 className="text-xl font-black">{moduleItem.name}</h3>

                    <p className="mt-2 text-sm font-semibold leading-6 text-slate-600 dark:text-slate-300">
                      {moduleItem.purpose}
                    </p>
                  </div>

                  <span
                    className={`shrink-0 rounded-full border px-3 py-1 text-xs font-black ${getStatusClass(
                      moduleItem.status
                    )}`}
                  >
                    {moduleItem.status}
                  </span>
                </div>

                <Link
                  href={moduleItem.route}
                  className="mt-5 inline-flex rounded-full bg-blue-600 px-4 py-2 text-sm font-black text-white transition hover:bg-blue-700"
                >
                  Open module
                </Link>
              </article>
            ))}
          </div>
        </section>

        <section className="rounded-[2rem] bg-white/80 p-5 shadow-sm ring-1 ring-slate-200/70 backdrop-blur dark:bg-white/5 dark:ring-white/10 md:p-6">
          <div className="mb-5">
            <p className="text-xs font-black uppercase tracking-[0.2em] text-purple-700 dark:text-purple-300">
              Roadmap
            </p>

            <h2 className="mt-2 text-2xl font-black">Expansion Roadmap</h2>

            <p className="mt-2 max-w-3xl text-sm font-semibold leading-6 text-slate-600 dark:text-slate-300">
              These are future operational layers. Keep the stable shell and
              current admin foundation protected while these mature.
            </p>
          </div>

          <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-4">
            {roadmapCards.map((card) => (
              <article
                key={card.title}
                className="rounded-3xl border border-slate-200 bg-[#f8fafc] p-4 dark:border-white/10 dark:bg-white/5"
              >
                <div className="flex items-start justify-between gap-3">
                  <h3 className="font-black">{card.title}</h3>

                  <span
                    className={`rounded-full border px-3 py-1 text-xs font-black ${getStatusClass(
                      card.status
                    )}`}
                  >
                    {card.status}
                  </span>
                </div>

                <p className="mt-3 text-sm font-semibold leading-6 text-slate-600 dark:text-slate-300">
                  {card.description}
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

Set-Content -Path $file -Value $content -Encoding UTF8

Write-Host ""
Write-Host "Admin Metro Station patch complete."
Write-Host "Updated:"
Write-Host $file
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir
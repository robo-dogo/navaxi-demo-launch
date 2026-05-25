$modulesPage = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app\app\admin\modules\page.tsx"

$modulesPageCode = @'
import Link from "next/link";
import { adminModules } from "@/data/adminExpansion";

const statusClasses: Record<string, string> = {
  Active: "bg-green-100 text-green-700 border-green-200",
  Planned: "bg-yellow-100 text-yellow-700 border-yellow-200",
};

function getStatusClass(status: string) {
  return statusClasses[status] || "bg-gray-100 text-gray-700 border-gray-200";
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
    description:
      "Advanced admin command center for analytics, audit logs, listing intelligence, lead routing, and operational views.",
  },
  {
    title: "Listing Intelligence",
    href: "/admin/master-control/listing-intelligence",
    description:
      "AI-ready listing quality, search/filter control, media standards, and ranking logic.",
  },
  {
    title: "Lead Inbox",
    href: "/admin/master-control/lead-inbox",
    description:
      "Central view for property inquiries, service leads, HumanAgent assignment, and lead handling.",
  },
  {
    title: "Lead Routing",
    href: "/admin/master-control/lead-routing",
    description:
      "Control how leads route to owners, admins, HumanAgents, vendors, or service partners.",
  },
] as const;

const roadmapCards = [
  {
    title: "Mobile / PWA Layer",
    status: "Planned",
    description:
      "Build strong mobile-first web app behavior before native iOS/Android apps.",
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
    <main className="min-h-screen bg-gray-50 px-4 py-8 text-gray-900">
      <div className="mx-auto max-w-7xl">
        <div className="mb-6 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <p className="text-sm font-semibold text-blue-600">Admin</p>
            <h1 className="text-3xl font-bold">Module Controls</h1>
            <p className="mt-2 max-w-4xl text-sm leading-6 text-gray-600">
              Control StayFinder business modules without touching the stable
              property, listing, and admin foundation. This page is the safe hub
              for advanced admin expansion.
            </p>
          </div>

          <div className="flex flex-wrap gap-2">
            <Link
              href="/admin"
              className="rounded-xl border bg-white px-4 py-2 text-sm font-semibold shadow-sm hover:bg-gray-100"
            >
              Back to Admin
            </Link>

            <Link
              href="/admin/master-control"
              className="rounded-xl border bg-white px-4 py-2 text-sm font-semibold shadow-sm hover:bg-gray-100"
            >
              Master Control
            </Link>
          </div>
        </div>

        <section className="mb-6 grid gap-4 md:grid-cols-3">
          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Total Modules</p>
            <p className="mt-2 text-3xl font-bold">{adminModules.length}</p>
          </div>

          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Active</p>
            <p className="mt-2 text-3xl font-bold">{activeModules}</p>
          </div>

          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Planned</p>
            <p className="mt-2 text-3xl font-bold">{plannedModules}</p>
          </div>
        </section>

        <section className="mb-6 rounded-2xl border border-blue-100 bg-blue-50 p-5 shadow-sm">
          <h2 className="text-lg font-bold text-blue-900">
            Protected Boundary
          </h2>
          <p className="mt-2 text-sm leading-6 text-blue-800">
            Business-owner controls can expand services, leads, homepage service
            sections, HumanAgents, and operations. They cannot rebrand
            StayFinder, change the visual identity, change the color system, or
            transform the site into another marketplace.
          </p>
        </section>

        <section className="mb-6 rounded-2xl border bg-white p-5 shadow-sm">
          <h2 className="text-xl font-bold">Operational Shortcuts</h2>
          <p className="mt-2 max-w-4xl text-sm leading-6 text-gray-600">
            Fast links into the advanced admin control rooms we have already
            wired.
          </p>

          <div className="mt-5 grid gap-4 md:grid-cols-2 xl:grid-cols-4">
            {operationalShortcuts.map((shortcut) => (
              <Link
                key={shortcut.href}
                href={shortcut.href}
                className="rounded-2xl border bg-gray-50 p-4 hover:bg-gray-100"
              >
                <h3 className="font-bold">{shortcut.title}</h3>
                <p className="mt-2 text-sm leading-6 text-gray-600">
                  {shortcut.description}
                </p>
              </Link>
            ))}
          </div>
        </section>

        <section className="mb-6">
          <div className="mb-4">
            <h2 className="text-xl font-bold">Module Registry</h2>
            <p className="mt-1 text-sm text-gray-600">
              Safe module cards connected to existing advanced admin pages.
            </p>
          </div>

          <div className="grid gap-4 md:grid-cols-2">
            {adminModules.map((moduleItem) => (
              <article
                key={moduleItem.name}
                className="rounded-2xl border bg-white p-5 shadow-sm"
              >
                <div className="flex items-start justify-between gap-4">
                  <div>
                    <h3 className="text-xl font-bold">{moduleItem.name}</h3>
                    <p className="mt-2 text-sm leading-6 text-gray-600">
                      {moduleItem.purpose}
                    </p>
                  </div>

                  <span
                    className={`rounded-full border px-3 py-1 text-xs font-bold ${getStatusClass(
                      moduleItem.status
                    )}`}
                  >
                    {moduleItem.status}
                  </span>
                </div>

                <Link
                  href={moduleItem.route}
                  className="mt-5 inline-flex rounded-xl bg-blue-600 px-4 py-2 text-sm font-semibold text-white hover:bg-blue-700"
                >
                  Open
                </Link>
              </article>
            ))}
          </div>
        </section>

        <section className="rounded-2xl border bg-white p-5 shadow-sm">
          <h2 className="text-xl font-bold">Expansion Roadmap</h2>
          <p className="mt-2 max-w-4xl text-sm leading-6 text-gray-600">
            These are high-value future layers. Keep them modular and separate
            so the stable property/admin foundation remains protected.
          </p>

          <div className="mt-5 grid gap-4 md:grid-cols-2 xl:grid-cols-4">
            {roadmapCards.map((card) => (
              <article key={card.title} className="rounded-2xl bg-gray-50 p-4">
                <div className="flex items-start justify-between gap-3">
                  <h3 className="font-bold">{card.title}</h3>
                  <span className="rounded-full border border-yellow-200 bg-yellow-100 px-3 py-1 text-xs font-bold text-yellow-700">
                    {card.status}
                  </span>
                </div>

                <p className="mt-3 text-sm leading-6 text-gray-600">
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

Set-Content -Path $modulesPage -Value $modulesPageCode -Encoding UTF8

Write-Host "Modules page patched successfully."
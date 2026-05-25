import Link from "next/link";
import { businessServices } from "@/data/adminExpansion";

const statusClasses: Record<string, string> = {
  Active: "bg-green-100 text-green-700 border-green-200",
  Draft: "bg-yellow-100 text-yellow-700 border-yellow-200",
  Planned: "bg-gray-100 text-gray-700 border-gray-200",
};

function getStatusClass(status: string) {
  return statusClasses[status] || "bg-gray-100 text-gray-700 border-gray-200";
}

const activeServices = businessServices.filter(
  (service) => service.status === "Active"
).length;

const totalLeads = businessServices.reduce(
  (total, service) => total + service.leads,
  0
);

const homepageReadyServices = businessServices.filter((service) => {
  const homepageSection = String(service.homepageSection);

  return homepageSection === "Allowed" || homepageSection === "Visible";
}).length;

const assignedAgentLinks = businessServices.reduce(
  (total, service) => total + service.assignedAgents.length,
  0
);

export default function AdminServicesPage() {
  return (
    <main className="min-h-screen bg-gray-50 px-4 py-8 text-gray-900">
      <div className="mx-auto max-w-7xl">
        <div className="mb-6 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <p className="text-sm font-semibold text-blue-600">Admin Module</p>
            <h1 className="text-3xl font-bold">Services</h1>
            <p className="mt-2 max-w-4xl text-sm leading-6 text-gray-600">
              Manage modular services that extend the StayFinder business
              without changing the core website identity. Services can create
              public pages, lead forms, homepage sections, partner workflows,
              and HumanAgent assignments.
            </p>
          </div>

          <div className="flex flex-wrap gap-2">
            <Link
              href="/admin/modules"
              className="rounded-xl border bg-white px-4 py-2 text-sm font-semibold shadow-sm hover:bg-gray-100"
            >
              Back to Modules
            </Link>

            <Link
              href="/admin/homepage-sections"
              className="rounded-xl border bg-white px-4 py-2 text-sm font-semibold shadow-sm hover:bg-gray-100"
            >
              Homepage Sections
            </Link>

            <Link
              href="/admin/master-control/lead-routing"
              className="rounded-xl border bg-white px-4 py-2 text-sm font-semibold shadow-sm hover:bg-gray-100"
            >
              Lead Routing
            </Link>
          </div>
        </div>

        <section className="mb-6 grid gap-4 md:grid-cols-4">
          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Total Services</p>
            <p className="mt-2 text-3xl font-bold">{businessServices.length}</p>
          </div>

          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Active Services</p>
            <p className="mt-2 text-3xl font-bold">{activeServices}</p>
          </div>

          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Service Leads</p>
            <p className="mt-2 text-3xl font-bold">{totalLeads}</p>
          </div>

          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Agent Links</p>
            <p className="mt-2 text-3xl font-bold">{assignedAgentLinks}</p>
          </div>
        </section>

        <section className="mb-6 rounded-2xl border border-blue-100 bg-blue-50 p-5">
          <h2 className="text-lg font-bold text-blue-900">
            Business Expansion Rule
          </h2>
          <p className="mt-2 text-sm leading-6 text-blue-800">
            The business owner can add useful property-related or collaborative
            services. The owner can control service visibility, lead forms,
            routing, pricing notes, and assigned agents. The owner cannot turn
            StayFinder into a different brand, ecommerce marketplace, or
            unrelated template from this panel.
          </p>
        </section>

        <section className="mb-6 rounded-2xl border bg-white p-5 shadow-sm">
          <h2 className="text-xl font-bold">Service Module Architecture</h2>
          <p className="mt-2 max-w-4xl text-sm leading-6 text-gray-600">
            Each service should eventually support a public page, admin control
            panel, lead form, HumanAgent/vendor assignment, AI support layer,
            homepage section option, lead routing rules, and audit logging.
          </p>

          <div className="mt-5 grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            <div className="rounded-xl bg-gray-50 p-4">
              <p className="text-sm font-semibold">Homepage-ready</p>
              <p className="mt-2 text-2xl font-bold">
                {homepageReadyServices}
              </p>
            </div>

            <div className="rounded-xl bg-gray-50 p-4">
              <p className="text-sm font-semibold">Lead forms</p>
              <p className="mt-2 text-2xl font-bold">
                {businessServices.length}
              </p>
            </div>

            <div className="rounded-xl bg-gray-50 p-4">
              <p className="text-sm font-semibold">Partner routing</p>
              <p className="mt-2 text-2xl font-bold">
                {businessServices.length}
              </p>
            </div>

            <div className="rounded-xl bg-gray-50 p-4">
              <p className="text-sm font-semibold">Brand-safe</p>
              <p className="mt-2 text-2xl font-bold">Locked</p>
            </div>
          </div>
        </section>

        <section className="grid gap-4 md:grid-cols-2">
          {businessServices.map((service) => (
            <article
              key={service.name}
              className="rounded-2xl border bg-white p-5 shadow-sm"
            >
              <div className="flex items-start justify-between gap-4">
                <div>
                  <p className="text-sm font-semibold text-gray-500">
                    {service.category}
                  </p>
                  <h2 className="mt-1 text-xl font-bold">{service.name}</h2>
                  <p className="mt-2 text-sm leading-6 text-gray-600">
                    {service.description}
                  </p>
                </div>

                <span
                  className={`rounded-full border px-3 py-1 text-xs font-bold ${getStatusClass(
                    service.status
                  )}`}
                >
                  {service.status}
                </span>
              </div>

              <div className="mt-5 rounded-xl bg-gray-50 p-4">
                <p className="text-sm font-semibold">Owner Controls</p>
                <p className="mt-1 text-sm leading-6 text-gray-600">
                  {service.ownerControl}
                </p>
              </div>

              <div className="mt-4 grid gap-3 sm:grid-cols-3">
                <div className="rounded-xl border bg-white p-3">
                  <p className="text-xs text-gray-500">Leads</p>
                  <p className="text-2xl font-bold">{service.leads}</p>
                </div>

                <div className="rounded-xl border bg-white p-3">
                  <p className="text-xs text-gray-500">Agents</p>
                  <p className="text-2xl font-bold">
                    {service.assignedAgents.length}
                  </p>
                </div>

                <div className="rounded-xl border bg-white p-3">
                  <p className="text-xs text-gray-500">Homepage</p>
                  <p className="text-sm font-bold">{service.homepageSection}</p>
                </div>
              </div>

              <div className="mt-5 rounded-xl border border-red-100 bg-red-50 p-4">
                <p className="text-sm font-semibold text-red-800">
                  Protected Identity Rule
                </p>
                <p className="mt-1 text-sm leading-6 text-red-700">
                  Service expansion is allowed. Brand transformation, core
                  color/theme changes, and marketplace conversion are blocked.
                </p>
              </div>

              <div className="mt-5 flex flex-wrap items-center justify-between gap-3">
                <p className="text-sm text-gray-500">
                  Route: {service.publicRoute}
                </p>

                <Link
                  href={service.route}
                  className="rounded-xl bg-blue-600 px-4 py-2 text-sm font-semibold text-white hover:bg-blue-700"
                >
                  Manage
                </Link>
              </div>
            </article>
          ))}
        </section>
      </div>
    </main>
  );
}



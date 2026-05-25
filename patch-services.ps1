$servicesPage = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app\app\admin\services\page.tsx"
$serviceSlugPage = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app\app\admin\services\[slug]\page.tsx"

$servicesPageCode = @'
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

const homepageReadyServices = businessServices.filter(
  (service) =>
    service.homepageSection === "Allowed" ||
    service.homepageSection === "Visible"
).length;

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
'@

$serviceSlugPageCode = @'
import Link from "next/link";
import { notFound } from "next/navigation";
import { businessServices } from "@/data/adminExpansion";

type ServiceManagePageProps = {
  params: Promise<{
    slug: string;
  }>;
};

const statusClasses: Record<string, string> = {
  Active: "bg-green-100 text-green-700 border-green-200",
  Draft: "bg-yellow-100 text-yellow-700 border-yellow-200",
  Planned: "bg-gray-100 text-gray-700 border-gray-200",
};

function getStatusClass(status: string) {
  return statusClasses[status] || "bg-gray-100 text-gray-700 border-gray-200";
}

export default async function ServiceManagePage({
  params,
}: ServiceManagePageProps) {
  const { slug } = await params;
  const service = businessServices.find((item) => item.slug === slug);

  if (!service) {
    notFound();
  }

  const serviceReadinessItems = [
    {
      label: "Public Page",
      value: service.publicRoute,
      status: "Ready path",
    },
    {
      label: "Lead Form",
      value: `${service.formFields.length} fields`,
      status: "Configured",
    },
    {
      label: "Routing",
      value: service.leadRouting,
      status: "Mock rule",
    },
    {
      label: "Homepage",
      value: service.homepageSection,
      status: "Visibility rule",
    },
  ];

  return (
    <main className="min-h-screen bg-gray-50 px-4 py-8 text-gray-900">
      <div className="mx-auto max-w-7xl">
        <div className="mb-6 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <p className="text-sm font-semibold text-blue-600">
              Service Management
            </p>
            <h1 className="text-3xl font-bold">{service.name}</h1>
            <p className="mt-2 max-w-4xl text-sm leading-6 text-gray-600">
              {service.description}
            </p>
          </div>

          <div className="flex flex-wrap gap-2">
            <Link
              href="/admin/services"
              className="rounded-xl border bg-white px-4 py-2 text-sm font-semibold shadow-sm hover:bg-gray-100"
            >
              Back to Services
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

            <Link
              href="/admin/modules"
              className="rounded-xl border bg-white px-4 py-2 text-sm font-semibold shadow-sm hover:bg-gray-100"
            >
              Modules
            </Link>
          </div>
        </div>

        <section className="mb-6 grid gap-4 md:grid-cols-4">
          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Status</p>
            <span
              className={`mt-3 inline-flex rounded-full border px-3 py-1 text-xs font-bold ${getStatusClass(
                service.status
              )}`}
            >
              {service.status}
            </span>
          </div>

          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Category</p>
            <p className="mt-2 text-xl font-bold">{service.category}</p>
          </div>

          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Leads</p>
            <p className="mt-2 text-3xl font-bold">{service.leads}</p>
          </div>

          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Homepage Section</p>
            <p className="mt-2 text-lg font-bold">{service.homepageSection}</p>
          </div>
        </section>

        <section className="mb-6 rounded-2xl border border-blue-100 bg-blue-50 p-5">
          <h2 className="text-lg font-bold text-blue-900">
            Service Control Boundary
          </h2>
          <p className="mt-2 text-sm leading-6 text-blue-800">
            This page controls business variables for this service: visibility,
            pricing mode, form fields, routing, assigned agents, and public page
            connection. It must not control StayFinder identity, core layout,
            theme, or builder-level template behavior.
          </p>
        </section>

        <section className="mb-6 grid gap-4 lg:grid-cols-2">
          <article className="rounded-2xl border bg-white p-5 shadow-sm">
            <h2 className="text-xl font-bold">Business Configuration</h2>

            <div className="mt-5 space-y-4">
              <div className="rounded-xl bg-gray-50 p-4">
                <p className="text-sm font-semibold">Pricing Mode</p>
                <p className="mt-1 text-sm text-gray-600">
                  {service.pricingMode}
                </p>
              </div>

              <div className="rounded-xl bg-gray-50 p-4">
                <p className="text-sm font-semibold">Lead Routing</p>
                <p className="mt-1 text-sm leading-6 text-gray-600">
                  {service.leadRouting}
                </p>
              </div>

              <div className="rounded-xl bg-gray-50 p-4">
                <p className="text-sm font-semibold">Public Route</p>
                <p className="mt-1 text-sm text-gray-600">
                  {service.publicRoute}
                </p>
              </div>

              <div className="rounded-xl bg-gray-50 p-4">
                <p className="text-sm font-semibold">Owner Control Scope</p>
                <p className="mt-1 text-sm leading-6 text-gray-600">
                  {service.ownerControl}
                </p>
              </div>
            </div>
          </article>

          <article className="rounded-2xl border bg-white p-5 shadow-sm">
            <h2 className="text-xl font-bold">Assigned HumanAgents</h2>
            <p className="mt-2 text-sm text-gray-600">
              Agents should only receive leads that match assigned services,
              approval status, and routing rules.
            </p>

            <div className="mt-5 flex flex-wrap gap-2">
              {service.assignedAgents.length > 0 ? (
                service.assignedAgents.map((agent) => (
                  <span
                    key={agent}
                    className="rounded-full bg-blue-50 px-3 py-1 text-sm font-semibold text-blue-700"
                  >
                    {agent}
                  </span>
                ))
              ) : (
                <p className="text-sm text-gray-600">
                  No HumanAgents assigned yet.
                </p>
              )}
            </div>

            <button className="mt-5 rounded-xl bg-blue-600 px-4 py-2 text-sm font-semibold text-white hover:bg-blue-700">
              Assign Agent
            </button>
          </article>
        </section>

        <section className="mb-6 rounded-2xl border bg-white p-5 shadow-sm">
          <h2 className="text-xl font-bold">Service Readiness</h2>
          <p className="mt-2 max-w-4xl text-sm leading-6 text-gray-600">
            Each service should become a controlled module with public page,
            lead form, routing, homepage visibility, vendor/agent assignment,
            and audit-log readiness.
          </p>

          <div className="mt-5 grid gap-4 md:grid-cols-2 xl:grid-cols-4">
            {serviceReadinessItems.map((item) => (
              <div key={item.label} className="rounded-xl bg-gray-50 p-4">
                <p className="text-sm font-semibold">{item.label}</p>
                <p className="mt-2 text-sm leading-6 text-gray-600">
                  {item.value}
                </p>
                <p className="mt-3 rounded-full bg-white px-3 py-1 text-xs font-bold text-blue-700">
                  {item.status}
                </p>
              </div>
            ))}
          </div>
        </section>

        <section className="mb-6 grid gap-4 lg:grid-cols-3">
          <article className="rounded-2xl border bg-white p-5 shadow-sm">
            <h2 className="text-xl font-bold">Lead Form Fields</h2>

            <ul className="mt-4 space-y-2">
              {service.formFields.map((field) => (
                <li
                  key={field}
                  className="rounded-xl border bg-gray-50 px-4 py-3 text-sm font-medium"
                >
                  {field}
                </li>
              ))}
            </ul>

            <button className="mt-5 rounded-xl border px-4 py-2 text-sm font-semibold hover:bg-gray-100">
              Edit Fields
            </button>
          </article>

          <article className="rounded-2xl border bg-white p-5 shadow-sm">
            <h2 className="text-xl font-bold">Allowed Controls</h2>

            <ul className="mt-4 space-y-2">
              {service.allowedControls.map((control) => (
                <li
                  key={control}
                  className="rounded-xl bg-green-50 px-4 py-3 text-sm text-green-800"
                >
                  {control}
                </li>
              ))}
            </ul>
          </article>

          <article className="rounded-2xl border bg-white p-5 shadow-sm">
            <h2 className="text-xl font-bold">Blocked Controls</h2>

            <ul className="mt-4 space-y-2">
              {service.blockedControls.map((control) => (
                <li
                  key={control}
                  className="rounded-xl bg-red-50 px-4 py-3 text-sm text-red-800"
                >
                  {control}
                </li>
              ))}
            </ul>
          </article>
        </section>

        <section className="rounded-2xl border bg-white p-5 shadow-sm">
          <h2 className="text-xl font-bold">Service Actions</h2>

          <div className="mt-5 grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            <button className="rounded-xl bg-blue-600 px-4 py-3 text-sm font-semibold text-white hover:bg-blue-700">
              Save Service Draft
            </button>

            <button className="rounded-xl border px-4 py-3 text-sm font-semibold hover:bg-gray-100">
              Preview Public Page
            </button>

            <button className="rounded-xl border px-4 py-3 text-sm font-semibold hover:bg-gray-100">
              Connect Homepage Section
            </button>

            <button className="rounded-xl border px-4 py-3 text-sm font-semibold hover:bg-gray-100">
              View Related Leads
            </button>
          </div>
        </section>
      </div>
    </main>
  );
}
'@

Set-Content -Path $servicesPage -Value $servicesPageCode -Encoding UTF8
Set-Content -LiteralPath $serviceSlugPage -Value $serviceSlugPageCode -Encoding UTF8

Write-Host "Services pages patched successfully."
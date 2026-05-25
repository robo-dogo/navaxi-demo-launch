$agentsPage = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app\app\admin\human-agents\page.tsx"
$agentSlugPage = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app\app\admin\human-agents\[slug]\page.tsx"

$agentsPageCode = @'
import Link from "next/link";
import { businessServices, humanAgents } from "@/data/adminExpansion";

const statusClasses: Record<string, string> = {
  Approved: "bg-green-100 text-green-700 border-green-200",
  Pending: "bg-yellow-100 text-yellow-700 border-yellow-200",
  Review: "bg-blue-100 text-blue-700 border-blue-200",
};

function getStatusClass(status: string) {
  return statusClasses[status] || "bg-gray-100 text-gray-700 border-gray-200";
}

function parseMoney(value: string) {
  const numericValue = Number(value.replace(/[^0-9]/g, ""));
  return Number.isFinite(numericValue) ? numericValue : 0;
}

function formatInr(value: number) {
  return new Intl.NumberFormat("en-IN", {
    style: "currency",
    currency: "INR",
    maximumFractionDigits: 0,
  }).format(value);
}

export default function HumanAgentsPage() {
  const totalLeads = humanAgents.reduce((sum, agent) => sum + agent.leads, 0);

  const totalCommission = humanAgents.reduce((sum, agent) => {
    return sum + parseMoney(agent.commission);
  }, 0);

  const approvedAgents = humanAgents.filter(
    (agent) => agent.status === "Approved"
  ).length;

  const pendingOrReviewAgents = humanAgents.filter(
    (agent) => agent.status !== "Approved"
  ).length;

  const activeServiceLinks = businessServices.reduce(
    (sum, service) => sum + service.assignedAgents.length,
    0
  );

  return (
    <main className="min-h-screen bg-gray-50 px-4 py-8 text-gray-900">
      <div className="mx-auto max-w-7xl">
        <div className="mb-6 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <p className="text-sm font-semibold text-blue-600">Admin Module</p>
            <h1 className="text-3xl font-bold">HumanAgents</h1>
            <p className="mt-2 max-w-4xl text-sm leading-6 text-gray-600">
              Manage affiliate, referral, and field agents who can promote
              StayFinder services, generate verified leads, support property
              visits, and operate inside clear permission boundaries.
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
              href="/admin/services"
              className="rounded-xl border bg-white px-4 py-2 text-sm font-semibold shadow-sm hover:bg-gray-100"
            >
              Services
            </Link>

            <Link
              href="/admin/master-control/lead-routing"
              className="rounded-xl border bg-white px-4 py-2 text-sm font-semibold shadow-sm hover:bg-gray-100"
            >
              Lead Routing
            </Link>
          </div>
        </div>

        <section className="mb-6 grid gap-4 md:grid-cols-5">
          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Total Agents</p>
            <p className="mt-2 text-3xl font-bold">{humanAgents.length}</p>
          </div>

          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Approved</p>
            <p className="mt-2 text-3xl font-bold">{approvedAgents}</p>
          </div>

          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Needs Review</p>
            <p className="mt-2 text-3xl font-bold">{pendingOrReviewAgents}</p>
          </div>

          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Leads Generated</p>
            <p className="mt-2 text-3xl font-bold">{totalLeads}</p>
          </div>

          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Tracked Commission</p>
            <p className="mt-2 text-2xl font-bold">
              {formatInr(totalCommission)}
            </p>
          </div>
        </section>

        <section className="mb-6 rounded-2xl border border-blue-100 bg-blue-50 p-5">
          <h2 className="text-lg font-bold text-blue-900">
            HumanAgent Operating Rule
          </h2>
          <p className="mt-2 text-sm leading-6 text-blue-800">
            HumanAgents can sell, refer, verify, and support assigned services.
            They cannot change StayFinder branding, access builder-level control,
            edit immutable logs, or modify the global property database directly.
          </p>
        </section>

        <section className="mb-6 rounded-2xl border bg-white p-5 shadow-sm">
          <h2 className="text-xl font-bold">Agent System Architecture</h2>
          <p className="mt-2 max-w-4xl text-sm leading-6 text-gray-600">
            HumanAgents should eventually support signup, approval, profiles,
            assigned services, referral tracking, lead tracking, commission
            rules, payout tracking, AI mentor support, performance analytics,
            and audit logging.
          </p>

          <div className="mt-5 grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            <div className="rounded-xl bg-gray-50 p-4">
              <p className="text-sm font-semibold">Service Links</p>
              <p className="mt-2 text-2xl font-bold">{activeServiceLinks}</p>
            </div>

            <div className="rounded-xl bg-gray-50 p-4">
              <p className="text-sm font-semibold">Approval Flow</p>
              <p className="mt-2 text-2xl font-bold">Required</p>
            </div>

            <div className="rounded-xl bg-gray-50 p-4">
              <p className="text-sm font-semibold">Payout Control</p>
              <p className="mt-2 text-2xl font-bold">Tracked</p>
            </div>

            <div className="rounded-xl bg-gray-50 p-4">
              <p className="text-sm font-semibold">Audit Ready</p>
              <p className="mt-2 text-2xl font-bold">Planned</p>
            </div>
          </div>
        </section>

        <section className="rounded-2xl border bg-white shadow-sm">
          <div className="border-b p-5">
            <h2 className="text-xl font-bold">Agent Registry</h2>
            <p className="mt-1 text-sm text-gray-600">
              Agent profiles, approval status, assigned services, leads,
              commission, payout state, and control boundaries.
            </p>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full min-w-[1000px] text-left text-sm">
              <thead className="bg-gray-100 text-gray-600">
                <tr>
                  <th className="px-5 py-3">Agent</th>
                  <th className="px-5 py-3">Location</th>
                  <th className="px-5 py-3">Assigned Services</th>
                  <th className="px-5 py-3">Status</th>
                  <th className="px-5 py-3">Leads</th>
                  <th className="px-5 py-3">Commission</th>
                  <th className="px-5 py-3">Payout</th>
                  <th className="px-5 py-3">Action</th>
                </tr>
              </thead>

              <tbody>
                {humanAgents.map((agent) => (
                  <tr key={agent.name} className="border-t">
                    <td className="px-5 py-4">
                      <div className="font-semibold">{agent.name}</div>
                      <div className="text-xs text-gray-500">{agent.role}</div>
                    </td>

                    <td className="px-5 py-4">
                      <div>{agent.city}</div>
                      <div className="text-xs text-gray-500">{agent.area}</div>
                    </td>

                    <td className="px-5 py-4">
                      <div className="flex flex-wrap gap-2">
                        {agent.services.map((service) => (
                          <span
                            key={service}
                            className="rounded-full bg-gray-100 px-3 py-1 text-xs font-medium"
                          >
                            {service}
                          </span>
                        ))}
                      </div>
                    </td>

                    <td className="px-5 py-4">
                      <span
                        className={`rounded-full border px-3 py-1 text-xs font-bold ${getStatusClass(
                          agent.status
                        )}`}
                      >
                        {agent.status}
                      </span>
                    </td>

                    <td className="px-5 py-4 font-semibold">{agent.leads}</td>

                    <td className="px-5 py-4 font-semibold">
                      {agent.commission}
                    </td>

                    <td className="px-5 py-4 text-xs text-gray-600">
                      {agent.payoutStatus}
                    </td>

                    <td className="px-5 py-4">
                      <Link
                        href={agent.route}
                        className="rounded-lg bg-blue-600 px-3 py-2 text-xs font-semibold text-white hover:bg-blue-700"
                      >
                        Manage
                      </Link>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </section>
      </div>
    </main>
  );
}
'@

$agentSlugPageCode = @'
import Link from "next/link";
import { notFound } from "next/navigation";
import { businessServices, humanAgents } from "@/data/adminExpansion";

type HumanAgentManagePageProps = {
  params: Promise<{
    slug: string;
  }>;
};

const statusClasses: Record<string, string> = {
  Approved: "bg-green-100 text-green-700 border-green-200",
  Pending: "bg-yellow-100 text-yellow-700 border-yellow-200",
  Review: "bg-blue-100 text-blue-700 border-blue-200",
};

function getStatusClass(status: string) {
  return statusClasses[status] || "bg-gray-100 text-gray-700 border-gray-200";
}

export default async function HumanAgentManagePage({
  params,
}: HumanAgentManagePageProps) {
  const { slug } = await params;
  const agent = humanAgents.find((item) => item.slug === slug);

  if (!agent) {
    notFound();
  }

  const linkedServices = businessServices.filter((service) =>
    service.assignedAgents.includes(agent.name)
  );

  return (
    <main className="min-h-screen bg-gray-50 px-4 py-8 text-gray-900">
      <div className="mx-auto max-w-7xl">
        <div className="mb-6 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <p className="text-sm font-semibold text-blue-600">
              HumanAgent Management
            </p>
            <h1 className="text-3xl font-bold">{agent.name}</h1>
            <p className="mt-2 max-w-4xl text-sm leading-6 text-gray-600">
              {agent.profileNotes}
            </p>
          </div>

          <div className="flex flex-wrap gap-2">
            <Link
              href="/admin/human-agents"
              className="rounded-xl border bg-white px-4 py-2 text-sm font-semibold shadow-sm hover:bg-gray-100"
            >
              Back to HumanAgents
            </Link>

            <Link
              href="/admin/services"
              className="rounded-xl border bg-white px-4 py-2 text-sm font-semibold shadow-sm hover:bg-gray-100"
            >
              Services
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

        <section className="mb-6 grid gap-4 md:grid-cols-5">
          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Status</p>
            <span
              className={`mt-3 inline-flex rounded-full border px-3 py-1 text-xs font-bold ${getStatusClass(
                agent.status
              )}`}
            >
              {agent.status}
            </span>
          </div>

          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Role</p>
            <p className="mt-2 text-xl font-bold">{agent.role}</p>
          </div>

          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Leads</p>
            <p className="mt-2 text-3xl font-bold">{agent.leads}</p>
          </div>

          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Conversion</p>
            <p className="mt-2 text-2xl font-bold">{agent.conversionRate}</p>
          </div>

          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Commission</p>
            <p className="mt-2 text-2xl font-bold">{agent.commission}</p>
          </div>
        </section>

        <section className="mb-6 rounded-2xl border border-blue-100 bg-blue-50 p-5">
          <h2 className="text-lg font-bold text-blue-900">
            HumanAgent Permission Boundary
          </h2>
          <p className="mt-2 text-sm leading-6 text-blue-800">
            This agent can support assigned leads and assigned services only.
            The agent cannot change StayFinder branding, edit the full property
            database directly, access Master Control, or edit immutable audit
            logs.
          </p>
        </section>

        <section className="mb-6 grid gap-4 lg:grid-cols-2">
          <article className="rounded-2xl border bg-white p-5 shadow-sm">
            <h2 className="text-xl font-bold">Agent Profile</h2>

            <div className="mt-5 space-y-4">
              <div className="rounded-xl bg-gray-50 p-4">
                <p className="text-sm font-semibold">Phone</p>
                <p className="mt-1 text-sm text-gray-600">{agent.phone}</p>
              </div>

              <div className="rounded-xl bg-gray-50 p-4">
                <p className="text-sm font-semibold">Location</p>
                <p className="mt-1 text-sm text-gray-600">
                  {agent.area}, {agent.city}
                </p>
              </div>

              <div className="rounded-xl bg-gray-50 p-4">
                <p className="text-sm font-semibold">Verification</p>
                <p className="mt-1 text-sm text-gray-600">
                  {agent.verification}
                </p>
              </div>

              <div className="rounded-xl bg-gray-50 p-4">
                <p className="text-sm font-semibold">Joined</p>
                <p className="mt-1 text-sm text-gray-600">{agent.joined}</p>
              </div>
            </div>
          </article>

          <article className="rounded-2xl border bg-white p-5 shadow-sm">
            <h2 className="text-xl font-bold">Performance & Payout</h2>

            <div className="mt-5 grid gap-4 sm:grid-cols-2">
              <div className="rounded-xl bg-gray-50 p-4">
                <p className="text-sm font-semibold">Last Activity</p>
                <p className="mt-2 text-2xl font-bold">{agent.lastActivity}</p>
              </div>

              <div className="rounded-xl bg-gray-50 p-4">
                <p className="text-sm font-semibold">Payout Status</p>
                <p className="mt-1 text-sm text-gray-600">
                  {agent.payoutStatus}
                </p>
              </div>

              <div className="rounded-xl bg-gray-50 p-4">
                <p className="text-sm font-semibold">Bank Status</p>
                <p className="mt-1 text-sm text-gray-600">
                  {agent.bankStatus}
                </p>
              </div>

              <div className="rounded-xl bg-gray-50 p-4">
                <p className="text-sm font-semibold">Linked Services</p>
                <p className="mt-2 text-2xl font-bold">
                  {linkedServices.length}
                </p>
              </div>
            </div>
          </article>
        </section>

        <section className="mb-6 rounded-2xl border bg-white p-5 shadow-sm">
          <h2 className="text-xl font-bold">Assigned Services</h2>

          <div className="mt-5 grid gap-4 md:grid-cols-3">
            {agent.assignedServices.map((service) => (
              <article
                key={service.name}
                className="rounded-xl border bg-gray-50 p-4"
              >
                <p className="font-semibold">{service.name}</p>
                <p className="mt-2 text-sm text-gray-600">
                  Status: {service.status}
                </p>
                <p className="mt-1 text-sm text-gray-600">
                  Leads: {service.leads}
                </p>
              </article>
            ))}
          </div>

          <button className="mt-5 rounded-xl bg-blue-600 px-4 py-2 text-sm font-semibold text-white hover:bg-blue-700">
            Assign Service
          </button>
        </section>

        <section className="mb-6 rounded-2xl border bg-white p-5 shadow-sm">
          <h2 className="text-xl font-bold">Service Module Links</h2>
          <p className="mt-2 text-sm text-gray-600">
            These are business service modules currently linked to this agent by
            name.
          </p>

          <div className="mt-5 grid gap-4 md:grid-cols-2">
            {linkedServices.length > 0 ? (
              linkedServices.map((service) => (
                <Link
                  key={service.name}
                  href={service.route}
                  className="rounded-xl border bg-gray-50 p-4 hover:bg-gray-100"
                >
                  <p className="font-semibold">{service.name}</p>
                  <p className="mt-1 text-sm text-gray-600">
                    {service.category}
                  </p>
                  <p className="mt-2 text-sm text-gray-600">
                    Leads: {service.leads}
                  </p>
                </Link>
              ))
            ) : (
              <p className="text-sm text-gray-600">
                No service modules linked to this agent yet.
              </p>
            )}
          </div>
        </section>

        <section className="mb-6 grid gap-4 lg:grid-cols-2">
          <article className="rounded-2xl border bg-white p-5 shadow-sm">
            <h2 className="text-xl font-bold">Allowed Admin Controls</h2>

            <ul className="mt-4 space-y-2">
              {agent.allowedControls.map((control) => (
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
              {agent.blockedControls.map((control) => (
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
          <h2 className="text-xl font-bold">Agent Actions</h2>

          <div className="mt-5 grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            <button className="rounded-xl bg-blue-600 px-4 py-3 text-sm font-semibold text-white hover:bg-blue-700">
              Save Agent Notes
            </button>

            <button className="rounded-xl border px-4 py-3 text-sm font-semibold hover:bg-gray-100">
              Review Leads
            </button>

            <button className="rounded-xl border px-4 py-3 text-sm font-semibold hover:bg-gray-100">
              Update Payout
            </button>

            <button className="rounded-xl border border-red-200 px-4 py-3 text-sm font-semibold text-red-700 hover:bg-red-50">
              Suspend Agent
            </button>
          </div>
        </section>
      </div>
    </main>
  );
}
'@

Set-Content -Path $agentsPage -Value $agentsPageCode -Encoding UTF8
Set-Content -LiteralPath $agentSlugPage -Value $agentSlugPageCode -Encoding UTF8

Write-Host "HumanAgents pages patched successfully."
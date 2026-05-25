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
    (service.assignedAgents as readonly string[]).includes(agent.name)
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
            <p className="mt-2 text-2xl font-bold">{formatInr(parseMoney(agent.commission))}</p>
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




$path = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app\app\admin\master-control\lead-inbox\page.tsx"

$newFile = @'
import Link from "next/link";
import { businessServices, humanAgents } from "@/data/adminExpansion";
import {
  adminLeads,
  type LeadPriority,
  type LeadStatus,
} from "@/data/adminLeads";

type HumanAgent = {
  name: string;
  status: string;
  role: string;
  city: string;
  area: string;
  leads: number;
  conversionRate: string;
  services: readonly string[];
};

type BusinessService = {
  name: string;
  category: string;
  status: string;
  leads: number;
  leadRouting: string;
  assignedAgents: readonly string[];
};

const typedHumanAgents = humanAgents as readonly HumanAgent[];
const typedBusinessServices = businessServices as readonly BusinessService[];

const statusClasses: Record<LeadStatus, string> = {
  New: "bg-blue-100 text-blue-700 border-blue-200",
  Contacted: "bg-yellow-100 text-yellow-700 border-yellow-200",
  Assigned: "bg-purple-100 text-purple-700 border-purple-200",
  Closed: "bg-green-100 text-green-700 border-green-200",
  Review: "bg-red-100 text-red-700 border-red-200",
};

const priorityClasses: Record<LeadPriority, string> = {
  High: "bg-red-100 text-red-700 border-red-200",
  Medium: "bg-yellow-100 text-yellow-700 border-yellow-200",
  Low: "bg-gray-100 text-gray-700 border-gray-200",
};

const serviceStatusClasses: Record<string, string> = {
  Active: "bg-green-100 text-green-700 border-green-200",
  Planned: "bg-gray-100 text-gray-700 border-gray-200",
  Pending: "bg-yellow-100 text-yellow-700 border-yellow-200",
  Review: "bg-orange-100 text-orange-700 border-orange-200",
  Approved: "bg-green-100 text-green-700 border-green-200",
};

function getServiceStatusClass(status: string) {
  return (
    serviceStatusClasses[status] ||
    "bg-gray-100 text-gray-700 border-gray-200"
  );
}

export default function LeadInboxPage() {
  const highPriorityLeads = adminLeads.filter(
    (lead) => lead.priority === "High"
  ).length;

  const assignedLeads = adminLeads.filter(
    (lead) => lead.status === "Assigned"
  ).length;

  const reviewLeads = adminLeads.filter(
    (lead) => lead.status === "Review"
  ).length;

  const openLeads = adminLeads.filter((lead) => lead.status !== "Closed")
    .length;

  const approvedAgents = typedHumanAgents.filter(
    (agent) => agent.status === "Approved"
  ).length;

  const activeServices = typedBusinessServices.filter(
    (service) => service.status === "Active"
  ).length;

  return (
    <main className="min-h-screen bg-gray-950 px-4 py-8 text-white">
      <div className="mx-auto max-w-7xl">
        <div className="mb-6 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <p className="text-sm font-semibold text-blue-300">
              Master Control
            </p>
            <h1 className="text-3xl font-bold">Lead Inbox</h1>
            <p className="mt-2 max-w-4xl text-sm text-gray-300">
              Central mock inbox for property inquiries, service leads,
              HumanAgent assignments, partner-routing review, and permission-safe
              lead handling.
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
              href="/admin/master-control/lead-routing"
              className="rounded-xl border border-white/20 bg-white/10 px-4 py-2 text-sm font-semibold hover:bg-white/20"
            >
              Lead Routing
            </Link>

            <Link
              href="/admin/human-agents"
              className="rounded-xl border border-white/20 bg-white/10 px-4 py-2 text-sm font-semibold hover:bg-white/20"
            >
              HumanAgents
            </Link>

            <Link
              href="/admin/services"
              className="rounded-xl border border-white/20 bg-white/10 px-4 py-2 text-sm font-semibold hover:bg-white/20"
            >
              Services
            </Link>
          </div>
        </div>

        <section className="mb-6 grid gap-4 md:grid-cols-3 xl:grid-cols-6">
          <div className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <p className="text-sm text-gray-300">Total Leads</p>
            <p className="mt-2 text-3xl font-bold">{adminLeads.length}</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <p className="text-sm text-gray-300">Open Leads</p>
            <p className="mt-2 text-3xl font-bold">{openLeads}</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <p className="text-sm text-gray-300">High Priority</p>
            <p className="mt-2 text-3xl font-bold">{highPriorityLeads}</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <p className="text-sm text-gray-300">Assigned</p>
            <p className="mt-2 text-3xl font-bold">{assignedLeads}</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <p className="text-sm text-gray-300">Needs Review</p>
            <p className="mt-2 text-3xl font-bold">{reviewLeads}</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <p className="text-sm text-gray-300">Approved Agents</p>
            <p className="mt-2 text-3xl font-bold">{approvedAgents}</p>
          </div>
        </section>

        <section className="mb-6 rounded-2xl border border-blue-400/30 bg-blue-400/10 p-5">
          <h2 className="text-lg font-bold text-blue-200">
            Lead Handling Rule
          </h2>
          <p className="mt-2 text-sm leading-6 text-blue-100">
            Leads can be reviewed, assigned, and routed. Real WhatsApp,
            notification, database, and partner systems connect later after the
            mock control flow is stable. Every real lead action should eventually
            create an audit-log event.
          </p>
        </section>

        <section className="mb-6 grid gap-4 lg:grid-cols-2">
          <article className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <h2 className="text-xl font-bold">Agent Assignment Readiness</h2>
            <p className="mt-2 text-sm text-gray-300">
              HumanAgents should only receive assigned, permission-safe leads
              based on their approval status and service coverage.
            </p>

            <div className="mt-5 space-y-3">
              {typedHumanAgents.map((agent) => (
                <div
                  key={agent.name}
                  className="rounded-xl border border-white/10 bg-black/30 p-4"
                >
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <div>
                      <p className="font-semibold">{agent.name}</p>
                      <p className="mt-1 text-xs text-gray-400">
                        {agent.role} · {agent.city} · {agent.area}
                      </p>
                    </div>

                    <span
                      className={`rounded-full border px-3 py-1 text-xs font-bold ${getServiceStatusClass(
                        agent.status
                      )}`}
                    >
                      {agent.status}
                    </span>
                  </div>

                  <div className="mt-3 grid grid-cols-2 gap-3 text-sm">
                    <div>
                      <p className="text-gray-400">Current Leads</p>
                      <p className="text-xl font-bold">{agent.leads}</p>
                    </div>

                    <div>
                      <p className="text-gray-400">Conversion</p>
                      <p className="text-xl font-bold">
                        {agent.conversionRate}
                      </p>
                    </div>
                  </div>

                  <div className="mt-3 flex flex-wrap gap-2">
                    {agent.services.map((service) => (
                      <span
                        key={service}
                        className="rounded-full bg-white/10 px-3 py-1 text-xs text-gray-300"
                      >
                        {service}
                      </span>
                    ))}
                  </div>
                </div>
              ))}
            </div>
          </article>

          <article className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <h2 className="text-xl font-bold">Service Routing Readiness</h2>
            <p className="mt-2 text-sm text-gray-300">
              Service leads should route only to approved workflows, assigned
              agents, and safe business-owner controls.
            </p>

            <div className="mt-5 space-y-3">
              {typedBusinessServices.map((service) => (
                <div
                  key={service.name}
                  className="rounded-xl border border-white/10 bg-black/30 p-4"
                >
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <div>
                      <p className="font-semibold">{service.name}</p>
                      <p className="mt-1 text-xs text-gray-400">
                        {service.category}
                      </p>
                    </div>

                    <span
                      className={`rounded-full border px-3 py-1 text-xs font-bold ${getServiceStatusClass(
                        service.status
                      )}`}
                    >
                      {service.status}
                    </span>
                  </div>

                  <p className="mt-3 text-sm text-gray-300">
                    {service.leadRouting}
                  </p>

                  <div className="mt-3 grid grid-cols-3 gap-3 text-sm">
                    <div>
                      <p className="text-gray-400">Leads</p>
                      <p className="text-xl font-bold">{service.leads}</p>
                    </div>

                    <div>
                      <p className="text-gray-400">Agents</p>
                      <p className="text-xl font-bold">
                        {service.assignedAgents.length}
                      </p>
                    </div>

                    <div>
                      <p className="text-gray-400">Active?</p>
                      <p className="text-xl font-bold">
                        {service.status === "Active" ? "Yes" : "No"}
                      </p>
                    </div>
                  </div>
                </div>
              ))}
            </div>

            <p className="mt-4 rounded-xl bg-white/10 px-4 py-3 text-sm text-gray-300">
              Active services ready for routing: {activeServices}
            </p>
          </article>
        </section>

        <section className="rounded-2xl border border-white/10 bg-white/10 shadow-sm">
          <div className="border-b border-white/10 p-5">
            <h2 className="text-xl font-bold">Lead Queue</h2>
            <p className="mt-1 text-sm text-gray-300">
              Mock operational view for incoming, assigned, and review-stage
              leads.
            </p>
          </div>

          <div className="divide-y divide-white/10">
            {adminLeads.map((lead) => (
              <article key={lead.id} className="p-5">
                <div className="flex flex-col gap-4 lg:flex-row lg:items-start lg:justify-between">
                  <div>
                    <div className="flex flex-wrap items-center gap-2">
                      <p className="font-mono text-xs text-gray-400">
                        {lead.id}
                      </p>

                      <span
                        className={`rounded-full border px-3 py-1 text-xs font-bold ${
                          statusClasses[lead.status]
                        }`}
                      >
                        {lead.status}
                      </span>

                      <span
                        className={`rounded-full border px-3 py-1 text-xs font-bold ${
                          priorityClasses[lead.priority]
                        }`}
                      >
                        {lead.priority}
                      </span>
                    </div>

                    <h3 className="mt-3 text-xl font-bold">
                      {lead.customerName}
                    </h3>

                    <p className="mt-1 text-sm text-gray-400">
                      {lead.phone} · {lead.city}
                    </p>

                    <p className="mt-3 text-sm text-gray-300">
                      Interest: {lead.interest}
                    </p>

                    <p className="mt-2 max-w-3xl text-sm leading-6 text-gray-300">
                      {lead.notes}
                    </p>
                  </div>

                  <div className="min-w-full rounded-xl bg-black/30 p-4 text-sm lg:min-w-[330px]">
                    <p className="text-gray-400">Source</p>
                    <p className="font-semibold">{lead.source}</p>

                    <p className="mt-3 text-gray-400">Assigned To</p>
                    <p className="font-semibold">{lead.assignedTo}</p>

                    <p className="mt-3 text-gray-400">Destination</p>
                    <p className="font-semibold">{lead.destination}</p>

                    <p className="mt-3 text-gray-400">Created</p>
                    <p className="font-semibold">{lead.createdAt}</p>
                  </div>
                </div>

                <div className="mt-5 grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
                  <button className="rounded-xl bg-blue-500 px-4 py-3 text-sm font-semibold text-white hover:bg-blue-600">
                    Mark Contacted
                  </button>

                  <button className="rounded-xl border border-white/20 px-4 py-3 text-sm font-semibold hover:bg-white/10">
                    Assign Agent
                  </button>

                  <button className="rounded-xl border border-white/20 px-4 py-3 text-sm font-semibold hover:bg-white/10">
                    Open WhatsApp
                  </button>

                  <button className="rounded-xl border border-white/20 px-4 py-3 text-sm font-semibold hover:bg-white/10">
                    Close Lead
                  </button>
                </div>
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

Write-Host "Lead Inbox page patched successfully."
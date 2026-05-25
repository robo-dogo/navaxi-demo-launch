$path = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app\app\admin\master-control\lead-routing\page.tsx"

$newFile = @'
import Link from "next/link";
import { businessServices, humanAgents } from "@/data/adminExpansion";
import {
  leadRoutingRules,
  leadSources,
  routingDestinations,
} from "@/data/leadRouting";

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

const priorityClasses: Record<string, string> = {
  High: "bg-red-100 text-red-700 border-red-200",
  Medium: "bg-yellow-100 text-yellow-700 border-yellow-200",
  Low: "bg-green-100 text-green-700 border-green-200",
};

const statusClasses: Record<string, string> = {
  Active: "bg-green-100 text-green-700 border-green-200",
  Planned: "bg-gray-100 text-gray-700 border-gray-200",
  Draft: "bg-yellow-100 text-yellow-700 border-yellow-200",
  Stable: "bg-green-100 text-green-700 border-green-200",
  Basic: "bg-blue-100 text-blue-700 border-blue-200",
  Growing: "bg-purple-100 text-purple-700 border-purple-200",
  Approved: "bg-green-100 text-green-700 border-green-200",
  Pending: "bg-yellow-100 text-yellow-700 border-yellow-200",
  Review: "bg-orange-100 text-orange-700 border-orange-200",
};

function getPriorityClass(priority: string) {
  return (
    priorityClasses[priority] || "bg-gray-100 text-gray-700 border-gray-200"
  );
}

function getStatusClass(status: string) {
  return statusClasses[status] || "bg-gray-100 text-gray-700 border-gray-200";
}

const activeServiceCount = typedBusinessServices.filter(
  (service) => service.status === "Active"
).length;

const approvedHumanAgentCount = typedHumanAgents.filter(
  (agent) => agent.status === "Approved"
).length;

export default function LeadRoutingPage() {
  return (
    <main className="min-h-screen bg-gray-950 px-4 py-8 text-white">
      <div className="mx-auto max-w-7xl">
        <div className="mb-6 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <p className="text-sm font-semibold text-blue-300">
              Master Control
            </p>
            <h1 className="text-3xl font-bold">Lead Routing Control</h1>
            <p className="mt-2 max-w-4xl text-sm text-gray-300">
              Central mock control room for deciding where leads should go:
              owner, admin inbox, HumanAgents, or approved service partners.
              Routing must stay permission-aware and audit-ready.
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
              href="/admin/master-control/lead-inbox"
              className="rounded-xl border border-white/20 bg-white/10 px-4 py-2 text-sm font-semibold hover:bg-white/20"
            >
              Lead Inbox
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
            <p className="text-sm text-gray-300">Routing Rules</p>
            <p className="mt-2 text-3xl font-bold">{leadRoutingRules.length}</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <p className="text-sm text-gray-300">Lead Sources</p>
            <p className="mt-2 text-3xl font-bold">{leadSources.length}</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <p className="text-sm text-gray-300">Destinations</p>
            <p className="mt-2 text-3xl font-bold">
              {routingDestinations.length}
            </p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <p className="text-sm text-gray-300">Active Services</p>
            <p className="mt-2 text-3xl font-bold">{activeServiceCount}</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <p className="text-sm text-gray-300">Approved Agents</p>
            <p className="mt-2 text-3xl font-bold">
              {approvedHumanAgentCount}
            </p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <p className="text-sm text-gray-300">Mode</p>
            <p className="mt-2 text-2xl font-bold">Mock UI</p>
          </div>
        </section>

        <section className="mb-6 rounded-2xl border border-blue-400/30 bg-blue-400/10 p-5">
          <h2 className="text-lg font-bold text-blue-200">
            Routing Safety Rule
          </h2>
          <p className="mt-2 text-sm leading-6 text-blue-100">
            New lead routes should be reviewed before connecting to real
            customers, agents, or partners. Property inquiry flow stays
            owner/admin first until backend logic, permissions, WhatsApp
            routing, and audit logging are stable.
          </p>
        </section>

        <section className="mb-6 rounded-2xl border border-white/10 bg-white/10 shadow-sm">
          <div className="border-b border-white/10 p-5">
            <h2 className="text-xl font-bold">Lead Routing Rules</h2>
            <p className="mt-1 text-sm text-gray-300">
              Business logic preview for where each type of inquiry should go.
            </p>
          </div>

          <div className="divide-y divide-white/10">
            {leadRoutingRules.map((rule) => (
              <article key={rule.id} className="p-5">
                <div className="flex flex-col gap-4 lg:flex-row lg:items-start lg:justify-between">
                  <div>
                    <div className="flex flex-wrap items-center gap-2">
                      <p className="font-mono text-xs text-gray-400">
                        {rule.id}
                      </p>

                      <span
                        className={`rounded-full border px-3 py-1 text-xs font-bold ${getPriorityClass(
                          rule.priority
                        )}`}
                      >
                        {rule.priority}
                      </span>

                      <span
                        className={`rounded-full border px-3 py-1 text-xs font-bold ${getStatusClass(
                          rule.status
                        )}`}
                      >
                        {rule.status}
                      </span>
                    </div>

                    <h3 className="mt-3 text-xl font-bold">{rule.trigger}</h3>
                    <p className="mt-2 text-sm leading-6 text-gray-300">
                      {rule.notes}
                    </p>
                  </div>

                  <div className="min-w-full rounded-xl bg-black/30 p-4 text-sm lg:min-w-[320px]">
                    <p className="text-gray-400">Source</p>
                    <p className="font-semibold">{rule.source}</p>

                    <p className="mt-3 text-gray-400">Destination</p>
                    <p className="font-semibold">{rule.destination}</p>
                  </div>
                </div>
              </article>
            ))}
          </div>
        </section>

        <section className="mb-6 grid gap-4 lg:grid-cols-2">
          <article className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <h2 className="text-xl font-bold">Lead Sources</h2>

            <div className="mt-5 space-y-3">
              {leadSources.map((source) => (
                <div
                  key={source.name}
                  className="rounded-xl border border-white/10 bg-black/30 p-4"
                >
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <p className="font-semibold">{source.name}</p>

                    <span
                      className={`rounded-full border px-3 py-1 text-xs font-bold ${getStatusClass(
                        source.status
                      )}`}
                    >
                      {source.status}
                    </span>
                  </div>

                  <div className="mt-3 grid grid-cols-2 gap-3 text-sm">
                    <div>
                      <p className="text-gray-400">Leads</p>
                      <p className="text-xl font-bold">{source.leads}</p>
                    </div>

                    <div>
                      <p className="text-gray-400">Conversion</p>
                      <p className="text-xl font-bold">{source.conversion}</p>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          </article>

          <article className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <h2 className="text-xl font-bold">Routing Destinations</h2>

            <div className="mt-5 space-y-3">
              {routingDestinations.map((destination) => (
                <div
                  key={destination.name}
                  className="rounded-xl border border-white/10 bg-black/30 p-4"
                >
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <p className="font-semibold">{destination.name}</p>

                    <span
                      className={`rounded-full border px-3 py-1 text-xs font-bold ${getStatusClass(
                        destination.status
                      )}`}
                    >
                      {destination.status}
                    </span>
                  </div>

                  <p className="mt-2 text-sm text-gray-300">
                    Type: {destination.type}
                  </p>

                  <p className="mt-1 text-sm text-gray-400">
                    Access: {destination.access}
                  </p>
                </div>
              ))}
            </div>
          </article>
        </section>

        <section className="mb-6 grid gap-4 lg:grid-cols-2">
          <article className="rounded-2xl border border-white/10 bg-white/10 p-5">
            <h2 className="text-xl font-bold">HumanAgent Routing Capacity</h2>
            <p className="mt-2 text-sm text-gray-300">
              Agents should receive only assigned, permission-safe leads.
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
                      className={`rounded-full border px-3 py-1 text-xs font-bold ${getStatusClass(
                        agent.status
                      )}`}
                    >
                      {agent.status}
                    </span>
                  </div>

                  <div className="mt-3 grid grid-cols-2 gap-3 text-sm">
                    <div>
                      <p className="text-gray-400">Leads</p>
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
            <h2 className="text-xl font-bold">Service Lead Routing</h2>
            <p className="mt-2 text-sm text-gray-300">
              Services should route leads to owner, approved partners, or
              assigned HumanAgents.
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
                      className={`rounded-full border px-3 py-1 text-xs font-bold ${getStatusClass(
                        service.status
                      )}`}
                    >
                      {service.status}
                    </span>
                  </div>

                  <p className="mt-3 text-sm text-gray-300">
                    {service.leadRouting}
                  </p>

                  <div className="mt-3 grid grid-cols-2 gap-3 text-sm">
                    <div>
                      <p className="text-gray-400">Leads</p>
                      <p className="text-xl font-bold">{service.leads}</p>
                    </div>

                    <div>
                      <p className="text-gray-400">Assigned Agents</p>
                      <p className="text-xl font-bold">
                        {service.assignedAgents.length}
                      </p>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          </article>
        </section>

        <section className="rounded-2xl border border-white/10 bg-white/10 p-5">
          <h2 className="text-xl font-bold">Future Actions</h2>

          <div className="mt-5 grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            <button className="rounded-xl bg-blue-500 px-4 py-3 text-sm font-semibold text-white hover:bg-blue-600">
              Save Routing Draft
            </button>

            <button className="rounded-xl border border-white/20 px-4 py-3 text-sm font-semibold hover:bg-white/10">
              Test Route
            </button>

            <button className="rounded-xl border border-white/20 px-4 py-3 text-sm font-semibold hover:bg-white/10">
              Connect WhatsApp
            </button>

            <button className="rounded-xl border border-white/20 px-4 py-3 text-sm font-semibold hover:bg-white/10">
              Assign Agent Queue
            </button>
          </div>
        </section>
      </div>
    </main>
  );
}
'@

Set-Content -Path $path -Value $newFile -Encoding UTF8

Write-Host "Lead Routing page patched successfully."
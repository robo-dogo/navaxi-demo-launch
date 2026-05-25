$ErrorActionPreference = "Stop"

$root = Get-Location

$pageDir = Join-Path $root "app\demo-readiness"
$pageFile = Join-Path $pageDir "page.tsx"

New-Item -ItemType Directory -Force -Path $pageDir | Out-Null

@'
"use client";

import { useEffect, useState } from "react";
import DemoWorkspaceNav from "@/components/DemoWorkspaceNav";
import { fetchCentralDemoListings, type CentralDemoListing } from "@/lib/demoCentralStore";
import { fetchCentralDemoLeads, type CentralDemoLead } from "@/lib/demoLeadStore";

type CheckItem = {
  title: string;
  status: "ready" | "test" | "later";
  note: string;
};

const workflowChecks: CheckItem[] = [
  {
    title: "Create listing",
    status: "ready",
    note: "/demo-listing creates a listing and saves to central storage.",
  },
  {
    title: "Shared listing visibility",
    status: "ready",
    note: "/demo-vault, /demo-admin, and /shellpage show central shared listings after refresh.",
  },
  {
    title: "Admin data tools",
    status: "ready",
    note: "/demo-admin-data-tools exports/imports listings and manages leads.",
  },
  {
    title: "Fullscreen workspace",
    status: "ready",
    note: "/demo-fullscreen gives a presentation-style chatbot/workspace view.",
  },
  {
    title: "Multi-device test",
    status: "test",
    note: "Test on laptop + phone + one other device before demo deployment.",
  },
  {
    title: "Production authentication",
    status: "later",
    note: "Demo is still open-access. Real login/role security comes later.",
  },
];

const demoLinks = [
  { href: "/demo-fullscreen", label: "Fullscreen Workspace", helper: "Presentation mode" },
  { href: "/shellpage", label: "Shellpage", helper: "Main chatbot/workspace" },
  { href: "/demo-listing", label: "Create Listing", helper: "Property intake flow" },
  { href: "/demo-vault", label: "Demo Vault", helper: "Shared listing vault" },
  { href: "/demo-admin", label: "Demo Admin", helper: "Business owner control deck" },
  { href: "/demo-admin-data-tools", label: "Data Tools", helper: "Export/import listings + leads" },
  { href: "/demo-accounts", label: "Accounts", helper: "Workspace/account journey" },
];

function badgeClass(status: CheckItem["status"]) {
  if (status === "ready") {
    return "bg-emerald-300 text-slate-950";
  }

  if (status === "test") {
    return "bg-amber-300 text-slate-950";
  }

  return "bg-white/10 text-white";
}

export default function DemoReadinessPage() {
  const [listings, setListings] = useState<CentralDemoListing[]>([]);
  const [leads, setLeads] = useState<CentralDemoLead[]>([]);
  const [status, setStatus] = useState("Readiness page loaded.");

  async function loadCentralCounts() {
    try {
      setStatus("Checking central storage...");

      const [listingRows, leadRows] = await Promise.all([
        fetchCentralDemoListings(),
        fetchCentralDemoLeads(),
      ]);

      setListings(listingRows);
      setLeads(leadRows);
      setStatus(`Central storage connected. ${listingRows.length} listings and ${leadRows.length} leads loaded.`);
    } catch (error) {
      setStatus(error instanceof Error ? error.message : "Could not check central storage.");
    }
  }

  useEffect(() => {
    loadCentralCounts();
  }, []);

  return (
    <main className="min-h-screen bg-slate-950 px-4 py-6 text-white">
      <DemoWorkspaceNav />

      <section className="mx-auto max-w-7xl space-y-6">
        <div className="rounded-3xl border border-emerald-400/20 bg-slate-900 p-5 shadow-2xl">
          <p className="text-xs font-black uppercase tracking-[0.3em] text-emerald-300">
            Navaxi AI Demo
          </p>

          <h1 className="mt-2 text-3xl font-black tracking-tight md:text-5xl">
            Demo Readiness Dashboard
          </h1>

          <p className="mt-3 max-w-4xl text-sm font-semibold leading-6 text-slate-300">
            Use this page before deployment or team testing. It confirms the demo workspace links,
            central data status, and the workflow that must work before we show the demo.
          </p>

          <div className="mt-5 flex flex-wrap gap-2">
            <button
              type="button"
              onClick={loadCentralCounts}
              className="rounded-full bg-emerald-300 px-4 py-2 text-xs font-black text-slate-950"
            >
              Recheck Central Storage
            </button>

            <a
              href="/demo-fullscreen"
              className="rounded-full bg-white px-4 py-2 text-xs font-black text-slate-950"
            >
              Open Fullscreen
            </a>

            <a
              href="/demo-admin"
              className="rounded-full bg-white/10 px-4 py-2 text-xs font-black text-white ring-1 ring-white/15"
            >
              Open Admin
            </a>
          </div>

          <p className="mt-4 rounded-2xl bg-white/8 px-4 py-3 text-sm font-semibold text-white/75 ring-1 ring-white/10">
            {status}
          </p>
        </div>

        <section className="grid gap-4 md:grid-cols-4">
          <div className="rounded-2xl border border-white/10 bg-white/5 p-4">
            <p className="text-xs font-bold text-slate-400">Central listings</p>
            <p className="mt-1 text-3xl font-black">{listings.length}</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/5 p-4">
            <p className="text-xs font-bold text-slate-400">Central leads</p>
            <p className="mt-1 text-3xl font-black">{leads.length}</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/5 p-4">
            <p className="text-xs font-bold text-slate-400">Primary storage</p>
            <p className="mt-1 text-2xl font-black">Supabase</p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/5 p-4">
            <p className="text-xs font-bold text-slate-400">Fallback</p>
            <p className="mt-1 text-2xl font-black">localStorage</p>
          </div>
        </section>

        <section className="grid gap-6 lg:grid-cols-[0.9fr_1.1fr]">
          <div className="rounded-3xl border border-white/10 bg-slate-900 p-5">
            <h2 className="text-2xl font-black">Workspace links</h2>

            <div className="mt-4 grid gap-3 sm:grid-cols-2">
              {demoLinks.map((link) => (
                <a
                  key={link.href}
                  href={link.href}
                  className="rounded-2xl border border-white/10 bg-slate-950/70 p-4 transition hover:bg-white/10"
                >
                  <p className="text-sm font-black text-emerald-200">{link.label}</p>
                  <p className="mt-1 text-xs font-semibold text-slate-400">{link.href}</p>
                  <p className="mt-2 text-sm font-semibold text-slate-300">{link.helper}</p>
                </a>
              ))}
            </div>
          </div>

          <div className="rounded-3xl border border-white/10 bg-slate-900 p-5">
            <h2 className="text-2xl font-black">Pre-flight checklist</h2>

            <div className="mt-4 grid gap-3">
              {workflowChecks.map((item) => (
                <article
                  key={item.title}
                  className="rounded-2xl border border-white/10 bg-slate-950/70 p-4"
                >
                  <div className="flex flex-wrap items-start justify-between gap-3">
                    <h3 className="font-black text-white">{item.title}</h3>
                    <span className={`rounded-full px-3 py-1 text-[10px] font-black uppercase tracking-[0.14em] ${badgeClass(item.status)}`}>
                      {item.status}
                    </span>
                  </div>

                  <p className="mt-2 text-sm font-semibold leading-6 text-slate-400">
                    {item.note}
                  </p>
                </article>
              ))}
            </div>
          </div>
        </section>

        <section className="rounded-3xl border border-amber-300/20 bg-amber-300/10 p-5">
          <h2 className="text-2xl font-black text-amber-100">Demo deployment rule</h2>

          <p className="mt-3 max-w-4xl text-sm font-semibold leading-6 text-amber-50/80">
            Before showing this to the team, test one listing from a second device. If the second
            device can create a listing and your laptop can see it in Demo Admin, Demo Vault, and
            Shellpage after refresh, the shared demo workspace is operational.
          </p>
        </section>
      </section>
    </main>
  );
}
'@ | Set-Content -Path $pageFile -Encoding UTF8

Write-Host "Created app\demo-readiness\page.tsx"
Write-Host "Open: http://localhost:3000/demo-readiness"
"use client";

import { useState, Suspense } from "react";
import Link from "next/link";
import { useSearchParams, useRouter } from "next/navigation";

const projectTypes = [
  { id: "new_home", title: "New Home", icon: "🏠" },
  { id: "renovation", title: "Renovation", icon: "🛠️" },
  { id: "interiors", title: "Interiors", icon: "🛋️" },
  { id: "cost_estimate", title: "Cost Estimate", icon: "📊" },
  { id: "contractor_help", title: "Contractor Help", icon: "👷" },
  { id: "project_guidance", title: "Project Guidance", icon: "🧭" },
];

const projectStages = [
  { id: "exploring", title: "Just exploring", icon: "🔍" },
  { id: "land_ready", title: "Land / site ready", icon: "🏗️" },
  { id: "plan_ready", title: "Plan ready", icon: "📋" },
  { id: "started", title: "Construction started", icon: "🧱" },
  { id: "stuck", title: "Stuck / need help", icon: "🆘" },
];

function BuildProjectContent() {
  const searchParams = useSearchParams();
  const router = useRouter();
  const fromListProperty = searchParams.get("from") === "list-property";

  const [selectedType, setSelectedType] = useState<string | null>(null);
  const [selectedStage, setSelectedStage] = useState<string | null>(null);
  const [description, setDescription] = useState("");
  const [message, setMessage] = useState<string | null>(null);

  function handleSubmit() {
    setMessage("Project request noted. Navaxi will guide the next step.");
    // No backend logic for demo
  }

  function handleReturn() {
    router.push("/list-property?restore=1");
  }

  return (
    <main className="min-h-screen bg-slate-50 px-4 py-6 text-slate-950">
      <section className="mx-auto max-w-2xl">
        <nav className="mb-8 flex items-center justify-between">
          <div className="flex items-center gap-5">
            {fromListProperty && (
              <button
                onClick={handleReturn}
                className="group flex items-center text-[11px] font-black uppercase tracking-wider text-emerald-600 transition"
              >
                <span className="mr-1.5 transition-transform group-hover:-translate-x-0.5">←</span>
                Return to listing
              </button>
            )}
            <Link
              href="/demo-accounts"
              className={`text-[11px] font-black uppercase tracking-wider transition hover:text-emerald-600 ${
                fromListProperty ? "text-slate-300" : "text-slate-400"
              }`}
            >
              {fromListProperty ? "Account" : "← Back to Account"}
            </Link>
          </div>
          <Link
            href="/"
            className="text-[11px] font-black uppercase tracking-wider text-slate-400 transition hover:text-slate-600"
          >
            Back to Browse
          </Link>
        </nav>

        <div className="space-y-10">
          {/* Section 1: What do you want to build? */}
          <section>
            <h2 className="text-[10px] font-black uppercase tracking-[0.15em] text-emerald-600">
              What do you want to build?
            </h2>
            <div className="mt-4 grid grid-cols-2 gap-2 sm:grid-cols-3">
              {projectTypes.map((type) => (
                <button
                  key={type.id}
                  onClick={() => setSelectedType(type.id)}
                  className={`flex flex-col items-center justify-center rounded-2xl p-4 transition-all ${
                    selectedType === type.id
                      ? "bg-emerald-500/10 shadow-sm ring-1 ring-emerald-500/30"
                      : "bg-transparent ring-1 ring-slate-200/50 hover:bg-white/50 hover:ring-slate-300"
                  }`}
                >
                  <span className="text-2xl">{type.icon}</span>
                  <span className="mt-2 text-[13px] font-bold leading-tight">{type.title}</span>
                </button>
              ))}
            </div>
          </section>

          {/* Section 2: What stage are you in? */}
          <section>
            <h2 className="text-[10px] font-black uppercase tracking-[0.15em] text-emerald-600">
              What stage are you in?
            </h2>
            <div className="mt-4 grid grid-cols-2 gap-2 sm:grid-cols-3">
              {projectStages.map((stage) => (
                <button
                  key={stage.id}
                  onClick={() => setSelectedStage(stage.id)}
                  className={`flex flex-col items-center justify-center rounded-2xl p-4 text-center transition-all ${
                    selectedStage === stage.id
                      ? "bg-emerald-500/10 shadow-sm ring-1 ring-emerald-500/30"
                      : "bg-transparent ring-1 ring-slate-200/50 hover:bg-white/50 hover:ring-slate-300"
                  }`}
                >
                  <span className="text-xl">{stage.icon}</span>
                  <span className="mt-2 text-[12px] font-bold leading-tight">{stage.title}</span>
                </button>
              ))}
            </div>
          </section>

          {/* Section 3: Describe your project */}
          <section>
            <h2 className="text-[10px] font-black uppercase tracking-[0.15em] text-emerald-600">
              Describe your project
            </h2>
            <textarea
              value={description}
              onChange={(e) => setDescription(e.target.value)}
              placeholder="Tell us about the location, budget range, or any special requirements."
              className="mt-3 h-28 w-full rounded-2xl border border-slate-200/60 bg-white/50 p-4 text-[13px] font-semibold outline-none transition focus:border-emerald-400 focus:bg-white focus:ring-4 focus:ring-emerald-400/5"
            />
          </section>

          {/* Action Area */}
          <section className="pt-2">
            {message ? (
              <div className="rounded-3xl bg-emerald-50 p-6 text-center ring-1 ring-emerald-200">
                <p className="text-sm font-bold text-emerald-800">{message}</p>
                <Link
                  href="/demo-accounts"
                  className="mt-4 inline-block text-[11px] font-black uppercase tracking-widest text-emerald-600 hover:text-emerald-700"
                >
                  Go to Workspace
                </Link>
              </div>
            ) : (
              <button
                onClick={handleSubmit}
                disabled={!selectedType || !selectedStage}
                className="w-full rounded-full bg-slate-950 py-4 text-sm font-black text-white shadow-lg shadow-slate-950/10 transition-all hover:bg-slate-900 disabled:cursor-not-allowed disabled:opacity-40"
              >
                Start project request
              </button>
            )}
          </section>
        </div>

        <footer className="mt-16 text-center">
          <p className="text-[10px] font-bold text-slate-300">
            Navaxi Project Intake • Build Expansion Demo
          </p>
        </footer>
      </section>
    </main>
  );
}

export default function BuildProjectPage() {
  return (
    <Suspense fallback={<div className="min-h-screen bg-slate-50" />}>
      <BuildProjectContent />
    </Suspense>
  );
}




$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$dir = "$project\app\contact"
$file = "$dir\page.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
New-Item -ItemType Directory -Path $dir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (Test-Path $file) {
  Copy-Item $file "$backupDir\contact-page.before-consultation-$timestamp.tsx" -Force
}

$content = @'
"use client";

import { FormEvent, useState } from "react";
import Link from "next/link";
import PublicAIShell from "@/components/PublicAIShell";

type ContactPurpose =
  | "Listing Consultation"
  | "HumanAgent Help"
  | "Support Ticket"
  | "Service / Category Request"
  | "General Contact";

type ContactRequest = {
  id: string;
  createdAt: string;
  purpose: ContactPurpose;
  name: string;
  phone: string;
  city: string;
  message: string;
  status: "Open";
};

const CONTACT_REQUESTS_KEY = "stayfinder_contact_requests";
const SUPPORT_TICKETS_KEY = "stayfinder_support_tickets";

const purposeCards: {
  title: ContactPurpose;
  description: string;
  code: string;
}[] = [
  {
    title: "Listing Consultation",
    description:
      "For owners, managers, or agents who need help creating a verified listing.",
    code: "LC",
  },
  {
    title: "HumanAgent Help",
    description:
      "Request field support for photos, location, owner meeting, or verification help.",
    code: "HA",
  },
  {
    title: "Support Ticket",
    description:
      "For listings that are stuck, not approved, missing details, or need admin review.",
    code: "ST",
  },
  {
    title: "Service / Category Request",
    description:
      "Tell us if your property, stay, service, or business category is not on the list.",
    code: "SC",
  },
  {
    title: "General Contact",
    description:
      "For platform questions, business inquiries, or collaboration requests.",
    code: "GC",
  },
];

function makeId(prefix: string) {
  return `${prefix}-${Date.now()}-${Math.random().toString(16).slice(2)}`;
}

function readArray<T>(key: string): T[] {
  try {
    const raw = window.localStorage.getItem(key);
    const parsed = raw ? JSON.parse(raw) : [];
    return Array.isArray(parsed) ? parsed : [];
  } catch {
    return [];
  }
}

function writeArray<T>(key: string, value: T[]) {
  window.localStorage.setItem(key, JSON.stringify(value));
}

function glassCardClass(extra = "") {
  return `rounded-[2rem] border border-white/60 bg-white/72 p-5 shadow-xl ring-1 ring-slate-200/70 backdrop-blur-xl dark:border-white/10 dark:bg-white/5 dark:ring-white/10 md:p-6 ${extra}`;
}

function inputClass(extra = "") {
  return `w-full rounded-2xl border border-slate-200 bg-white/85 px-4 py-3 text-sm font-semibold text-slate-950 outline-none transition placeholder:text-slate-400 focus:border-emerald-400 dark:border-white/10 dark:bg-slate-950/70 dark:text-white ${extra}`;
}

function labelClass() {
  return "mb-1.5 block text-xs font-black uppercase tracking-[0.14em] text-slate-500 dark:text-slate-400";
}

export default function ContactPage() {
  const [purpose, setPurpose] = useState<ContactPurpose>("Listing Consultation");
  const [name, setName] = useState("");
  const [phone, setPhone] = useState("");
  const [city, setCity] = useState("");
  const [message, setMessage] = useState("");
  const [confirmation, setConfirmation] = useState("");

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    const request: ContactRequest = {
      id: makeId("contact"),
      createdAt: new Date().toISOString(),
      purpose,
      name,
      phone,
      city,
      message,
      status: "Open",
    };

    const previousRequests = readArray<ContactRequest>(CONTACT_REQUESTS_KEY);
    writeArray(CONTACT_REQUESTS_KEY, [request, ...previousRequests]);

    if (purpose === "Support Ticket") {
      const previousTickets = readArray<ContactRequest>(SUPPORT_TICKETS_KEY);
      writeArray(SUPPORT_TICKETS_KEY, [request, ...previousTickets]);
    }

    setConfirmation(
      purpose === "Support Ticket"
        ? "Support ticket created. Admin/HumanAgent follow-up can be connected later."
        : "Request saved. Consultation/HumanAgent routing can be connected later."
    );

    setName("");
    setPhone("");
    setCity("");
    setMessage("");
  }

  return (
    <>
      <PublicAIShell
        placeholder="Ask for listing help, support, consultation, or HumanAgent assistance..."
        compactLabel="SF"
      />

      <main className="min-h-screen bg-[#f8fafc] px-4 pb-44 pt-44 text-slate-950 dark:bg-slate-950 dark:text-white md:px-6 md:pt-48 lg:pb-44 lg:pt-28">
        <section className="mx-auto max-w-7xl space-y-6">
          <section className={glassCardClass("overflow-hidden")}>
            <div className="grid gap-6 lg:grid-cols-[1.1fr_0.9fr] lg:items-end">
              <div>
                <p className="text-xs font-black uppercase tracking-[0.22em] text-emerald-700 dark:text-emerald-300">
                  StayFinder Support
                </p>

                <h1 className="mt-2 text-3xl font-black tracking-tight md:text-5xl">
                  Contact, consultation, and listing help
                </h1>

                <p className="mt-3 max-w-3xl text-sm font-semibold leading-6 text-slate-600 dark:text-slate-300">
                  Use this page when your listing type is not on the list, you
                  need HumanAgent support, or a listing needs admin/support
                  review.
                </p>
              </div>

              <div className="rounded-3xl bg-slate-950 p-5 text-white dark:bg-white dark:text-slate-950">
                <p className="text-xs font-black uppercase tracking-[0.18em] opacity-70">
                  Intake support rule
                </p>

                <p className="mt-3 text-sm font-semibold leading-6 opacity-80">
                  Listings can be started with minimum details. AI and
                  HumanAgents can help complete missing information during
                  verification.
                </p>
              </div>
            </div>
          </section>

          <section id="consultation" className={glassCardClass()}>
            <div className="mb-5">
              <p className="text-xs font-black uppercase tracking-[0.2em] text-blue-700 dark:text-blue-300">
                Consultation Desk
              </p>

              <h2 className="mt-2 text-2xl font-black">
                What do you need help with?
              </h2>
            </div>

            <div className="grid gap-3 md:grid-cols-2 xl:grid-cols-5">
              {purposeCards.map((card) => (
                <button
                  key={card.title}
                  type="button"
                  onClick={() => setPurpose(card.title)}
                  className={`rounded-3xl border p-4 text-left transition ${
                    purpose === card.title
                      ? "border-slate-950 bg-slate-950 text-white shadow-xl dark:border-white dark:bg-white dark:text-slate-950"
                      : "border-slate-200 bg-white/80 text-slate-950 hover:-translate-y-0.5 hover:bg-white hover:shadow-lg dark:border-white/10 dark:bg-white/5 dark:text-white dark:hover:bg-white/10"
                  }`}
                >
                  <span
                    className={`grid h-11 w-11 place-items-center rounded-2xl text-xs font-black ${
                      purpose === card.title
                        ? "bg-white/15 dark:bg-slate-950/10"
                        : "bg-slate-950 text-white dark:bg-white dark:text-slate-950"
                    }`}
                  >
                    {card.code}
                  </span>

                  <span className="mt-3 block text-sm font-black">
                    {card.title}
                  </span>

                  <span
                    className={`mt-2 block text-xs font-semibold leading-5 ${
                      purpose === card.title
                        ? "text-white/75 dark:text-slate-700"
                        : "text-slate-500 dark:text-slate-400"
                    }`}
                  >
                    {card.description}
                  </span>
                </button>
              ))}
            </div>
          </section>

          <section className={glassCardClass()}>
            <div className="grid gap-6 lg:grid-cols-[0.85fr_1.15fr]">
              <div>
                <p className="text-xs font-black uppercase tracking-[0.2em] text-emerald-700 dark:text-emerald-300">
                  Request Form
                </p>

                <h2 className="mt-2 text-2xl font-black">{purpose}</h2>

                <p className="mt-3 text-sm font-semibold leading-6 text-slate-600 dark:text-slate-300">
                  This creates a local mock request for now. Later it can route
                  to admin inbox, HumanAgents, WhatsApp, email, or support
                  tickets.
                </p>

                <div className="mt-5 rounded-3xl border border-amber-200 bg-amber-50 p-4 dark:border-amber-400/20 dark:bg-amber-400/10">
                  <p className="text-sm font-black text-amber-900 dark:text-amber-100">
                    Human Verification Reminder
                  </p>

                  <p className="mt-1 text-xs font-semibold leading-5 text-amber-800 dark:text-amber-200">
                    All listings will be approved only after Human Verification.
                    This page can help users request support before or after
                    submitting a listing.
                  </p>
                </div>
              </div>

              <form onSubmit={handleSubmit} className="space-y-4">
                <div className="grid gap-4 md:grid-cols-2">
                  <div>
                    <label className={labelClass()}>Name</label>
                    <input
                      required
                      value={name}
                      onChange={(event) => setName(event.target.value)}
                      placeholder="Your name"
                      className={inputClass()}
                    />
                  </div>

                  <div>
                    <label className={labelClass()}>Phone / WhatsApp</label>
                    <input
                      required
                      value={phone}
                      onChange={(event) => setPhone(event.target.value)}
                      placeholder="Phone or WhatsApp"
                      className={inputClass()}
                    />
                  </div>
                </div>

                <div>
                  <label className={labelClass()}>City / area</label>
                  <input
                    value={city}
                    onChange={(event) => setCity(event.target.value)}
                    placeholder="Example: Panaji, Mapusa, North Goa"
                    className={inputClass()}
                  />
                </div>

                <div>
                  <label className={labelClass()}>Message</label>
                  <textarea
                    required
                    value={message}
                    onChange={(event) => setMessage(event.target.value)}
                    rows={5}
                    placeholder="Tell us what you need help with."
                    className={inputClass()}
                  />
                </div>

                <button
                  type="submit"
                  className="w-full rounded-2xl bg-emerald-600 px-5 py-3 text-sm font-black text-white transition hover:bg-emerald-700"
                >
                  Submit request
                </button>

                {confirmation && (
                  <p className="rounded-2xl bg-emerald-50 px-4 py-3 text-sm font-black text-emerald-800 ring-1 ring-emerald-200 dark:bg-emerald-400/10 dark:text-emerald-100 dark:ring-emerald-400/20">
                    {confirmation}
                  </p>
                )}
              </form>
            </div>
          </section>

          <section className={glassCardClass()}>
            <div className="flex flex-col gap-3 md:flex-row md:items-center md:justify-between">
              <div>
                <p className="text-xs font-black uppercase tracking-[0.2em] text-slate-500">
                  Continue
                </p>

                <h2 className="mt-2 text-2xl font-black">
                  Ready to create the listing?
                </h2>

                <p className="mt-2 text-sm font-semibold text-slate-600 dark:text-slate-300">
                  Return to the intake journey when you are ready.
                </p>
              </div>

              <Link
                href="/list-property"
                className="inline-flex rounded-full bg-slate-950 px-5 py-3 text-sm font-black text-white transition hover:bg-slate-800 dark:bg-white dark:text-slate-950"
              >
                Back to listing intake
              </Link>
            </div>
          </section>
        </section>
      </main>
    </>
  );
}
'@

Set-Content -Path $file -Value $content -Encoding UTF8

Write-Host ""
Write-Host "Contact consultation page patch complete."
Write-Host "Updated:"
Write-Host $file
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir
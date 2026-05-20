"use client";

import Link from "next/link";

type ServiceCard = {
  label: string;
  href: string;
  shortLabel: string;
};

const serviceCards: ServiceCard[] = [
  { label: "Properties", href: "/demo-view", shortLabel: "P" },
  { label: "Hotels", href: "/demo-view", shortLabel: "Ho" },
  { label: "BNB", href: "/demo-view", shortLabel: "B" },
  { label: "PG", href: "/demo-view", shortLabel: "PG" },
  { label: "Services", href: "/contact#consultation", shortLabel: "S" },
  { label: "Contact Us", href: "/contact", shortLabel: "C" },
];

function cardGradient(label: string) {
  switch (label) {
    case "Properties":
      return "from-emerald-400 via-teal-500 to-cyan-500";
    case "Hotels":
      return "from-sky-400 via-blue-500 to-indigo-600";
    case "BNB":
      return "from-rose-400 via-orange-400 to-amber-400";
    case "PG":
      return "from-violet-400 via-purple-500 to-fuchsia-500";
    case "Services":
      return "from-amber-300 via-orange-500 to-red-500";
    default:
      return "from-slate-400 via-slate-500 to-slate-700";
  }
}

function ServiceIcon({ label }: { label: string }) {
  const iconClass = "h-7 w-7";

  if (label === "Properties") {
    return (
      <svg className={iconClass} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.15" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
        <path d="M5 21V7a2 2 0 0 1 2-2h7a2 2 0 0 1 2 2v14" />
        <path d="M16 10h3a1 1 0 0 1 1 1v10" />
        <path d="M8 9h.01" />
        <path d="M11 9h.01" />
        <path d="M8 12h.01" />
        <path d="M11 12h.01" />
        <path d="M10 21v-4h2v4" />
      </svg>
    );
  }

  if (label === "Hotels") {
    return (
      <svg className={iconClass} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.1" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
        <path d="M4 21V6a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2v15" />
        <path d="M16 10h3a1 1 0 0 1 1 1v10" />
        <path d="M8 8h.01" />
        <path d="M11 8h.01" />
        <path d="M8 11h.01" />
        <path d="M11 11h.01" />
        <path d="m18.5 4 .55 1.15L20.2 5.4l-.82.83.18 1.17-1.06-.58-1.06.58.18-1.17-.82-.83 1.15-.25Z" />
      </svg>
    );
  }

  if (label === "BNB") {
    return (
      <svg className={iconClass} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.05" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
        <path d="M4.5 11.5 12 5.5l7.5 6" />
        <path d="M6.5 10.5V19h11V10.5" />
        <path d="M8.5 14h3.6v1.8a2.2 2.2 0 0 1-2.2 2.2H8.5Z" />
        <path d="M12.1 14h1a1.1 1.1 0 0 1 0 2.2h-1" />
        <path d="M9.3 12.2c0-.7.6-1 .6-1.6" />
        <path d="M11 12.2c0-.7.6-1 .6-1.6" />
      </svg>
    );
  }

  if (label === "PG") {
    return (
      <svg className={iconClass} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.1" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
        <path d="M5 10V7a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2v3" />
        <path d="M5 21v-8h14v8" />
        <path d="M5 17h14" />
        <path d="M8 13V9h8v4" />
        <path d="M7.5 7h.01" />
        <path d="M16.5 7h.01" />
      </svg>
    );
  }

  if (label === "Services") {
    return (
      <svg className={iconClass} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.05" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
        <path d="M4 10.5h16v8a1.5 1.5 0 0 1-1.5 1.5h-13A1.5 1.5 0 0 1 4 18.5Z" />
        <path d="M9 10.5V8.8A1.8 1.8 0 0 1 10.8 7h2.4A1.8 1.8 0 0 1 15 8.8v1.7" />
        <path d="M9.3 14.2 11 15.9l3.7-3.7" />
      </svg>
    );
  }

  return <span className="text-base font-black">{label.slice(0, 2)}</span>;
}

export default function PlatformPage() {
  return (
    <main className="min-h-screen px-4 pb-20 pt-6 sm:px-6">
      <section className="mx-auto max-w-5xl rounded-[2rem] bg-white/70 p-5 shadow-sm ring-1 ring-slate-200/70 backdrop-blur md:p-8">
        <p className="text-xs font-black uppercase tracking-[0.22em] text-emerald-700">Navaxi Platform</p>
        <h1 className="mt-2 text-3xl font-black tracking-tight text-slate-950 md:text-5xl">Choose your service</h1>
        <p className="mt-3 text-sm font-semibold text-slate-600">Tap one option to continue.</p>

        <div className="mt-6 grid grid-cols-2 gap-3 sm:gap-4 md:grid-cols-3">
          {serviceCards.map((card) => (
            <Link
              key={card.label}
              href={card.href}
              className="group rounded-[1.6rem] bg-white p-4 shadow-sm ring-1 ring-slate-200/70 transition hover:-translate-y-0.5 hover:shadow-md"
            >
              <div className={`grid h-14 w-14 place-items-center rounded-[1.15rem] bg-gradient-to-br ${cardGradient(card.label)} text-white shadow-[0_10px_18px_rgba(15,23,42,0.18)] ring-1 ring-white/40`}>
                <ServiceIcon label={card.label} />
              </div>
              <p className="mt-3 text-base font-black text-slate-950">{card.label}</p>
              <p className="text-xs font-bold uppercase tracking-[0.14em] text-slate-500">{card.shortLabel}</p>
            </Link>
          ))}
        </div>
      </section>
    </main>
  );
}

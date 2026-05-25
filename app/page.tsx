"use client";

import Link from "next/link";

type ServiceCard = {
  label: string;
  href: string;
};

const serviceCards: ServiceCard[] = [
  { label: "Properties", href: "/demo-view" },
  { label: "Hotels", href: "/demo-view" },
  { label: "BNB", href: "/demo-view" },
  { label: "PG / Hostel / Co-living", href: "/demo-view" },
  { label: "Services", href: "/contact#consultation" },
  { label: "Contact Us", href: "/contact" },
];

function cardGradient(label: string) {
  switch (label) {
    case "Properties":
      return "from-emerald-400 via-teal-500 to-cyan-500";
    case "Hotels":
      return "from-sky-400 via-blue-500 to-indigo-600";
    case "BNB":
      return "from-rose-400 via-orange-400 to-amber-400";
    case "PG / Hostel / Co-living":
      return "from-violet-400 via-purple-500 to-fuchsia-500";
    case "Services":
      return "from-amber-300 via-orange-500 to-red-500";
    default:
      return "from-slate-400 via-slate-500 to-slate-700";
  }
}

function ServiceIcon({ label }: { label: string }) {
  const iconClass = "h-8 w-8";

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

  if (label === "PG / Hostel / Co-living") {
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
    <main className="min-h-screen px-4 pb-20 pt-12 sm:px-6 md:pt-24">
      <section className="mx-auto max-w-5xl">
        <div className="grid grid-cols-2 gap-3 sm:gap-4 md:grid-cols-3">
          {serviceCards.map((card) => (
            <Link
              key={card.label}
              href={card.href}
              className="group flex flex-col items-center justify-center rounded-[1.6rem] bg-transparent p-5 text-center transition hover:-translate-y-0.5 hover:bg-white/50 hover:shadow-sm hover:ring-1 hover:ring-slate-200/40"
            >
              <div className={`grid h-16 w-16 place-items-center rounded-[1.25rem] bg-gradient-to-br ${cardGradient(card.label)} text-white shadow-md ring-1 ring-white/40 transition group-hover:scale-105 group-hover:shadow-lg`}>
                <ServiceIcon label={card.label} />
              </div>
              <p className="mt-4 text-lg font-black text-slate-950">{card.label}</p>
            </Link>
          ))}
        </div>
      </section>
    </main>
  );
}

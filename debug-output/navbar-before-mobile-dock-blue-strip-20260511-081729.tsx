"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useMemo, useState } from "react";

type NavLink = {
  label: string;
  shortLabel: string;
  href: string;
};

const portalLinks: NavLink[] = [
  {
    label: "Properties",
    shortLabel: "P",
    href: "/#properties",
  },
  {
    label: "Hotels",
    shortLabel: "Ho",
    href: "/#hotels",
  },
  {
    label: "B&B",
    shortLabel: "B",
    href: "/#bnb",
  },
  {
    label: "PG",
    shortLabel: "PG",
    href: "/#pg",
  },
  {
    label: "Services",
    shortLabel: "S",
    href: "/#services",
  },
];

function portalIconGradient(label: string) {
  switch (label) {
    case "Properties":
      return "from-emerald-400 via-teal-500 to-cyan-500";
    case "Hotels":
      return "from-sky-400 via-blue-500 to-indigo-600";
    case "B&B":
      return "from-rose-400 via-orange-400 to-amber-400";
    case "PG":
      return "from-violet-400 via-purple-500 to-fuchsia-500";
    case "Services":
      return "from-amber-300 via-orange-500 to-red-500";
    default:
      return "from-slate-400 via-slate-500 to-slate-700";
  }
}

function PortalIcon({ label }: { label: string }) {
  const iconClass = "h-4.5 w-4.5";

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

  if (label === "B&B") {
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

  return <span className="text-[10px] font-black">{label.slice(0, 2)}</span>;
}

const menuLinks = [
  {
    label: "Saved",
    href: "/saved",
  },
  {
    label: "Admin",
    href: "/admin",
  },
  {
    label: "Contact",
    href: "/contact#consultation",
  },
];

export default function Navbar() {
  const pathname = usePathname();
  const [isScrolled, setIsScrolled] = useState(false);
  const [menuOpen, setMenuOpen] = useState(false);
  const [themeLabel, setThemeLabel] = useState("Dark");

  useEffect(() => {
    function handleScroll() {
      setIsScrolled(window.scrollY > 28);
    }

    handleScroll();

    window.addEventListener("scroll", handleScroll, { passive: true });

    return () => window.removeEventListener("scroll", handleScroll);
  }, []);

  useEffect(() => {
    const savedTheme = window.localStorage.getItem("theme");

    if (savedTheme === "dark") {
      document.documentElement.classList.add("dark");
      setThemeLabel("Light");
    } else {
      document.documentElement.classList.remove("dark");
      setThemeLabel("Dark");
    }
  }, []);

  const activePath = useMemo(() => pathname || "/", [pathname]);

  function isActive(href: string) {
    if (href === "/") {
      return activePath === "/";
    }

    if (href.startsWith("/#")) {
      return activePath === "/";
    }

    return activePath.startsWith(href);
  }

  function toggleTheme() {
    const isDark = document.documentElement.classList.toggle("dark");

    window.localStorage.setItem("theme", isDark ? "dark" : "light");
    setThemeLabel(isDark ? "Light" : "Dark");
  }

  return (
    <>
      <header className="stayfinder-floating-navbar fixed left-0 top-0 z-50 w-full border-0 bg-transparent shadow-none outline-none">
        <nav
          className={`mx-auto grid max-w-7xl grid-cols-[auto_1fr_auto] items-start gap-2 px-3 transition-all duration-300 lg:px-6 ${
            isScrolled ? "py-0.5" : "py-1"
          }`}
        >
          <div className="grid gap-1">
            <div className="flex min-w-0 items-center gap-2">
              <Link
                href="/"
                className="flex min-w-0 items-center gap-2 rounded-full bg-white/70 px-3 py-2 text-xl font-black tracking-tight text-slate-950 ring-1 ring-slate-200/70 backdrop-blur transition hover:bg-white dark:bg-white/10 dark:text-white dark:ring-white/10 lg:text-2xl"
                onClick={() => setMenuOpen(false)}
              >
                <span className="grid h-8 w-8 shrink-0 place-items-center rounded-full bg-slate-950 text-sm font-black text-white dark:bg-white dark:text-slate-950">
                  {"\u2302"}
                </span>

                <span className="truncate">StayFinder</span>
              </Link>

              <button
                type="button"
                onClick={() => setMenuOpen((current) => !current)}
                className="hidden h-10 w-10 place-items-center rounded-full bg-slate-950 text-lg font-black text-white shadow-sm transition hover:bg-slate-800 dark:bg-white dark:text-slate-950 lg:grid"
                aria-expanded={menuOpen}
                aria-label="Open navigation menu"
                title="Menu"
              >
                =
              </button>
            </div>
          </div>

          <div className="hidden justify-center lg:flex">
            <div className="flex items-center gap-2 rounded-full bg-white/35 p-1 ring-1 ring-white/30 backdrop-blur-xl dark:bg-slate-950/30 dark:ring-white/10">
              {portalLinks.map((link) => (
                <Link
                  key={link.href}
                  href={link.href}
                  aria-label={link.label}
                  title={link.label}
                  className={`group relative grid h-10 min-w-10 place-items-center rounded-full px-3 text-center transition ${
                    isActive(link.href)
                      ? "bg-slate-950 text-white dark:bg-white dark:text-slate-950"
                      : "text-slate-800 hover:bg-white/80 hover:text-slate-950 dark:text-white/80 dark:hover:bg-white/10 dark:hover:text-white"
                  }`}
                >
                  <span className={`stayfinder-business-icon-badge grid h-8 w-8 transform-gpu place-items-center rounded-[1rem] bg-gradient-to-br ${portalIconGradient(link.label)} text-white shadow-[0_10px_18px_rgba(15,23,42,0.18)] ring-1 ring-white/40 transition duration-300 ease-out group-hover:-translate-y-1 group-hover:scale-125 group-hover:ring-2 group-hover:ring-white/80 group-hover:shadow-[0_24px_38px_rgba(15,23,42,0.42)] active:translate-y-0 active:scale-95`}>
                    <PortalIcon label={link.label} />
                  </span>

                  <span className="pointer-events-none absolute top-12 scale-95 whitespace-nowrap rounded-full bg-slate-950/90 px-3 py-2 text-xs font-black text-white opacity-0 shadow-xl ring-1 ring-white/10 transition group-hover:scale-100 group-hover:opacity-100">
                    {link.label}
                  </span>
                </Link>
              ))}
            </div>
          </div>

          <div className="hidden items-center justify-end gap-2 lg:flex">
            <button
              type="button"
              className="rounded-full bg-white/70 px-4 py-2 text-sm font-bold text-slate-700 ring-1 ring-slate-200/80 backdrop-blur transition hover:bg-white dark:bg-white/10 dark:text-slate-200 dark:ring-white/10 dark:hover:bg-white/15"
            >
              Goa
            </button>

            <Link
              href="/list-property"
              className="rounded-full bg-emerald-600 px-4 py-2 text-sm font-black text-white shadow-sm transition hover:bg-emerald-700"
            >
              + List
            </Link>
          </div>

          <div className="col-start-3 row-start-1 flex shrink-0 items-center gap-1.5 lg:hidden">
            <button
              type="button"
              className="rounded-full bg-slate-950 px-3 py-2 text-xs font-black text-white shadow-sm transition hover:bg-slate-800 dark:bg-white dark:text-slate-950"
            >
              Goa
            </button>

            <Link
              href="/list-property"
              onClick={() => setMenuOpen(false)}
              className="rounded-full bg-emerald-600 px-3 py-2 text-xs font-black text-white shadow-sm transition hover:bg-emerald-700"
            >
              List
            </Link>

            <button
              type="button"
              onClick={() => setMenuOpen((current) => !current)}
              className="inline-flex h-10 w-10 items-center justify-center rounded-full bg-slate-950 text-white shadow-sm transition hover:bg-slate-800 dark:bg-white dark:text-slate-950"
              aria-expanded={menuOpen}
              aria-label="Open navigation menu"
            >
              <span className="text-lg leading-none">{menuOpen ? "x" : "="}</span>
            </button>
          </div>
        </nav>

        {menuOpen && (
          <div className="mx-auto max-w-7xl px-4 pb-4 lg:px-6">
            <div className="ml-auto grid gap-2 rounded-3xl border border-slate-200 bg-white/95 p-3 shadow-xl backdrop-blur dark:border-white/10 dark:bg-slate-950/95 lg:max-w-sm">
              <div className="grid grid-cols-3 gap-2">
                <button
                  type="button"
                  className="rounded-2xl bg-slate-100 px-3 py-3 text-sm font-black text-slate-900 dark:bg-white/10 dark:text-white"
                >
                  City: Goa
                </button>

                <button
                  type="button"
                  className="rounded-2xl bg-slate-100 px-3 py-3 text-sm font-black text-slate-900 dark:bg-white/10 dark:text-white"
                >
                  Lang: EN
                </button>

                <button
                  type="button"
                  onClick={toggleTheme}
                  className="rounded-2xl bg-slate-100 px-3 py-3 text-sm font-black text-slate-900 dark:bg-white/10 dark:text-white"
                >
                  {themeLabel}
                </button>
              </div>

              {menuLinks.map((link) => (
                <Link
                  key={link.href}
                  href={link.href}
                  onClick={() => setMenuOpen(false)}
                  className="rounded-2xl px-4 py-3 text-sm font-bold text-slate-700 transition hover:bg-slate-100 hover:text-slate-950 dark:text-slate-200 dark:hover:bg-white/10 dark:hover:text-white"
                >
                  {link.label}
                </Link>
              ))}
            </div>
          </div>
        )}
      </header>

      <nav className="stayfinder-floating-navbar fixed inset-x-0 bottom-0 z-50 border-t border-white/20 bg-slate-950/92 px-1 py-1 shadow-2xl backdrop-blur-xl lg:hidden">
        <div className="mx-auto grid max-w-md grid-cols-5 gap-1">
          {portalLinks.map((link) => (
            <Link
              key={link.href}
              href={link.href}
              aria-label={link.label}
              title={link.label}
              className={`flex items-center justify-center rounded-2xl px-1 py-2 text-center transition ${
                isActive(link.href)
                  ? "bg-white text-slate-950"
                  : "text-white/80 hover:bg-white/10 hover:text-white"
              }`}
            >
              <span className={`stayfinder-business-icon-badge grid h-8 w-8 transform-gpu place-items-center rounded-[1rem] bg-gradient-to-br ${portalIconGradient(link.label)} text-white shadow-[0_10px_18px_rgba(15,23,42,0.18)] ring-1 ring-white/40 transition duration-300 ease-out active:scale-95`}>
                <PortalIcon label={link.label} />
              </span>
            </Link>
          ))}
        </div>
      </nav>
    </>
  );
}







$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\components\Navbar.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (Test-Path $file) {
  Copy-Item $file "$backupDir\Navbar.before-desktop-left-rail-shell-$timestamp.tsx" -Force
}

$content = @'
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
    href: "/#contact",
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
      <header className="fixed left-0 top-0 z-50 w-full bg-transparent shadow-none">
        <nav
          className={`mx-auto flex max-w-7xl items-center justify-between gap-2 px-3 transition-all duration-300 md:px-6 ${
            isScrolled ? "py-0.5" : "py-1"
          }`}
        >
          <div className="flex min-w-0 items-center gap-2">
            <Link
              href="/"
              className="flex min-w-0 items-center gap-2 rounded-full bg-white/70 px-3 py-2 text-xl font-black tracking-tight text-slate-950 ring-1 ring-slate-200/70 backdrop-blur transition hover:bg-white dark:bg-white/10 dark:text-white dark:ring-white/10 md:text-2xl"
              onClick={() => setMenuOpen(false)}
            >
              <span className="grid h-8 w-8 shrink-0 place-items-center rounded-full bg-slate-950 text-sm font-black text-white dark:bg-white dark:text-slate-950">
                {"\u2302"}
              </span>

              <span className="truncate">StayFinder</span>
            </Link>
          </div>

          <div className="hidden items-center gap-2 md:flex">
            <Link
              href="/list-property"
              className="rounded-full bg-emerald-600 px-4 py-2 text-sm font-black text-white shadow-sm transition hover:bg-emerald-700"
            >
              + List
            </Link>

            <button
              type="button"
              className="rounded-full bg-white/70 px-4 py-2 text-sm font-bold text-slate-700 ring-1 ring-slate-200/80 backdrop-blur transition hover:bg-white dark:bg-white/10 dark:text-slate-200 dark:ring-white/10 dark:hover:bg-white/15"
            >
              Goa
            </button>

            <button
              type="button"
              className="rounded-full bg-white/70 px-4 py-2 text-sm font-bold text-slate-700 ring-1 ring-slate-200/80 backdrop-blur transition hover:bg-white dark:bg-white/10 dark:text-slate-200 dark:ring-white/10 dark:hover:bg-white/15"
            >
              EN
            </button>

            <button
              type="button"
              onClick={toggleTheme}
              className="rounded-full bg-white/70 px-4 py-2 text-sm font-bold text-slate-700 ring-1 ring-slate-200/80 backdrop-blur transition hover:bg-white dark:bg-white/10 dark:text-slate-200 dark:ring-white/10 dark:hover:bg-white/15"
            >
              {themeLabel}
            </button>

            <button
              type="button"
              onClick={() => setMenuOpen((current) => !current)}
              className="rounded-full bg-slate-950 px-4 py-2 text-sm font-black text-white shadow-sm transition hover:bg-slate-800 dark:bg-white dark:text-slate-950"
              aria-expanded={menuOpen}
              aria-label="Open navigation menu"
            >
              Menu
            </button>
          </div>

          <div className="flex shrink-0 items-center gap-1.5 md:hidden">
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
          <div className="mx-auto max-w-7xl px-4 pb-4 md:px-6">
            <div className="ml-auto grid gap-2 rounded-3xl border border-slate-200 bg-white/95 p-3 shadow-xl backdrop-blur dark:border-white/10 dark:bg-slate-950/95 md:max-w-sm">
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

      <nav className="fixed left-4 top-1/2 z-50 hidden -translate-y-1/2 rounded-[2rem] border border-white/30 bg-slate-950/82 p-2 shadow-2xl backdrop-blur-xl md:flex md:flex-col md:gap-2">
        {portalLinks.map((link) => (
          <Link
            key={link.href}
            href={link.href}
            aria-label={link.label}
            title={link.label}
            className={`group relative grid h-12 w-12 place-items-center rounded-2xl text-center transition ${
              isActive(link.href)
                ? "bg-white text-slate-950"
                : "text-white/80 hover:bg-white/10 hover:text-white"
            }`}
          >
            <span className="text-xs font-black">{link.shortLabel}</span>

            <span className="pointer-events-none absolute left-14 scale-95 whitespace-nowrap rounded-full bg-slate-950/90 px-3 py-2 text-xs font-black text-white opacity-0 shadow-xl ring-1 ring-white/10 transition group-hover:scale-100 group-hover:opacity-100">
              {link.label}
            </span>
          </Link>
        ))}
      </nav>

      <nav className="fixed inset-x-0 bottom-0 z-50 border-t border-white/20 bg-slate-950/92 px-1 py-1 shadow-2xl backdrop-blur-xl md:hidden">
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
              <span className="grid h-8 min-w-8 place-items-center rounded-full border border-current px-2 text-[10px] font-black">
                {link.shortLabel}
              </span>
            </Link>
          ))}
        </div>
      </nav>
    </>
  );
}
'@

Set-Content -Path $file -Value $content -Encoding UTF8

Write-Host ""
Write-Host "Desktop left rail shell patch complete."
Write-Host "Updated:"
Write-Host $file
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir
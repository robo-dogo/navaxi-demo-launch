$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\components\Navbar.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (Test-Path $file) {
  Copy-Item $file "$backupDir\Navbar.before-homepage-nav-$timestamp.tsx" -Force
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

const primaryNavLinks: NavLink[] = [
  {
    label: "Home",
    shortLabel: "H",
    href: "/",
  },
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
    label: "Hostel/PG",
    shortLabel: "PG",
    href: "/#pg",
  },
];

const menuLinks = [
  {
    label: "List Property",
    href: "/list-property",
  },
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
      <header
        className={`fixed left-0 top-0 z-50 w-full transition-all duration-300 ${
          isScrolled
            ? "border-b border-white/20 bg-white/60 shadow-sm backdrop-blur-xl"
            : "border-b border-slate-200 bg-white/95 shadow-sm backdrop-blur"
        }`}
      >
        <nav
          className={`mx-auto flex max-w-7xl items-center justify-between px-4 transition-all duration-300 md:px-6 ${
            isScrolled ? "py-2" : "py-4"
          }`}
        >
          <Link
            href="/"
            className="flex items-center gap-2 rounded-full bg-white/70 px-3 py-2 text-xl font-black tracking-tight text-slate-950 ring-1 ring-slate-200/70 backdrop-blur transition hover:bg-white md:text-2xl"
            onClick={() => setMenuOpen(false)}
          >
            <span className="grid h-8 w-8 place-items-center rounded-full bg-slate-950 text-xs font-black text-white">
              SF
            </span>
            <span>StayFinder</span>
          </Link>

          <div className="hidden items-center gap-2 md:flex">
            {primaryNavLinks.map((link) => (
              <Link
                key={link.href}
                href={link.href}
                className={`group inline-flex items-center gap-2 rounded-full px-3 py-2 text-sm font-bold transition ${
                  isActive(link.href)
                    ? "bg-slate-950 text-white shadow-sm"
                    : "bg-white/60 text-slate-700 ring-1 ring-slate-200/80 backdrop-blur hover:bg-white hover:text-slate-950"
                }`}
              >
                <span className="grid h-7 min-w-7 place-items-center rounded-full bg-slate-100 px-2 text-[11px] font-black text-slate-900 group-hover:bg-slate-200">
                  {link.shortLabel}
                </span>

                <span
                  className={`overflow-hidden whitespace-nowrap transition-all duration-300 ${
                    isScrolled ? "max-w-0 opacity-0" : "max-w-28 opacity-100"
                  }`}
                >
                  {link.label}
                </span>
              </Link>
            ))}
          </div>

          <div className="hidden items-center gap-2 md:flex">
            <button
              type="button"
              className="rounded-full bg-white/70 px-4 py-2 text-sm font-bold text-slate-700 ring-1 ring-slate-200/80 backdrop-blur transition hover:bg-white"
            >
              Goa
            </button>

            <button
              type="button"
              className="rounded-full bg-white/70 px-4 py-2 text-sm font-bold text-slate-700 ring-1 ring-slate-200/80 backdrop-blur transition hover:bg-white"
            >
              EN
            </button>

            <button
              type="button"
              onClick={toggleTheme}
              className="rounded-full bg-white/70 px-4 py-2 text-sm font-bold text-slate-700 ring-1 ring-slate-200/80 backdrop-blur transition hover:bg-white"
            >
              {themeLabel}
            </button>

            <button
              type="button"
              onClick={() => setMenuOpen((current) => !current)}
              className="rounded-full bg-slate-950 px-4 py-2 text-sm font-black text-white shadow-sm transition hover:bg-slate-800"
              aria-expanded={menuOpen}
              aria-label="Open navigation menu"
            >
              Menu
            </button>
          </div>

          <button
            type="button"
            onClick={() => setMenuOpen((current) => !current)}
            className="inline-flex h-11 w-11 items-center justify-center rounded-full bg-slate-950 text-white shadow-sm transition hover:bg-slate-800 md:hidden"
            aria-expanded={menuOpen}
            aria-label="Open navigation menu"
          >
            <span className="text-xl leading-none">{menuOpen ? "x" : "="}</span>
          </button>
        </nav>

        {menuOpen && (
          <div className="mx-auto max-w-7xl px-4 pb-4 md:px-6">
            <div className="ml-auto grid gap-2 rounded-3xl border border-slate-200 bg-white/95 p-3 shadow-xl backdrop-blur md:max-w-sm">
              <div className="grid grid-cols-3 gap-2">
                <button
                  type="button"
                  className="rounded-2xl bg-slate-100 px-3 py-3 text-sm font-black text-slate-900"
                >
                  City: Goa
                </button>

                <button
                  type="button"
                  className="rounded-2xl bg-slate-100 px-3 py-3 text-sm font-black text-slate-900"
                >
                  Lang: EN
                </button>

                <button
                  type="button"
                  onClick={toggleTheme}
                  className="rounded-2xl bg-slate-100 px-3 py-3 text-sm font-black text-slate-900"
                >
                  {themeLabel}
                </button>
              </div>

              {menuLinks.map((link) => (
                <Link
                  key={link.href}
                  href={link.href}
                  onClick={() => setMenuOpen(false)}
                  className="rounded-2xl px-4 py-3 text-sm font-bold text-slate-700 transition hover:bg-slate-100 hover:text-slate-950"
                >
                  {link.label}
                </Link>
              ))}

              <Link
                href="/list-property"
                onClick={() => setMenuOpen(false)}
                className="rounded-2xl bg-emerald-600 px-4 py-3 text-center text-sm font-black text-white transition hover:bg-emerald-700"
              >
                + List Property
              </Link>
            </div>
          </div>
        )}
      </header>

      <nav className="fixed bottom-3 left-1/2 z-50 w-[calc(100%-1.5rem)] max-w-md -translate-x-1/2 rounded-3xl border border-white/30 bg-slate-950/88 p-2 shadow-2xl backdrop-blur-xl md:hidden">
        <div className="grid grid-cols-5 gap-1">
          {primaryNavLinks.map((link) => (
            <Link
              key={link.href}
              href={link.href}
              className={`flex flex-col items-center justify-center rounded-2xl px-2 py-2 text-center transition ${
                isActive(link.href)
                  ? "bg-white text-slate-950"
                  : "text-white/80 hover:bg-white/10 hover:text-white"
              }`}
            >
              <span className="grid h-7 min-w-7 place-items-center rounded-full border border-current px-2 text-[10px] font-black">
                {link.shortLabel}
              </span>
              <span className="mt-1 text-[10px] font-bold leading-tight">
                {link.label}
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
Write-Host "Navbar patch complete."
Write-Host "Updated:"
Write-Host $file
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir
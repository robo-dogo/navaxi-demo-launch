$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$pageFile = "$project\app\page.tsx"
$navbarFile = "$project\components\Navbar.tsx"
$backupDir = "$project\debug-output\backups"
$debugDir = "$project\debug-output"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
New-Item -ItemType Directory -Path $debugDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (Test-Path $pageFile) {
  Copy-Item $pageFile "$backupDir\page.before-universal-image-grid-shell-$timestamp.tsx" -Force
}

if (Test-Path $navbarFile) {
  Copy-Item $navbarFile "$backupDir\Navbar.before-universal-image-grid-shell-$timestamp.tsx" -Force
}

$page = Get-Content $pageFile -Raw
$warnings = @()

# ------------------------------------------------------------
# 1. NAVBAR: business dimensions back in desktop navbar as icon-only hover pills.
#    Mobile bottom dock remains locked.
#    Left rail removed.
# ------------------------------------------------------------

$navbar = @'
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
      <header className="fixed left-0 top-0 z-50 w-full border-0 bg-transparent shadow-none outline-none">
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
                  <span className="text-xs font-black">{link.shortLabel}</span>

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

      <nav className="fixed inset-x-0 bottom-0 z-50 border-t border-white/20 bg-slate-950/92 px-1 py-1 shadow-2xl backdrop-blur-xl lg:hidden">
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

# ------------------------------------------------------------
# 2. UNIVERSAL IMAGE-GRID TILE CARD
#    Mobile/tablet/desktop all use the same image-first card family.
#    Density scales through responsive text/overlay sizing.
# ------------------------------------------------------------

$newPropertyPhotoTileCard = @'
function PropertyPhotoTileCard({ property }: { property: Property }) {
  const amenities = Array.isArray(property.amenities)
    ? property.amenities.map(displayText).filter(Boolean)
    : [];

  const shownAmenities = amenities.slice(0, 6);
  const hasMoreAmenities = amenities.length > shownAmenities.length;

  return (
    <Link
      href={`/property/${property.id}`}
      className="group relative aspect-square overflow-hidden bg-slate-200 focus:outline-none sm:aspect-auto sm:h-[18svh] sm:min-h-36 lg:h-[18svh] lg:max-h-56"
      title={displayText(property.title) || "Property"}
    >
      <img
        src={normalizeImageSrc(property.image)}
        alt={displayText(property.title) || "Property image"}
        className="h-full w-full object-cover transition duration-300 group-hover:scale-105 group-focus:scale-105 group-active:scale-105"
      />

      <div className="absolute inset-0 bg-gradient-to-t from-slate-950/55 via-transparent to-slate-950/15" />

      <div className="absolute right-1 top-1 z-10 grid justify-items-end gap-1 sm:right-2 sm:top-2">
        <span className="max-w-24 truncate rounded-full bg-white/95 px-2 py-1 text-[9px] font-black text-slate-950 shadow-md backdrop-blur sm:max-w-32 sm:text-[10px] lg:text-xs">
          {displayText(property.price) || "Ask"}
        </span>

        {property.bedrooms && (
          <span className="rounded-full bg-white/90 px-2 py-0.5 text-[9px] font-black text-slate-950 shadow-md backdrop-blur sm:text-[10px] lg:text-xs">
            {displayText(property.bedrooms)} Beds
          </span>
        )}
      </div>

      {property.isVerified && (
        <span className="absolute left-1 top-1 z-10 rounded-full bg-white/90 px-2 py-0.5 text-[8px] font-black text-slate-950 shadow-md backdrop-blur sm:left-2 sm:top-2 sm:text-[10px]">
          Verified
        </span>
      )}

      <div className="absolute inset-x-1 bottom-1 z-10 sm:inset-x-2 sm:bottom-2">
        <p className="truncate rounded-full bg-slate-950/72 px-2 py-1 text-[9px] font-black text-white shadow-md backdrop-blur sm:text-[10px] lg:text-xs">
          {displayText(property.location) || displayText(property.city) || "Location"}
        </p>
      </div>

      <div className="absolute inset-0 flex flex-col justify-end bg-slate-950/0 p-2 opacity-0 transition duration-200 group-hover:bg-slate-950/72 group-hover:opacity-100 group-focus:bg-slate-950/72 group-focus:opacity-100 group-active:bg-slate-950/72 group-active:opacity-100 sm:p-3">
        <p className="truncate text-[10px] font-black text-white sm:text-xs lg:text-sm">
          {displayText(property.title) || "Untitled"}
        </p>

        <p className="truncate text-[9px] font-semibold text-white/75 sm:text-[10px] lg:text-xs">
          {displayText(property.type) || "Property"}
        </p>

        <div className="mt-2 hidden flex-wrap gap-1 sm:flex">
          {property.bathrooms && (
            <span className="rounded-full bg-white/15 px-2 py-1 text-[9px] font-black text-white">
              {displayText(property.bathrooms)} Ba
            </span>
          )}

          {property.area && (
            <span className="rounded-full bg-white/15 px-2 py-1 text-[9px] font-black text-white">
              {displayText(property.area)}
            </span>
          )}

          {shownAmenities.map((amenity) => (
            <span
              key={amenity}
              title={amenity}
              className="grid h-6 min-w-6 place-items-center rounded-full bg-white px-1.5 text-[8px] font-black text-slate-950"
            >
              {amenityBadgeLabel(amenity)}
            </span>
          ))}

          {hasMoreAmenities && (
            <span className="grid h-6 min-w-6 place-items-center rounded-full bg-white/15 px-1.5 text-[8px] font-black text-white">
              ...
            </span>
          )}
        </div>
      </div>
    </Link>
  );
}
'@

$page2 = [regex]::Replace(
  $page,
  'function PropertyPhotoTileCard\(\{ property \}: \{ property: Property \}\) \{[\s\S]*?\n\}\r?\n\r?\nfunction PropertyTileCard',
  $newPropertyPhotoTileCard + "`r`n`r`nfunction PropertyTileCard"
)

if ($page2 -eq $page) {
  $warnings += "PropertyPhotoTileCard replacement did not match."
} else {
  $page = $page2
}

# ------------------------------------------------------------
# 3. TILE RENDER: use the universal image-grid card at all widths.
#    3 columns at all shell sizes.
# ------------------------------------------------------------

$oldTileRenderPattern = 'listingView === "tiles" \? \(\s*<>\s*<div className="grid grid-cols-3 gap-\[2px\] md:hidden">[\s\S]*?</>\s*\) : \('

$newTileRender = @'
listingView === "tiles" ? (
            <div className="grid grid-cols-3 gap-[2px] sm:gap-[6px] lg:gap-2">
              {visibleProperties.map((property) => (
                <PropertyPhotoTileCard key={String(property.id)} property={property} />
              ))}
            </div>
          ) : (
'@

$page2 = [regex]::Replace($page, $oldTileRenderPattern, $newTileRender)

if ($page2 -eq $page) {
  $warnings += "Tile render replacement did not match. Trying fallback replace."

  $fallbackOld = @'
          listingView === "tiles" ? (
            <>
              <div className="grid grid-cols-3 gap-[2px] md:hidden">
                {visibleProperties.map((property) => (
                  <PropertyPhotoTileCard key={String(property.id)} property={property} />
                ))}
              </div>

              <div className="hidden gap-4 md:grid md:grid-cols-2 lg:grid-cols-3 2xl:grid-cols-4">
                {visibleProperties.map((property) => (
                  <PropertyTileCard key={String(property.id)} property={property} />
                ))}
              </div>
            </>
          ) : (
'@

  $page2 = $page.Replace($fallbackOld, @'
          listingView === "tiles" ? (
            <div className="grid grid-cols-3 gap-[2px] sm:gap-[6px] lg:gap-2">
              {visibleProperties.map((property) => (
                <PropertyPhotoTileCard key={String(property.id)} property={property} />
              ))}
            </div>
          ) : (
'@)
}

if ($page2 -eq $page) {
  $warnings += "Tile render fallback also did not match."
} else {
  $page = $page2
}

# ------------------------------------------------------------
# 4. Shell/content spacing:
#    keep the clean gap from prior patch.
# ------------------------------------------------------------

$page = [regex]::Replace(
  $page,
  '<section id="properties" className="relative z-0 mx-auto max-w-7xl scroll-mt-40 px-4 pb-16[^"]*">',
  '<section id="properties" className="relative z-0 mx-auto max-w-7xl scroll-mt-40 px-4 pb-16 pt-[6px] md:px-6">'
)

# Keep view switch under minimized prompt, but not too close.
$page = [regex]::Replace(
  $page,
  'className=\{isChatOpen \? "h-\[calc\(100svh-4rem\)\] md:h-\[calc\(100svh-3\.5rem\)\]" : "h-\[[^"]+\] md:h-[^"]+"\}',
  'className={isChatOpen ? "h-[calc(100svh-4rem)] md:h-[calc(100svh-3.5rem)]" : "h-[8.6rem] sm:h-[8.95rem] md:h-36"}'
)

if ($warnings.Count -gt 0) {
  $warnings | Out-File "$debugDir\patch-universal-image-grid-shell-warnings.txt"
  Write-Host ""
  Write-Host "Warnings saved to:"
  Write-Host "$debugDir\patch-universal-image-grid-shell-warnings.txt"
}

Set-Content -Path $pageFile -Value $page -Encoding UTF8
Set-Content -Path $navbarFile -Value $navbar -Encoding UTF8

Write-Host ""
Write-Host "Universal image grid shell patch complete."
Write-Host "Updated:"
Write-Host $pageFile
Write-Host $navbarFile
Write-Host ""
Write-Host "Backups saved in:"
Write-Host $backupDir
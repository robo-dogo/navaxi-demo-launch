$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "demo-view-five-slot-navbar-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-demo-view-five-slot-navbar-$stamp" -Force
    Log "BACKUP: $Path.bak-demo-view-five-slot-navbar-$stamp"
  }
}

function Add-LayoutComponent {
  param(
    [string]$LayoutFile,
    [string]$ComponentName,
    [string]$ImportLine
  )

  $layout = Get-Content -Raw -Path $LayoutFile

  if ($layout -notmatch $ComponentName) {
    $lines = $layout -split "`r?`n"
    $lastImportIndex = -1

    for ($i = 0; $i -lt $lines.Count; $i++) {
      if ($lines[$i] -match '^\s*import\s+') {
        $lastImportIndex = $i
      }
    }

    if ($lastImportIndex -ge 0) {
      $before = $lines[0..$lastImportIndex]
      $after = @()

      if ($lastImportIndex + 1 -lt $lines.Count) {
        $after = $lines[($lastImportIndex + 1)..($lines.Count - 1)]
      }

      $lines = @($before + $ImportLine + $after)
      $layout = $lines -join "`r`n"
    } else {
      $layout = $ImportLine + "`r`n" + $layout
    }

    $layout = [regex]::Replace(
      $layout,
      '(<body\b[^>]*>)',
      "`$1`r`n        <$ComponentName />",
      1
    )

    Set-Content -Path $LayoutFile -Value $layout -Encoding UTF8
    Log "PATCHED: mounted $ComponentName in app\layout.tsx"
  } else {
    Log "SKIPPED: $ComponentName already mounted"
  }
}

"PATCH: DEMO VIEW FIVE SLOT NAVBAR" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$componentsDir = Join-Path $root "components"
if (!(Test-Path $componentsDir)) {
  New-Item -ItemType Directory -Path $componentsDir | Out-Null
}

$layoutFile = Join-Path $root "app\layout.tsx"
$globalsFile = Join-Path $root "app\globals.css"

if (!(Test-Path $layoutFile)) {
  throw "Missing app\layout.tsx"
}

if (!(Test-Path $globalsFile)) {
  throw "Missing app\globals.css"
}

# -------------------------------------------------------------------
# 1. Replace the old floating top controls with inert null to prevent overlap.
# -------------------------------------------------------------------

$oldTopControls = Join-Path $componentsDir "DemoViewTopViewControls.tsx"
if (Test-Path $oldTopControls) {
  Backup-File $oldTopControls

  @'
"use client";

export default function DemoViewTopViewControls() {
  return null;
}
'@ | Set-Content -Path $oldTopControls -Encoding UTF8

  Log "PATCHED: DemoViewTopViewControls made inert to stop overlap"
}

# -------------------------------------------------------------------
# 2. Create one fixed five-slot navbar for /demo-view only.
# -------------------------------------------------------------------

$navbarFile = Join-Path $componentsDir "DemoViewFiveSlotNavbar.tsx"
Backup-File $navbarFile

$navbarCode = @'
"use client";

import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { usePathname } from "next/navigation";

type DemoMode = "grid" | "basic";

const cityOptions = ["All", "Goa", "Panaji", "Jamshedpur", "Sakchi", "Bistupur", "Mango"];

function isDemoView(pathname: string) {
  return pathname === "/demo-view" || pathname.startsWith("/demo-view/");
}

function textOf(element: Element | null) {
  return element?.textContent?.trim().toLowerCase() || "";
}

function clickExistingModeButton(mode: DemoMode) {
  const buttons = Array.from(document.querySelectorAll("button,a")) as HTMLElement[];

  const match = buttons.find((button) => {
    if (button.closest(".navaxi-demo-view-five-slot-navbar")) return false;

    const text = textOf(button);

    if (mode === "basic") {
      return text === "basic" || text.includes("basic view") || text.includes("basic");
    }

    return (
      text === "grid" ||
      text.includes("grid view") ||
      text.includes("photo grid") ||
      text.includes("browse")
    );
  });

  if (match) {
    match.click();
    return true;
  }

  return false;
}

function markBasicCards() {
  const articles = Array.from(document.querySelectorAll<HTMLElement>("main article"));

  for (const article of articles) {
    const text = textOf(article);

    const looksBasic =
      text.includes("like") &&
      text.includes("share") &&
      text.includes("save") &&
      (text.includes("detail") || text.includes("details"));

    if (looksBasic) {
      article.classList.add("navaxi-demo-basic-card");
    }
  }
}

function detectMode(): DemoMode {
  markBasicCards();
  return document.querySelectorAll(".navaxi-demo-basic-card").length > 0 ? "basic" : "grid";
}

function hideCopiedNavbarPieces() {
  document.body.classList.add("navaxi-demo-view-five-slot-active");

  const candidates = Array.from(document.querySelectorAll<HTMLElement>("nav, header, section.fixed, div.fixed"));

  for (const item of candidates) {
    if (item.closest(".navaxi-demo-view-five-slot-navbar")) continue;
    if (item.closest(".navaxi-demo-view-local-promptbar")) continue;

    const rect = item.getBoundingClientRect();
    if (rect.top < 96 && rect.height < 90) {
      item.classList.add("navaxi-demo-view-hide-copied-topbar");
    }
  }
}

function applyCityFilter(city: string) {
  const clean = city.trim().toLowerCase();

  const cards = Array.from(
    document.querySelectorAll<HTMLElement>("main article, main button, main a")
  ).filter((item) => {
    const text = item.textContent?.trim() || "";
    const hasImage = Boolean(item.querySelector("img"));
    return text.length > 12 || hasImage;
  });

  for (const card of cards) {
    if (clean === "all" || !clean) {
      card.style.removeProperty("opacity");
      card.style.removeProperty("filter");
      card.style.removeProperty("pointer-events");
      continue;
    }

    const haystack = [
      card.textContent || "",
      card.getAttribute("aria-label") || "",
      card.getAttribute("title") || "",
      card.querySelector("img")?.getAttribute("alt") || "",
    ].join(" ").toLowerCase();

    const match = haystack.includes(clean);

    if (match) {
      card.style.removeProperty("opacity");
      card.style.removeProperty("filter");
      card.style.removeProperty("pointer-events");
    } else {
      card.style.opacity = "0.28";
      card.style.filter = "grayscale(0.35)";
      card.style.pointerEvents = "none";
    }
  }
}

function GridIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-4 w-4" aria-hidden="true">
      <path fill="currentColor" d="M4 4h7v7H4V4Zm9 0h7v7h-7V4ZM4 13h7v7H4v-7Zm9 0h7v7h-7v-7Z" />
    </svg>
  );
}

function ListIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-4 w-4" aria-hidden="true">
      <path fill="currentColor" d="M4 6.3C4 5.6 4.6 5 5.3 5h13.4a1.3 1.3 0 0 1 0 2.6H5.3C4.6 7.6 4 7 4 6.3Zm0 5.7c0-.7.6-1.3 1.3-1.3h13.4a1.3 1.3 0 0 1 0 2.6H5.3C4.6 13.3 4 12.7 4 12Zm0 5.7c0-.7.6-1.3 1.3-1.3h13.4a1.3 1.3 0 0 1 0 2.6H5.3C4.6 19 4 18.4 4 17.7Z" />
    </svg>
  );
}

function MenuIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-5 w-5" aria-hidden="true">
      <path fill="currentColor" d="M4 7h16v2.4H4V7Zm0 4h16v2.4H4V11Zm0 4h16v2.4H4V15Z" />
    </svg>
  );
}

export default function DemoViewFiveSlotNavbar() {
  const pathname = usePathname() || "/";
  const [mode, setMode] = useState<DemoMode>("grid");
  const [city, setCity] = useState("Goa");
  const [cityOpen, setCityOpen] = useState(false);
  const [menuOpen, setMenuOpen] = useState(false);

  const visible = useMemo(() => isDemoView(pathname), [pathname]);

  useEffect(() => {
    if (!visible) return;

    hideCopiedNavbarPieces();

    const timers = [
      window.setTimeout(hideCopiedNavbarPieces, 120),
      window.setTimeout(hideCopiedNavbarPieces, 600),
      window.setTimeout(() => setMode(detectMode()), 700),
    ];

    return () => {
      timers.forEach((timer) => window.clearTimeout(timer));
      document.body.classList.remove("navaxi-demo-view-five-slot-active");
    };
  }, [visible]);

  if (!visible) return null;

  function switchMode(nextMode: DemoMode) {
    setMode(nextMode);
    clickExistingModeButton(nextMode);

    window.setTimeout(() => {
      markBasicCards();
      setMode(detectMode());
      applyCityFilter(city);
    }, 180);
  }

  function selectCity(nextCity: string) {
    setCity(nextCity);
    setCityOpen(false);

    window.setTimeout(() => applyCityFilter(nextCity), 100);
  }

  return (
    <nav className="navaxi-demo-view-five-slot-navbar fixed inset-x-0 top-0 z-[120] border-b border-white/10 bg-slate-950/95 px-2 py-2 text-white shadow-xl shadow-slate-950/30 backdrop-blur">
      <div className="grid w-full grid-cols-[minmax(86px,1fr)_70px_76px_58px_42px] items-center gap-1 sm:grid-cols-[minmax(120px,1fr)_78px_92px_74px_48px]">
        <Link
          href="/demo-view"
          className="truncate pl-1 text-left text-[14px] font-black tracking-tight text-white sm:text-base"
          aria-label="Navaxi AI"
        >
          Navaxi AI
        </Link>

        <div className="mx-auto flex h-9 w-[68px] items-center justify-center overflow-hidden rounded-full border border-white/15 bg-white/10 p-1 sm:w-[74px]">
          <button
            type="button"
            onClick={() => switchMode("grid")}
            className={`grid h-7 w-7 place-items-center rounded-full transition active:scale-95 ${
              mode === "grid" ? "bg-emerald-300 text-slate-950" : "text-white"
            }`}
            aria-label="Grid view"
          >
            <GridIcon />
          </button>
          <button
            type="button"
            onClick={() => switchMode("basic")}
            className={`grid h-7 w-7 place-items-center rounded-full transition active:scale-95 ${
              mode === "basic" ? "bg-emerald-300 text-slate-950" : "text-white"
            }`}
            aria-label="List view"
          >
            <ListIcon />
          </button>
        </div>

        <div className="relative mx-auto w-full">
          <button
            type="button"
            onClick={() => setCityOpen((current) => !current)}
            className="h-9 w-full truncate rounded-full border border-white/15 bg-white/10 px-2 text-[10px] font-black uppercase tracking-[0.1em] text-white active:scale-95 sm:text-[11px]"
          >
            {city}
          </button>

          {cityOpen ? (
            <div className="absolute right-0 mt-2 w-40 overflow-hidden rounded-2xl border border-white/15 bg-slate-950/95 p-1 shadow-2xl shadow-slate-950/40">
              {cityOptions.map((option) => (
                <button
                  key={option}
                  type="button"
                  onClick={() => selectCity(option)}
                  className={`block w-full rounded-xl px-3 py-2 text-left text-[11px] font-black uppercase tracking-[0.1em] ${
                    option === city
                      ? "bg-emerald-300 text-slate-950"
                      : "text-white hover:bg-white/10"
                  }`}
                >
                  {option}
                </button>
              ))}
            </div>
          ) : null}
        </div>

        <Link
          href="/demo-listing"
          className="mx-auto grid h-9 w-full place-items-center rounded-full border border-white/15 bg-white/10 px-2 text-[10px] font-black uppercase tracking-[0.1em] text-white active:scale-95 sm:text-[11px]"
        >
          List
        </Link>

        <div className="relative ml-auto">
          <button
            type="button"
            onClick={() => setMenuOpen((current) => !current)}
            className="grid h-9 w-9 place-items-center rounded-full border border-white/15 bg-white/10 text-white active:scale-95"
            aria-label="Menu"
          >
            <MenuIcon />
          </button>

          {menuOpen ? (
            <div className="absolute right-0 mt-2 w-44 overflow-hidden rounded-2xl border border-white/15 bg-slate-950/95 p-1 text-white shadow-2xl shadow-slate-950/40">
              {[
                ["Demo View", "/demo-view"],
                ["Create Listing", "/demo-listing"],
                ["Workspace", "/consultant-workspace"],
                ["Build Project", "/build-project"],
                ["Support", "/support"],
              ].map(([label, href]) => (
                <Link
                  key={href}
                  href={href}
                  className="block rounded-xl px-3 py-2 text-[11px] font-black uppercase tracking-[0.1em] hover:bg-white/10"
                  onClick={() => setMenuOpen(false)}
                >
                  {label}
                </Link>
              ))}
            </div>
          ) : null}
        </div>
      </div>
    </nav>
  );
}
'@

Set-Content -Path $navbarFile -Value $navbarCode -Encoding UTF8
Log "CREATED/UPDATED: components\DemoViewFiveSlotNavbar.tsx"

# -------------------------------------------------------------------
# 3. Mount five-slot navbar.
# -------------------------------------------------------------------

Backup-File $layoutFile
Add-LayoutComponent -LayoutFile $layoutFile -ComponentName "DemoViewFiveSlotNavbar" -ImportLine 'import DemoViewFiveSlotNavbar from "@/components/DemoViewFiveSlotNavbar";'

# -------------------------------------------------------------------
# 4. Add route-scoped CSS to hide copied navbar/topbar and prevent overlap.
# -------------------------------------------------------------------

Backup-File $globalsFile
$globals = Get-Content -Raw -Path $globalsFile

$cssBlock = @'

/* =========================================================
   Navaxi Demo View Five-Slot Navbar
   Independent /demo-view navbar. Hides copied topbar only on
   /demo-view so controls do not overlap.
   ========================================================= */

body.navaxi-demo-view-five-slot-active .navaxi-demo-view-hide-copied-topbar {
  display: none !important;
  pointer-events: none !important;
}

body.navaxi-demo-view-five-slot-active .navaxi-demo-view-five-slot-navbar {
  display: block !important;
  pointer-events: auto !important;
}

body.navaxi-demo-view-five-slot-active .navaxi-demo-view-top-controls,
body.navaxi-demo-view-five-slot-active .navaxi-demo-view-city-control {
  display: none !important;
  pointer-events: none !important;
}

body.navaxi-demo-view-five-slot-active {
  overflow-x: hidden !important;
}
'@

if ($globals -notmatch "Navaxi Demo View Five-Slot Navbar") {
  Add-Content -Path $globalsFile -Value $cssBlock -Encoding UTF8
  Log "PATCHED: app\globals.css added five-slot navbar CSS"
} else {
  Log "SKIPPED: five-slot navbar CSS already exists"
}

Log ""
Log "SUMMARY"
Log "Created independent five-slot navbar for /demo-view."
Log "Old floating switch made inert."
Log "Copied topbar hidden only on /demo-view."
Log "Navbar mobile columns: brand, view switch, city, list, menu."
Log "Brand is far left, menu is far right."
Log "No /shellpage edits."

Write-Host ""
Write-Host "Five-slot navbar patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-five-slot-navbar.txt"
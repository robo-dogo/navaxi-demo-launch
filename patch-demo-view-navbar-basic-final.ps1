$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "demo-view-navbar-basic-final-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-demo-view-navbar-basic-final-$stamp" -Force
    Log "BACKUP: $Path.bak-demo-view-navbar-basic-final-$stamp"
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

"PATCH: DEMO VIEW NAVBAR SWITCH + BASIC DETAILS FINAL" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$componentsDir = Join-Path $root "components"
if (!(Test-Path $componentsDir)) {
  New-Item -ItemType Directory -Path $componentsDir | Out-Null
}

$layoutFile = Join-Path $root "app\layout.tsx"
$globalsFile = Join-Path $root "app\globals.css"
$demoViewFile = Join-Path $root "app\demo-view\page.tsx"

if (!(Test-Path $layoutFile)) {
  throw "Missing app\layout.tsx"
}

if (!(Test-Path $globalsFile)) {
  throw "Missing app\globals.css"
}

# -------------------------------------------------------------------
# 1. Replace DemoViewTopViewControls with clean SVG icon switch.
# It positions itself beside the Navaxi AI brand by measuring the brand text.
# -------------------------------------------------------------------

$topControlsFile = Join-Path $componentsDir "DemoViewTopViewControls.tsx"
Backup-File $topControlsFile

$topControlsCode = @'
"use client";

import { useEffect, useMemo, useState } from "react";
import { usePathname } from "next/navigation";

type DemoMode = "grid" | "basic";

function isDemoView(pathname: string) {
  return pathname === "/demo-view" || pathname.startsWith("/demo-view/");
}

function textOf(element: Element | null) {
  return element?.textContent?.trim().toLowerCase() || "";
}

function findBrandElement() {
  const candidates = Array.from(document.querySelectorAll<HTMLElement>("a,div,span,p,h1,h2,button"));

  return candidates
    .filter((element) => {
      const text = element.textContent?.trim() || "";
      const rect = element.getBoundingClientRect();

      return (
        text.includes("Navaxi AI") &&
        rect.top >= 0 &&
        rect.top < 90 &&
        rect.width > 40 &&
        rect.height > 10
      );
    })
    .sort((a, b) => {
      const aRect = a.getBoundingClientRect();
      const bRect = b.getBoundingClientRect();

      return aRect.width - bRect.width;
    })[0];
}

function hideLogoMarkNearBrand() {
  const brand = findBrandElement();
  if (!brand) return;

  const brandContainer = brand.closest("a,div") as HTMLElement | null;
  if (!brandContainer) return;

  const iconCandidate = Array.from(brandContainer.querySelectorAll<HTMLElement>("svg,img"))
    .filter((item) => {
      const rect = item.getBoundingClientRect();

      return (
        rect.width > 8 &&
        rect.width < 48 &&
        rect.height > 8 &&
        rect.height < 48
      );
    })[0];

  if (iconCandidate) {
    iconCandidate.classList.add("navaxi-demo-view-hidden-logo-mark");
  }
}

function findControlPosition() {
  const brand = findBrandElement();
  if (!brand) {
    return {
      left: 128,
      top: 12,
    };
  }

  const rect = brand.getBoundingClientRect();

  return {
    left: Math.min(rect.right + 8, window.innerWidth - 100),
    top: Math.max(8, rect.top + rect.height / 2 - 18),
  };
}

function clickExistingModeButton(mode: DemoMode) {
  const buttons = Array.from(document.querySelectorAll("button,a")) as HTMLElement[];

  const match = buttons.find((button) => {
    if (button.closest(".navaxi-demo-view-top-controls")) return false;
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

function hideOldPromptViewButtons() {
  const promptSections = Array.from(
    document.querySelectorAll<HTMLElement>("section.fixed, div.fixed")
  );

  for (const section of promptSections) {
    if (section.closest(".navaxi-demo-view-top-controls")) continue;

    const hasForm = Boolean(section.querySelector("form,input"));
    if (!hasForm) continue;

    const buttons = Array.from(section.querySelectorAll<HTMLElement>("button,a"));

    for (const button of buttons) {
      const label = textOf(button);

      if (
        label === "view" ||
        label === "grid" ||
        label === "basic" ||
        label.includes("basic view") ||
        label.includes("grid view") ||
        label.includes("photo grid")
      ) {
        button.classList.add("navaxi-demo-view-hide-old-view-button");
      }
    }
  }
}

function markBasicCards() {
  const articles = Array.from(document.querySelectorAll<HTMLElement>("main article"));

  for (const article of articles) {
    const text = textOf(article);
    const hasActions =
      text.includes("like") &&
      text.includes("share") &&
      text.includes("save") &&
      (text.includes("detail") || text.includes("details"));

    if (hasActions) {
      article.classList.add("navaxi-demo-basic-card");
    }
  }
}

function detectMode(): DemoMode {
  markBasicCards();

  const basicCards = document.querySelectorAll(".navaxi-demo-basic-card");
  if (basicCards.length > 0) return "basic";

  const buttons = Array.from(document.querySelectorAll("button,a")) as HTMLElement[];

  const activeBasic = buttons.find((button) => {
    if (button.closest(".navaxi-demo-view-top-controls")) return false;

    const text = textOf(button);
    const cls = String(button.getAttribute("class") || "").toLowerCase();

    return (
      text.includes("basic") &&
      (cls.includes("emerald") ||
        cls.includes("active") ||
        button.getAttribute("aria-pressed") === "true")
    );
  });

  return activeBasic ? "basic" : "grid";
}

function GridIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-4 w-4" aria-hidden="true">
      <path
        fill="currentColor"
        d="M4 4h7v7H4V4Zm9 0h7v7h-7V4ZM4 13h7v7H4v-7Zm9 0h7v7h-7v-7Z"
      />
    </svg>
  );
}

function ListIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-4 w-4" aria-hidden="true">
      <path
        fill="currentColor"
        d="M4 6.25A1.25 1.25 0 0 1 5.25 5h13.5a1.25 1.25 0 1 1 0 2.5H5.25A1.25 1.25 0 0 1 4 6.25Zm0 5.75a1.25 1.25 0 0 1 1.25-1.25h13.5a1.25 1.25 0 1 1 0 2.5H5.25A1.25 1.25 0 0 1 4 12Zm0 5.75a1.25 1.25 0 0 1 1.25-1.25h13.5a1.25 1.25 0 1 1 0 2.5H5.25A1.25 1.25 0 0 1 4 17.75Z"
      />
    </svg>
  );
}

export default function DemoViewTopViewControls() {
  const pathname = usePathname() || "/";
  const [mode, setMode] = useState<DemoMode>("grid");
  const [position, setPosition] = useState({ left: 128, top: 12 });

  const visible = useMemo(() => isDemoView(pathname), [pathname]);

  useEffect(() => {
    if (!visible) return;

    function sync() {
      hideLogoMarkNearBrand();
      hideOldPromptViewButtons();
      markBasicCards();
      setMode(detectMode());
      setPosition(findControlPosition());
    }

    sync();

    const timers = [
      window.setTimeout(sync, 150),
      window.setTimeout(sync, 600),
      window.setTimeout(sync, 1200),
    ];

    window.addEventListener("resize", sync);
    window.addEventListener("orientationchange", sync);

    return () => {
      timers.forEach((timer) => window.clearTimeout(timer));
      window.removeEventListener("resize", sync);
      window.removeEventListener("orientationchange", sync);
    };
  }, [visible]);

  if (!visible) return null;

  function switchMode(nextMode: DemoMode) {
    setMode(nextMode);
    clickExistingModeButton(nextMode);

    window.setTimeout(() => {
      hideOldPromptViewButtons();
      markBasicCards();
      setMode(detectMode());
      setPosition(findControlPosition());
    }, 180);
  }

  return (
    <div
      className="navaxi-demo-view-top-controls fixed z-[97] flex items-center overflow-hidden rounded-full border border-white/20 bg-slate-950/80 p-1 shadow-xl shadow-slate-950/30 backdrop-blur"
      style={{
        left: `${position.left}px`,
        top: `${position.top}px`,
      }}
    >
      <button
        type="button"
        onClick={() => switchMode("grid")}
        className={`grid h-8 w-8 place-items-center rounded-full transition active:scale-95 ${
          mode === "grid"
            ? "bg-emerald-300 text-slate-950"
            : "bg-transparent text-white"
        }`}
        aria-label="Photo grid view"
        title="Photo grid"
      >
        <GridIcon />
      </button>

      <button
        type="button"
        onClick={() => switchMode("basic")}
        className={`grid h-8 w-8 place-items-center rounded-full transition active:scale-95 ${
          mode === "basic"
            ? "bg-emerald-300 text-slate-950"
            : "bg-transparent text-white"
        }`}
        aria-label="Basic list view"
        title="Basic view"
      >
        <ListIcon />
      </button>
    </div>
  );
}
'@

Set-Content -Path $topControlsFile -Value $topControlsCode -Encoding UTF8
Log "REPLACED: components\DemoViewTopViewControls.tsx with responsive SVG navbar switch"

# -------------------------------------------------------------------
# 2. Basic View details/card open fix.
# Route-scoped to /demo-view.
# It repairs Basic View details/open behavior without touching shellpage.
# -------------------------------------------------------------------

$basicFixFile = Join-Path $componentsDir "DemoViewBasicDetailFix.tsx"
Backup-File $basicFixFile

$basicFixCode = @'
"use client";

import { useEffect } from "react";
import { usePathname, useRouter } from "next/navigation";

const RETURN_KEY = "navaxi.demoView.returnState.simple.v1";

function isDemoView(pathname: string) {
  return pathname === "/demo-view" || pathname.startsWith("/demo-view/");
}

function textOf(element: Element | null) {
  return element?.textContent?.trim().toLowerCase() || "";
}

function markBasicCards() {
  const articles = Array.from(document.querySelectorAll<HTMLElement>("main article"));

  articles.forEach((article) => {
    const text = textOf(article);
    const looksBasic =
      text.includes("like") &&
      text.includes("share") &&
      text.includes("save") &&
      (text.includes("detail") || text.includes("details"));

    if (looksBasic) {
      article.classList.add("navaxi-demo-basic-card");

      const img = article.querySelector("img");
      img?.classList.add("navaxi-demo-basic-image");
      img?.parentElement?.classList.add("navaxi-demo-basic-media");
    }
  });
}

function getCardIndex(card: HTMLElement | null) {
  if (!card) return 0;

  const cards = Array.from(document.querySelectorAll<HTMLElement>("main article"));
  const index = cards.indexOf(card);

  return index >= 0 ? index : 0;
}

function findPropertyHref(target: HTMLElement | null) {
  if (!target) return "/property/1";

  const link = target.closest('a[href*="/property/"]') as HTMLAnchorElement | null;
  const href = link?.getAttribute("href");
  if (href) return href;

  const card = target.closest("article") as HTMLElement | null;
  const idCarrier = target.closest("[data-property-id], [data-id], [id]") as HTMLElement | null;

  const dataId =
    idCarrier?.getAttribute("data-property-id") ||
    idCarrier?.getAttribute("data-id") ||
    card?.getAttribute("data-property-id") ||
    card?.getAttribute("data-id");

  if (dataId) return `/property/${encodeURIComponent(dataId)}`;

  const index = getCardIndex(card);

  return `/property/${index + 1}`;
}

function saveReturnState(target: HTMLElement | null) {
  try {
    const card = target?.closest("article") as HTMLElement | null;
    const mode = card?.classList.contains("navaxi-demo-basic-card") ? "basic" : "grid";

    window.sessionStorage.setItem(
      RETURN_KEY,
      JSON.stringify({
        route: "/demo-view",
        mode,
        scrollY: window.scrollY || document.documentElement.scrollTop || 0,
        savedAt: Date.now(),
      })
    );
  } catch {
    // Demo only.
  }
}

export default function DemoViewBasicDetailFix() {
  const pathname = usePathname() || "/";
  const router = useRouter();

  useEffect(() => {
    if (!isDemoView(pathname)) return;

    markBasicCards();

    const timers = [
      window.setTimeout(markBasicCards, 200),
      window.setTimeout(markBasicCards, 700),
      window.setTimeout(markBasicCards, 1300),
    ];

    function handleClick(event: MouseEvent) {
      const target = event.target as HTMLElement | null;
      if (!target) return;

      const button = target.closest("button,a") as HTMLElement | null;
      const label = textOf(button);
      const card = target.closest("article") as HTMLElement | null;

      const isAction =
        label.includes("like") ||
        label.includes("save") ||
        label.includes("share");

      if (isAction) return;

      const isDetails =
        label.includes("detail") ||
        label.includes("details") ||
        label.includes("open") ||
        label.includes("view property");

      const isBasicCardClick =
        Boolean(card?.classList.contains("navaxi-demo-basic-card")) &&
        !label.includes("workspace") &&
        !label.includes("build") &&
        !label.includes("vault");

      if (!isDetails && !isBasicCardClick) return;

      event.preventDefault();
      event.stopPropagation();

      saveReturnState(target);
      router.push(findPropertyHref(target));
    }

    document.addEventListener("click", handleClick, true);

    return () => {
      timers.forEach((timer) => window.clearTimeout(timer));
      document.removeEventListener("click", handleClick, true);
    };
  }, [pathname, router]);

  return null;
}
'@

Set-Content -Path $basicFixFile -Value $basicFixCode -Encoding UTF8
Log "CREATED/UPDATED: components\DemoViewBasicDetailFix.tsx"

# -------------------------------------------------------------------
# 3. PropertyBackToBrowseButton: ensure visible and fallback returns demo-view.
# -------------------------------------------------------------------

$backButtonFile = Join-Path $componentsDir "PropertyBackToBrowseButton.tsx"
Backup-File $backButtonFile

$backButtonCode = @'
"use client";

import { usePathname, useRouter } from "next/navigation";

function isPropertyRoute(pathname: string) {
  return pathname === "/property" || pathname.startsWith("/property/");
}

export default function PropertyBackToBrowseButton() {
  const pathname = usePathname() || "/";
  const router = useRouter();

  if (!isPropertyRoute(pathname)) return null;

  function goBack() {
    if (typeof window !== "undefined") {
      if (window.history.length > 1) {
        window.history.back();
        return;
      }

      router.push("/demo-view");
      return;
    }

    router.push("/demo-view");
  }

  return (
    <button
      type="button"
      onClick={goBack}
      className="fixed left-3 top-[4.1rem] z-[999] rounded-full border border-white/20 bg-slate-950/95 px-3 py-2 text-[11px] font-black uppercase tracking-[0.12em] text-white shadow-2xl shadow-slate-950/40 backdrop-blur active:scale-95 md:left-4 md:top-[4.4rem]"
      aria-label="Back to Listings"
    >
      ← Back to Listings
    </button>
  );
}
'@

Set-Content -Path $backButtonFile -Value $backButtonCode -Encoding UTF8
Log "CREATED/UPDATED: components\PropertyBackToBrowseButton.tsx"

# -------------------------------------------------------------------
# 4. Mount components if missing.
# -------------------------------------------------------------------

Backup-File $layoutFile

Add-LayoutComponent -LayoutFile $layoutFile -ComponentName "DemoViewTopViewControls" -ImportLine 'import DemoViewTopViewControls from "@/components/DemoViewTopViewControls";'
Add-LayoutComponent -LayoutFile $layoutFile -ComponentName "DemoViewBasicDetailFix" -ImportLine 'import DemoViewBasicDetailFix from "@/components/DemoViewBasicDetailFix";'
Add-LayoutComponent -LayoutFile $layoutFile -ComponentName "PropertyBackToBrowseButton" -ImportLine 'import PropertyBackToBrowseButton from "@/components/PropertyBackToBrowseButton";'

# -------------------------------------------------------------------
# 5. Directly clean demo-view source scroll classes again, no redesign.
# -------------------------------------------------------------------

if (Test-Path $demoViewFile) {
  Backup-File $demoViewFile
  $demoView = Get-Content -Raw -Path $demoViewFile
  $originalDemoView = $demoView

  $demoView = $demoView.Replace("overflow-y-hidden", "overflow-y-visible")
  $demoView = $demoView.Replace("overflow-y-scroll", "overflow-y-visible")
  $demoView = $demoView.Replace("overflow-y-auto", "overflow-y-visible")
  $demoView = $demoView.Replace("snap-y", "")
  $demoView = $demoView.Replace("snap-mandatory", "")
  $demoView = $demoView.Replace("snap-start", "")
  $demoView = $demoView.Replace("snap-center", "")
  $demoView = $demoView.Replace("snap-end", "")

  $demoView = [regex]::Replace($demoView, '\s+h-\[calc\([^\]]+\)\]', '')
  $demoView = [regex]::Replace($demoView, '\s+max-h-\[calc\([^\]]+\)\]', '')

  if ($demoView -ne $originalDemoView) {
    Set-Content -Path $demoViewFile -Value $demoView -Encoding UTF8
    Log "PATCHED: app\demo-view\page.tsx scroll trap classes cleaned"
  } else {
    Log "NO CHANGE: app\demo-view\page.tsx scroll class cleanup"
  }
} else {
  Log "WARNING: app\demo-view\page.tsx not found"
}

# -------------------------------------------------------------------
# 6. CSS route-scoped cleanup.
# -------------------------------------------------------------------

Backup-File $globalsFile
$globals = Get-Content -Raw -Path $globalsFile

$cssBlock = @'

/* =========================================================
   Navaxi Demo View Navbar Switch + Basic Detail Fix
   Route-scoped to /demo-view and /property. /shellpage untouched.
   ========================================================= */

body.navaxi-demo-view-route .navaxi-demo-view-hidden-logo-mark,
body.navaxi-demo-view-route .navaxi-demo-view-hide-old-view-button {
  display: none !important;
  pointer-events: none !important;
}

body.navaxi-demo-view-route .navaxi-demo-view-top-controls {
  pointer-events: auto !important;
}

body.navaxi-demo-view-route .navaxi-demo-basic-card {
  cursor: pointer;
}

body.navaxi-demo-view-route .navaxi-demo-basic-card .navaxi-demo-basic-media,
body.navaxi-demo-view-route .navaxi-demo-basic-card .navaxi-demo-basic-image {
  border-top-left-radius: 0 !important;
  border-top-right-radius: 0 !important;
}

body.navaxi-demo-view-route {
  overflow-y: auto !important;
  overflow-x: hidden !important;
  height: auto !important;
  min-height: 100vh !important;
  touch-action: pan-y !important;
}

body.navaxi-demo-view-route main {
  overflow: visible !important;
  overflow-y: visible !important;
  height: auto !important;
  max-height: none !important;
}
'@

if ($globals -notmatch "Navaxi Demo View Navbar Switch \+ Basic Detail Fix") {
  Add-Content -Path $globalsFile -Value $cssBlock -Encoding UTF8
  Log "PATCHED: app\globals.css added navbar/basic detail route CSS"
} else {
  Log "SKIPPED: globals already has navbar/basic detail route CSS"
}

Log ""
Log "SUMMARY"
Log "View switch replaced with SVG grid/list icons."
Log "View switch positions beside detected Navaxi AI brand."
Log "Small logo mark hidden where detected."
Log "Basic View details/card click routes to /property/[id]."
Log "Property detail Back to Listings button ensured."
Log "Demo-view scroll trap classes cleaned."
Log "No /shellpage edits."

Write-Host ""
Write-Host "Demo view navbar/basic final patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-navbar-basic-final.txt"
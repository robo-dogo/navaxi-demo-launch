$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "demo-browsing-continuity-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-demo-browsing-continuity-$stamp" -Force
    Log "BACKUP: $Path.bak-demo-browsing-continuity-$stamp"
  }
}

"PATCH: DEMO BROWSING CONTINUITY + SCROLL UNLOCK" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$componentsDir = Join-Path $root "components"
if (!(Test-Path $componentsDir)) {
  New-Item -ItemType Directory -Path $componentsDir | Out-Null
}

$helperFile = Join-Path $componentsDir "DemoBrowsingContinuity.tsx"
$layoutFile = Join-Path $root "app\layout.tsx"
$globalsFile = Join-Path $root "app\globals.css"

# -------------------------------------------------------------------
# 1. Create route-scoped continuity helper.
# -------------------------------------------------------------------

Backup-File $helperFile

$helperCode = @'
"use client";

import { useEffect, useMemo, useState } from "react";
import { usePathname, useRouter } from "next/navigation";

type DemoViewMode = "grid" | "basic" | "detail";

type DemoBrowseState = {
  route: "/demo-view";
  mode: DemoViewMode;
  scrollY: number;
  propertyId?: string;
  savedAt: number;
};

const STORAGE_KEY = "navaxi.demoView.returnState.v1";

function isDemoView(pathname: string) {
  return pathname === "/demo-view" || pathname.startsWith("/demo-view/");
}

function isPropertyDetail(pathname: string) {
  return pathname === "/property" || pathname.startsWith("/property/");
}

function safeReadState(): DemoBrowseState | null {
  if (typeof window === "undefined") return null;

  try {
    const raw = window.sessionStorage.getItem(STORAGE_KEY);
    if (!raw) return null;

    const parsed = JSON.parse(raw) as Partial<DemoBrowseState>;
    if (parsed.route !== "/demo-view") return null;

    return {
      route: "/demo-view",
      mode: parsed.mode === "basic" || parsed.mode === "detail" ? parsed.mode : "grid",
      scrollY: typeof parsed.scrollY === "number" ? parsed.scrollY : 0,
      propertyId: typeof parsed.propertyId === "string" ? parsed.propertyId : undefined,
      savedAt: typeof parsed.savedAt === "number" ? parsed.savedAt : Date.now(),
    };
  } catch {
    return null;
  }
}

function safeWriteState(state: DemoBrowseState) {
  try {
    window.sessionStorage.setItem(STORAGE_KEY, JSON.stringify(state));
  } catch {
    // Ignore storage failures in demo mode.
  }
}

function getText(node: Element | null) {
  return node?.textContent?.trim().toLowerCase() || "";
}

function findCurrentMode(clickedTarget?: HTMLElement | null): DemoViewMode {
  if (clickedTarget?.closest(".navaxi-demo-basic-card")) return "basic";

  const clickedText = getText(clickedTarget?.closest("button,a") || null);
  if (clickedText.includes("basic")) return "basic";
  if (clickedText.includes("detail")) return "detail";
  if (clickedText.includes("grid") || clickedText.includes("browse") || clickedText.includes("photo")) {
    return "grid";
  }

  const buttons = Array.from(document.querySelectorAll("button,a")) as HTMLElement[];

  const basicButton = buttons.find((button) => getText(button).includes("basic"));
  if (basicButton) {
    const className = String(basicButton.getAttribute("class") || "").toLowerCase();
    const ariaPressed = basicButton.getAttribute("aria-pressed");
    if (
      ariaPressed === "true" ||
      className.includes("emerald") ||
      className.includes("active") ||
      className.includes("bg-white")
    ) {
      return "basic";
    }
  }

  const visibleBasicCard = document.querySelector(".navaxi-demo-basic-card");
  if (visibleBasicCard) return "basic";

  return "grid";
}

function findPropertyId(target: HTMLElement | null) {
  if (!target) return undefined;

  const link = target.closest('a[href*="/property/"]') as HTMLAnchorElement | null;
  const href = link?.getAttribute("href") || "";
  const hrefMatch = href.match(/\/property\/([^/?#]+)/);
  if (hrefMatch?.[1]) return decodeURIComponent(hrefMatch[1]);

  const carrier = target.closest("[data-property-id], [data-id], [id]") as HTMLElement | null;
  const dataId =
    carrier?.getAttribute("data-property-id") ||
    carrier?.getAttribute("data-id") ||
    carrier?.id;

  return dataId || undefined;
}

function storeCurrentDemoViewState(target?: HTMLElement | null) {
  if (typeof window === "undefined") return;

  safeWriteState({
    route: "/demo-view",
    mode: findCurrentMode(target),
    scrollY: window.scrollY || document.documentElement.scrollTop || 0,
    propertyId: findPropertyId(target),
    savedAt: Date.now(),
  });
}

function clickModeButton(mode: DemoViewMode) {
  if (mode === "detail") return;

  const buttons = Array.from(document.querySelectorAll("button,a")) as HTMLElement[];
  const wanted = buttons.find((button) => {
    const text = getText(button);
    return mode === "basic"
      ? text === "basic" || text.includes("basic")
      : text === "grid" || text.includes("grid") || text.includes("photo");
  });

  wanted?.click();
}

function restoreDemoViewState() {
  const state = safeReadState();
  if (!state) return;

  const ageMs = Date.now() - state.savedAt;
  if (ageMs > 1000 * 60 * 60 * 6) return;

  window.setTimeout(() => {
    clickModeButton(state.mode);

    window.setTimeout(() => {
      window.scrollTo({
        top: state.scrollY,
        behavior: "auto",
      });
    }, 120);
  }, 120);
}

function forceNormalScroll() {
  const html = document.documentElement;
  const body = document.body;

  const previous = {
    htmlOverflow: html.style.overflow,
    htmlOverflowY: html.style.overflowY,
    htmlHeight: html.style.height,
    bodyOverflow: body.style.overflow,
    bodyOverflowY: body.style.overflowY,
    bodyHeight: body.style.height,
    bodyPosition: body.style.position,
  };

  html.style.overflow = "auto";
  html.style.overflowY = "auto";
  html.style.height = "auto";
  body.style.overflow = "auto";
  body.style.overflowY = "auto";
  body.style.height = "auto";

  if (body.style.position === "fixed") {
    body.style.position = "";
  }

  return () => {
    html.style.overflow = previous.htmlOverflow;
    html.style.overflowY = previous.htmlOverflowY;
    html.style.height = previous.htmlHeight;
    body.style.overflow = previous.bodyOverflow;
    body.style.overflowY = previous.bodyOverflowY;
    body.style.height = previous.bodyHeight;
    body.style.position = previous.bodyPosition;
  };
}

export default function DemoBrowsingContinuity() {
  const pathname = usePathname() || "/";
  const router = useRouter();
  const [state, setState] = useState<DemoBrowseState | null>(null);

  const onDemoView = useMemo(() => isDemoView(pathname), [pathname]);
  const onPropertyDetail = useMemo(() => isPropertyDetail(pathname), [pathname]);

  useEffect(() => {
    if (!onDemoView && !onPropertyDetail) return;

    document.body.classList.toggle("navaxi-demo-normal-scroll", true);
    const restoreScrollStyles = forceNormalScroll();

    return () => {
      restoreScrollStyles();
      document.body.classList.remove("navaxi-demo-normal-scroll");
    };
  }, [onDemoView, onPropertyDetail]);

  useEffect(() => {
    if (!onDemoView) return;

    restoreDemoViewState();

    function handleClick(event: MouseEvent) {
      const target = event.target as HTMLElement | null;
      if (!target) return;

      const link = target.closest('a[href*="/property/"]');
      const clickable = target.closest("button,a") as HTMLElement | null;
      const text = getText(clickable);

      const looksLikePropertyCard =
        Boolean(target.closest("article")) &&
        !text.includes("like") &&
        !text.includes("save") &&
        !text.includes("share") &&
        !text.includes("build") &&
        !text.includes("workspace");

      const opensDetail =
        Boolean(link) ||
        text.includes("detail") ||
        text.includes("details") ||
        looksLikePropertyCard;

      if (opensDetail) {
        storeCurrentDemoViewState(target);
      }
    }

    window.addEventListener("scroll", () => storeCurrentDemoViewState(null), { passive: true });
    document.addEventListener("click", handleClick, true);

    return () => {
      document.removeEventListener("click", handleClick, true);
    };
  }, [onDemoView]);

  useEffect(() => {
    if (!onPropertyDetail) return;
    setState(safeReadState());
  }, [onPropertyDetail, pathname]);

  if (!onPropertyDetail || !state) return null;

  return (
    <button
      type="button"
      onClick={() => router.push("/demo-view")}
      className="fixed left-3 top-[4.15rem] z-[95] rounded-2xl border border-white/20 bg-slate-950/90 px-3 py-2 text-[11px] font-black uppercase tracking-[0.12em] text-white shadow-2xl shadow-slate-950/30 backdrop-blur active:scale-95 md:left-4 md:top-[4.4rem]"
    >
      Back to {state.mode === "basic" ? "Basic View" : "Demo View"}
    </button>
  );
}
'@

Set-Content -Path $helperFile -Value $helperCode -Encoding UTF8
Log "CREATED/UPDATED: components\DemoBrowsingContinuity.tsx"

# -------------------------------------------------------------------
# 2. Mount helper globally; it only acts on /demo-view and /property/*
# -------------------------------------------------------------------

if (!(Test-Path $layoutFile)) {
  throw "Missing app\layout.tsx"
}

Backup-File $layoutFile
$layout = Get-Content -Raw -Path $layoutFile

if ($layout -notmatch "DemoBrowsingContinuity") {
  $importLine = 'import DemoBrowsingContinuity from "@/components/DemoBrowsingContinuity";'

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

    $lines = @($before + $importLine + $after)
    $layout = $lines -join "`r`n"
  } else {
    $layout = $importLine + "`r`n" + $layout
  }

  $bodyOpenPattern = '(<body\b[^>]*>)'
  if ($layout -match $bodyOpenPattern) {
    $layout = [regex]::Replace(
      $layout,
      $bodyOpenPattern,
      "`$1`r`n        <DemoBrowsingContinuity />",
      1
    )
  } else {
    throw "Could not find <body> opening tag in app\layout.tsx"
  }

  Set-Content -Path $layoutFile -Value $layout -Encoding UTF8
  Log "PATCHED: app\layout.tsx mounted DemoBrowsingContinuity"
} else {
  Log "SKIPPED: DemoBrowsingContinuity already mounted"
}

# -------------------------------------------------------------------
# 3. CSS scroll unlock safety, route-scoped via body class.
# -------------------------------------------------------------------

if (!(Test-Path $globalsFile)) {
  throw "Missing app\globals.css"
}

Backup-File $globalsFile
$globals = Get-Content -Raw -Path $globalsFile

$cssBlock = @'

/* =========================================================
   Navaxi Demo Browsing Continuity
   Fixes scroll freeze on /demo-view and /property detail
   without changing shellpage or global layout.
   ========================================================= */
body.navaxi-demo-normal-scroll {
  overflow-y: auto !important;
  overflow-x: hidden;
  height: auto !important;
  min-height: 100vh;
  position: static !important;
  touch-action: pan-y;
  overscroll-behavior-y: auto;
}

body.navaxi-demo-normal-scroll main {
  overflow: visible;
}
'@

if ($globals -notmatch "Navaxi Demo Browsing Continuity") {
  Add-Content -Path $globalsFile -Value $cssBlock -Encoding UTF8
  Log "PATCHED: app\globals.css added demo browsing continuity CSS"
} else {
  Log "SKIPPED: globals already has demo browsing continuity CSS"
}

Log ""
Log "SUMMARY"
Log "Added DemoBrowsingContinuity helper."
Log "Stores /demo-view mode + scroll before opening property detail."
Log "Restores mode + scroll when returning to /demo-view."
Log "Adds Back to Demo View button on /property/*."
Log "Unlocks scroll only on /demo-view and /property/*."
Log "No shellpage styling touched."

Write-Host ""
Write-Host "Demo browsing continuity patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-continuity.txt"
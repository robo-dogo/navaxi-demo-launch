$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "demo-view-back-scroll-final-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-demo-view-back-scroll-final-$stamp" -Force
    Log "BACKUP: $Path.bak-demo-view-back-scroll-final-$stamp"
  }
}

"PATCH: DEMO VIEW BACK + SCROLL FINAL" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$continuityFile = Join-Path $root "components\DemoBrowsingContinuity.tsx"
$layoutFile = Join-Path $root "app\layout.tsx"
$globalsFile = Join-Path $root "app\globals.css"

# -------------------------------------------------------------------
# 1. Replace DemoBrowsingContinuity with light no-scroll-lock version.
# -------------------------------------------------------------------

Backup-File $continuityFile

$continuityCode = @'
"use client";

import { useEffect, useState } from "react";
import { usePathname, useRouter } from "next/navigation";

type DemoViewMode = "grid" | "basic" | "detail";

type DemoBrowseState = {
  route: "/demo-view";
  mode: DemoViewMode;
  scrollY: number;
  propertyId?: string;
  savedAt: number;
};

const STORAGE_KEY = "navaxi.demoView.returnState.v2";

function isDemoView(pathname: string) {
  return pathname === "/demo-view" || pathname.startsWith("/demo-view/");
}

function isPropertyDetail(pathname: string) {
  return pathname === "/property" || pathname.startsWith("/property/");
}

function readState(): DemoBrowseState | null {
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

function writeState(state: DemoBrowseState) {
  try {
    window.sessionStorage.setItem(STORAGE_KEY, JSON.stringify(state));
  } catch {
    // Ignore demo storage failure.
  }
}

function textOf(element: Element | null) {
  return element?.textContent?.trim().toLowerCase() || "";
}

function detectModeFromPage(target?: HTMLElement | null): DemoViewMode {
  if (target?.closest(".navaxi-demo-basic-card")) return "basic";

  const pageText = document.body.textContent?.toLowerCase() || "";
  const basicCards = document.querySelectorAll(".navaxi-demo-basic-card");

  if (basicCards.length > 0) return "basic";

  const buttons = Array.from(document.querySelectorAll("button,a")) as HTMLElement[];

  const activeBasic = buttons.find((button) => {
    const text = textOf(button);
    const klass = String(button.getAttribute("class") || "").toLowerCase();
    return text.includes("basic") && (
      klass.includes("emerald") ||
      klass.includes("active") ||
      button.getAttribute("aria-pressed") === "true"
    );
  });

  if (activeBasic) return "basic";

  if (pageText.includes("basic view")) return "basic";

  return "grid";
}

function findPropertyId(target: HTMLElement | null) {
  if (!target) return undefined;

  const link = target.closest('a[href*="/property/"]') as HTMLAnchorElement | null;
  const href = link?.getAttribute("href") || "";
  const hrefMatch = href.match(/\/property\/([^/?#]+)/);

  if (hrefMatch?.[1]) return decodeURIComponent(hrefMatch[1]);

  const carrier = target.closest("[data-property-id], [data-id], [id]") as HTMLElement | null;
  return (
    carrier?.getAttribute("data-property-id") ||
    carrier?.getAttribute("data-id") ||
    carrier?.id ||
    undefined
  );
}

function storeState(target?: HTMLElement | null) {
  writeState({
    route: "/demo-view",
    mode: detectModeFromPage(target ?? null),
    scrollY: window.scrollY || document.documentElement.scrollTop || 0,
    propertyId: findPropertyId(target ?? null),
    savedAt: Date.now(),
  });
}

function clickMode(mode: DemoViewMode) {
  if (mode === "detail") return;

  const buttons = Array.from(document.querySelectorAll("button,a")) as HTMLElement[];

  const button = buttons.find((candidate) => {
    const text = textOf(candidate);
    if (mode === "basic") return text === "basic" || text.includes("basic");
    return text === "grid" || text.includes("grid") || text.includes("photo");
  });

  button?.click();
}

function restoreState() {
  const state = readState();
  if (!state) return;

  const age = Date.now() - state.savedAt;
  if (age > 1000 * 60 * 60 * 8) return;

  window.setTimeout(() => {
    clickMode(state.mode);

    window.setTimeout(() => {
      window.scrollTo({
        top: state.scrollY,
        behavior: "auto",
      });
    }, 180);
  }, 180);
}

export default function DemoBrowsingContinuity() {
  const pathname = usePathname() || "/";
  const router = useRouter();
  const [returnState, setReturnState] = useState<DemoBrowseState | null>(null);

  useEffect(() => {
    if (!isDemoView(pathname)) return;

    document.body.classList.add("navaxi-demo-view-free-scroll-page");

    restoreState();

    function handleClick(event: MouseEvent) {
      const target = event.target as HTMLElement | null;
      if (!target) return;

      const clickable = target.closest("button,a") as HTMLElement | null;
      const clickableText = textOf(clickable);

      const link = target.closest('a[href*="/property/"]');
      const insideArticle = Boolean(target.closest("article"));

      const actionButton =
        clickableText.includes("like") ||
        clickableText.includes("save") ||
        clickableText.includes("share") ||
        clickableText.includes("workspace") ||
        clickableText.includes("build") ||
        clickableText.includes("vault") ||
        clickableText.includes("listing");

      const opensProperty =
        Boolean(link) ||
        clickableText.includes("detail") ||
        clickableText.includes("details") ||
        (insideArticle && !actionButton);

      if (opensProperty) {
        storeState(target);
      }
    }

    document.addEventListener("click", handleClick, true);

    return () => {
      document.body.classList.remove("navaxi-demo-view-free-scroll-page");
      document.removeEventListener("click", handleClick, true);
    };
  }, [pathname]);

  useEffect(() => {
    if (!isPropertyDetail(pathname)) return;

    document.body.classList.add("navaxi-property-detail-free-scroll-page");
    setReturnState(readState());

    return () => {
      document.body.classList.remove("navaxi-property-detail-free-scroll-page");
    };
  }, [pathname]);

  if (!isPropertyDetail(pathname) || !returnState) return null;

  return (
    <button
      type="button"
      onClick={() => router.push("/demo-view")}
      className="fixed left-3 top-[4.1rem] z-[95] rounded-full border border-white/20 bg-slate-950/90 px-3 py-2 text-[11px] font-black uppercase tracking-[0.12em] text-white shadow-2xl shadow-slate-950/30 backdrop-blur active:scale-95 md:left-4 md:top-[4.4rem]"
      aria-label="Back to Browse"
    >
      ← Back to {returnState.mode === "basic" ? "Basic View" : "Browse"}
    </button>
  );
}
'@

Set-Content -Path $continuityFile -Value $continuityCode -Encoding UTF8
Log "REPLACED: components\DemoBrowsingContinuity.tsx with light continuity helper"

# -------------------------------------------------------------------
# 2. Ensure helper is mounted in layout.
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

  $layout = [regex]::Replace(
    $layout,
    '(<body\b[^>]*>)',
    "`$1`r`n        <DemoBrowsingContinuity />",
    1
  )

  Set-Content -Path $layoutFile -Value $layout -Encoding UTF8
  Log "PATCHED: mounted DemoBrowsingContinuity in layout"
} else {
  Log "OK: DemoBrowsingContinuity already mounted in layout"
}

# -------------------------------------------------------------------
# 3. Add route-scoped CSS to remove copied shell internal scroll locks.
# No original /shellpage impact.
# -------------------------------------------------------------------

if (!(Test-Path $globalsFile)) {
  throw "Missing app\globals.css"
}

Backup-File $globalsFile
$globals = Get-Content -Raw -Path $globalsFile

$cssBlock = @'

/* =========================================================
   Navaxi Demo View Final Free Scroll
   Applies only when DemoBrowsingContinuity marks /demo-view
   or /property detail. Removes copied shell scroll locks without
   touching original /shellpage.
   ========================================================= */

body.navaxi-demo-view-free-scroll-page,
body.navaxi-property-detail-free-scroll-page {
  overflow-y: auto !important;
  overflow-x: hidden !important;
  height: auto !important;
  min-height: 100vh !important;
  position: static !important;
  touch-action: pan-y !important;
  overscroll-behavior-y: auto !important;
}

body.navaxi-demo-view-free-scroll-page main,
body.navaxi-property-detail-free-scroll-page main {
  overflow: visible !important;
  overflow-y: visible !important;
  height: auto !important;
  min-height: 100vh !important;
  max-height: none !important;
  scroll-snap-type: none !important;
}

/* Kill internal copied shell scroll traps only in demo-view/property-detail route state. */
body.navaxi-demo-view-free-scroll-page main :where(
  .overflow-hidden,
  .overflow-y-hidden,
  .overflow-y-auto,
  .overflow-y-scroll,
  .snap-y,
  .snap-mandatory,
  .snap-start,
  .snap-center,
  .snap-end,
  .h-screen,
  .h-dvh,
  .max-h-screen,
  .max-h-dvh
),
body.navaxi-property-detail-free-scroll-page main :where(
  .overflow-hidden,
  .overflow-y-hidden,
  .overflow-y-auto,
  .overflow-y-scroll,
  .snap-y,
  .snap-mandatory,
  .snap-start,
  .snap-center,
  .snap-end,
  .h-screen,
  .h-dvh,
  .max-h-screen,
  .max-h-dvh
) {
  overflow: visible !important;
  overflow-y: visible !important;
  height: auto !important;
  max-height: none !important;
  scroll-snap-type: none !important;
  scroll-snap-align: none !important;
}

/* Also catch arbitrary Tailwind calc height classes from copied shell. */
body.navaxi-demo-view-free-scroll-page main [class*="h-[calc"],
body.navaxi-demo-view-free-scroll-page main [class*="max-h-[calc"],
body.navaxi-property-detail-free-scroll-page main [class*="h-[calc"],
body.navaxi-property-detail-free-scroll-page main [class*="max-h-[calc"] {
  height: auto !important;
  max-height: none !important;
  overflow: visible !important;
  overflow-y: visible !important;
}
'@

if ($globals -notmatch "Navaxi Demo View Final Free Scroll") {
  Add-Content -Path $globalsFile -Value $cssBlock -Encoding UTF8
  Log "PATCHED: app\globals.css added final demo-view free scroll CSS"
} else {
  Log "SKIPPED: final demo-view free scroll CSS already exists"
}

Log ""
Log "SUMMARY"
Log "Back button: ← Back to Browse/Basic View added on property detail."
Log "Return state: stores mode + scroll before opening property detail."
Log "Scroll lock: disabled only for /demo-view and property detail route state."
Log "No original /shellpage edits."

Write-Host ""
Write-Host "Final demo-view scroll/back patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-final-scroll-back.txt"
$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "single-working-internal-back-button-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-single-working-back-$stamp" -Force
    Log "BACKUP: $Path.bak-single-working-back-$stamp"
  }
}

"PATCH: SINGLE WORKING INTERNAL BACK BUTTON" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$componentsDir = Join-Path $root "components"
$layoutFile = Join-Path $root "app\layout.tsx"
$globalsFile = Join-Path $root "app\globals.css"

if (!(Test-Path $layoutFile)) {
  throw "Missing app\layout.tsx"
}

if (!(Test-Path $globalsFile)) {
  throw "Missing app\globals.css"
}

# -------------------------------------------------------------------
# 1. Remove/inert older duplicate internal back button component.
# -------------------------------------------------------------------

$oldInternalButton = Join-Path $componentsDir "DemoViewInternalBackButton.tsx"

if (Test-Path $oldInternalButton) {
  Backup-File $oldInternalButton

  @'
"use client";

export default function DemoViewInternalBackButton() {
  return null;
}
'@ | Set-Content -Path $oldInternalButton -Encoding UTF8

  Log "PATCHED: DemoViewInternalBackButton made inert"
}

# Remove old component import/mount from layout if present.
Backup-File $layoutFile
$layout = Get-Content -Raw -Path $layoutFile
$originalLayout = $layout

$layout = [regex]::Replace(
  $layout,
  'import\s+DemoViewInternalBackButton\s+from\s+["'']@/components/DemoViewInternalBackButton["''];\s*',
  ''
)

$layout = [regex]::Replace(
  $layout,
  '\s*<DemoViewInternalBackButton\s*/>',
  ''
)

if ($layout -ne $originalLayout) {
  Set-Content -Path $layoutFile -Value $layout -Encoding UTF8
  Log "PATCHED: removed DemoViewInternalBackButton import/mount from layout"
} else {
  Log "OK: no DemoViewInternalBackButton mount found in layout"
}

# -------------------------------------------------------------------
# 2. Replace the newer overlay with a single, simple, safer button.
# -------------------------------------------------------------------

$overlayFile = Join-Path $componentsDir "DemoViewInternalBackOverlay.tsx"
Backup-File $overlayFile

$overlayCode = @'
"use client";

import { useEffect, useState } from "react";
import { usePathname } from "next/navigation";

const RETURN_KEY = "navaxi.demoView.internalReturn.force.v1";

type ReturnState = {
  mode: "grid" | "basic";
  scrollY: number;
  savedAt: number;
};

function isDemoView(pathname: string) {
  return pathname === "/demo-view" || pathname.startsWith("/demo-view/");
}

function textOf(element: Element | null) {
  return element?.textContent?.trim().toLowerCase() || "";
}

function readReturnState(): ReturnState {
  try {
    const raw = window.sessionStorage.getItem(RETURN_KEY);

    if (!raw) {
      return {
        mode: "grid",
        scrollY: 0,
        savedAt: Date.now(),
      };
    }

    const parsed = JSON.parse(raw) as Partial<ReturnState>;

    return {
      mode: parsed.mode === "basic" ? "basic" : "grid",
      scrollY: typeof parsed.scrollY === "number" ? parsed.scrollY : 0,
      savedAt: typeof parsed.savedAt === "number" ? parsed.savedAt : Date.now(),
    };
  } catch {
    return {
      mode: "grid",
      scrollY: 0,
      savedAt: Date.now(),
    };
  }
}

function saveReturnState(target: HTMLElement | null) {
  try {
    const isBasic =
      Boolean(target?.closest(".navaxi-demo-basic-card")) ||
      Boolean(document.querySelector(".navaxi-demo-basic-card"));

    window.sessionStorage.setItem(
      RETURN_KEY,
      JSON.stringify({
        mode: isBasic ? "basic" : "grid",
        scrollY: window.scrollY || document.documentElement.scrollTop || 0,
        savedAt: Date.now(),
      } satisfies ReturnState)
    );
  } catch {
    // Demo only.
  }
}

function isInternalDetailVisible() {
  if (!isDemoView(window.location.pathname)) return false;

  const bodyText = document.body.textContent?.toLowerCase() || "";

  const hasDetailLanguage =
    bodyText.includes("description") &&
    bodyText.includes("details") &&
    (bodyText.includes("contact owner") ||
      bodyText.includes("report listing") ||
      bodyText.includes("ai property intelligence"));

  const hasHeroImage = Boolean(document.querySelector("section.relative img"));

  const gridLikeImages = document.querySelectorAll("main article img").length;
  const hasMapOrReport = bodyText.includes("view in map") || bodyText.includes("report listing");

  return hasHeroImage && hasDetailLanguage && hasMapOrReport && gridLikeImages <= 1;
}

function clickTargetMode(mode: "grid" | "basic") {
  const selector =
    mode === "basic"
      ? ".navaxi-demo-view-five-slot-navbar button[aria-label='List view']"
      : ".navaxi-demo-view-five-slot-navbar button[aria-label='Grid view']";

  const navButton = document.querySelector(selector) as HTMLButtonElement | null;

  if (navButton) {
    navButton.click();
    return true;
  }

  const fallback = Array.from(document.querySelectorAll("button,a")).find((item) => {
    const text = textOf(item);

    if (mode === "basic") return text.includes("basic");
    return text.includes("grid") || text.includes("browse") || text.includes("photo");
  }) as HTMLElement | undefined;

  if (fallback) {
    fallback.click();
    return true;
  }

  return false;
}

function removeOldDuplicateButtons() {
  document.querySelectorAll(".navaxi-demo-internal-back-slot").forEach((node) => node.remove());

  document
    .querySelectorAll(".navaxi-demo-internal-back-button")
    .forEach((node) => node.remove());
}

export default function DemoViewInternalBackOverlay() {
  const pathname = usePathname() || "/";
  const [visible, setVisible] = useState(false);
  const [label, setLabel] = useState("Back to Listings");

  useEffect(() => {
    if (!isDemoView(pathname)) {
      setVisible(false);
      return;
    }

    function sync() {
      removeOldDuplicateButtons();

      const active = isInternalDetailVisible();
      setVisible(active);

      const state = readReturnState();
      setLabel(state.mode === "basic" ? "Back to Basic View" : "Back to Listings");
    }

    function handleClickCapture(event: MouseEvent) {
      const target = event.target as HTMLElement | null;
      if (!target) return;

      const clickable = target.closest("button,a") as HTMLElement | null;
      const clickText = textOf(clickable);
      const article = target.closest("article");

      const ignored =
        clickText.includes("like") ||
        clickText.includes("save") ||
        clickText.includes("share") ||
        clickText.includes("contact") ||
        clickText.includes("report") ||
        clickText.includes("map") ||
        clickText.includes("use ai") ||
        clickText.includes("back");

      const opensDetail =
        clickText.includes("detail") ||
        clickText.includes("details") ||
        clickText.includes("open") ||
        Boolean(article);

      if (opensDetail && !ignored) {
        saveReturnState(target);

        window.setTimeout(sync, 120);
        window.setTimeout(sync, 350);
      }
    }

    sync();

    const timers = [
      window.setTimeout(sync, 250),
      window.setTimeout(sync, 800),
      window.setTimeout(sync, 1500),
    ];

    document.addEventListener("click", handleClickCapture, true);

    return () => {
      timers.forEach((timer) => window.clearTimeout(timer));
      document.removeEventListener("click", handleClickCapture, true);
      removeOldDuplicateButtons();
      setVisible(false);
    };
  }, [pathname]);

  function goBack() {
    const state = readReturnState();

    const switched = clickTargetMode(state.mode);

    window.setTimeout(() => {
      removeOldDuplicateButtons();
      setVisible(false);

      window.scrollTo({
        top: state.scrollY,
        behavior: "auto",
      });

      if (!switched && window.location.pathname === "/demo-view") {
        window.location.hash = "";
      }
    }, 220);
  }

  if (!visible) return null;

  return (
    <button
      type="button"
      onClick={goBack}
      className="navaxi-demo-internal-back-overlay fixed left-3 top-[4.15rem] z-[2147483647] inline-flex items-center justify-center rounded-full border border-white/25 bg-slate-950 px-3 py-2 text-[11px] font-black uppercase tracking-[0.12em] text-white shadow-2xl shadow-slate-950/60 backdrop-blur active:scale-95 md:left-4 md:top-[4.45rem]"
      aria-label={label}
    >
      ← {label}
    </button>
  );
}
'@

Set-Content -Path $overlayFile -Value $overlayCode -Encoding UTF8
Log "REPLACED: DemoViewInternalBackOverlay with single simple working version"

# -------------------------------------------------------------------
# 3. Force overlay import/mount exactly once.
# -------------------------------------------------------------------

Backup-File $layoutFile
$layout = Get-Content -Raw -Path $layoutFile

$layout = [regex]::Replace(
  $layout,
  'import\s+DemoViewInternalBackOverlay\s+from\s+["'']@/components/DemoViewInternalBackOverlay["''];\s*',
  ''
)

$layout = [regex]::Replace(
  $layout,
  '\s*<DemoViewInternalBackOverlay\s*/>',
  ''
)

$importLine = 'import DemoViewInternalBackOverlay from "@/components/DemoViewInternalBackOverlay";'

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
  "`$1`r`n        <DemoViewInternalBackOverlay />",
  1
)

Set-Content -Path $layoutFile -Value $layout -Encoding UTF8
Log "FORCED: DemoViewInternalBackOverlay mounted exactly once"

# -------------------------------------------------------------------
# 4. CSS: hide old duplicate button classes, keep overlay visible.
# -------------------------------------------------------------------

Backup-File $globalsFile
$globals = Get-Content -Raw -Path $globalsFile

$cssBlock = @'

/* =========================================================
   Navaxi Single Internal Back Button
   Hide obsolete duplicate injected button. Keep one React overlay.
   ========================================================= */
.navaxi-demo-internal-back-slot,
.navaxi-demo-internal-back-button {
  display: none !important;
  pointer-events: none !important;
}

.navaxi-demo-internal-back-overlay {
  display: inline-flex !important;
  visibility: visible !important;
  opacity: 1 !important;
  pointer-events: auto !important;
  position: fixed !important;
  z-index: 2147483647 !important;
}
'@

if ($globals -notmatch "Navaxi Single Internal Back Button") {
  Add-Content -Path $globalsFile -Value $cssBlock -Encoding UTF8
  Log "PATCHED: added single internal back button CSS"
} else {
  Log "SKIPPED: single internal back button CSS already exists"
}

Log ""
Log "SUMMARY"
Log "Old duplicate DemoViewInternalBackButton made inert and removed from layout."
Log "Old injected button classes hidden."
Log "One React overlay remains."
Log "Overlay wiring clicks existing five-slot Grid/List navbar buttons."
Log "Then restores scroll position."
Log "No property route reliance."

Write-Host ""
Write-Host "Single working internal back button patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-single-back-button.txt"
$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "force-demo-view-internal-back-overlay-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-force-internal-back-overlay-$stamp" -Force
    Log "BACKUP: $Path.bak-force-internal-back-overlay-$stamp"
  }
}

"FORCE DEMO VIEW INTERNAL BACK OVERLAY" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$componentsDir = Join-Path $root "components"
if (!(Test-Path $componentsDir)) {
  New-Item -ItemType Directory -Path $componentsDir | Out-Null
}

$componentFile = Join-Path $componentsDir "DemoViewInternalBackOverlay.tsx"
$layoutFile = Join-Path $root "app\layout.tsx"
$globalsFile = Join-Path $root "app\globals.css"

if (!(Test-Path $layoutFile)) {
  throw "Missing app\layout.tsx"
}

if (!(Test-Path $globalsFile)) {
  throw "Missing app\globals.css"
}

# -------------------------------------------------------------------
# 1. Create live overlay component.
# It does not inject DOM once. It renders a React fixed button whenever
# /demo-view internal detail is detected.
# -------------------------------------------------------------------

Backup-File $componentFile

$componentCode = @'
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

function detectModeFromClick(target: HTMLElement | null): "grid" | "basic" {
  if (target?.closest(".navaxi-demo-basic-card")) return "basic";

  const basicCards = document.querySelectorAll(".navaxi-demo-basic-card");
  if (basicCards.length > 0) return "basic";

  const basicNavButton = document.querySelector(
    ".navaxi-demo-view-five-slot-navbar button[aria-label='List view']"
  ) as HTMLElement | null;

  if (basicNavButton) {
    const cls = String(basicNavButton.getAttribute("class") || "").toLowerCase();
    if (cls.includes("emerald")) return "basic";
  }

  return "grid";
}

function saveReturnState(target: HTMLElement | null) {
  try {
    const state: ReturnState = {
      mode: detectModeFromClick(target),
      scrollY: window.scrollY || document.documentElement.scrollTop || 0,
      savedAt: Date.now(),
    };

    window.sessionStorage.setItem(RETURN_KEY, JSON.stringify(state));
  } catch {
    // Demo only.
  }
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

function clickNavbarMode(mode: "grid" | "basic") {
  const selector =
    mode === "basic"
      ? ".navaxi-demo-view-five-slot-navbar button[aria-label='List view']"
      : ".navaxi-demo-view-five-slot-navbar button[aria-label='Grid view']";

  const button = document.querySelector(selector) as HTMLButtonElement | null;

  if (button) {
    button.click();
    return true;
  }

  const fallback = Array.from(document.querySelectorAll("button,a")).find((item) => {
    const text = textOf(item);

    if (mode === "basic") return text.includes("basic");
    return text.includes("grid") || text.includes("browse") || text.includes("photo");
  }) as HTMLElement | undefined;

  fallback?.click();

  return Boolean(fallback);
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

  const hasHeroImage =
    Boolean(document.querySelector("section.relative img")) ||
    Boolean(document.querySelector("section img[alt]"));

  // Avoid showing button on ordinary grid/basic list screens.
  const hasManyCards = document.querySelectorAll("main article").length > 1;
  const hasDetailSections =
    document.querySelectorAll("section").length >= 2 &&
    bodyText.includes("view in map");

  return hasHeroImage && hasDetailLanguage && (hasDetailSections || !hasManyCards);
}

function goBackToListings() {
  const state = readReturnState();

  clickNavbarMode(state.mode);

  window.setTimeout(() => {
    window.scrollTo({
      top: state.scrollY,
      behavior: "auto",
    });
  }, 220);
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

    function syncVisible() {
      const active = isInternalDetailVisible();
      setVisible(active);

      const state = readReturnState();
      setLabel(state.mode === "basic" ? "Back to Basic View" : "Back to Listings");
    }

    function handleClickCapture(event: MouseEvent) {
      const target = event.target as HTMLElement | null;
      if (!target) return;

      const clickable = target.closest("button,a") as HTMLElement | null;
      const labelText = textOf(clickable);
      const article = target.closest("article");

      const isIgnoreAction =
        labelText.includes("like") ||
        labelText.includes("save") ||
        labelText.includes("share") ||
        labelText.includes("contact") ||
        labelText.includes("report") ||
        labelText.includes("map") ||
        labelText.includes("use ai") ||
        labelText.includes("back");

      const mayOpenDetail =
        labelText.includes("detail") ||
        labelText.includes("details") ||
        labelText.includes("open") ||
        Boolean(article);

      if (mayOpenDetail && !isIgnoreAction) {
        saveReturnState(target);

        window.setTimeout(syncVisible, 120);
        window.setTimeout(syncVisible, 350);
        window.setTimeout(syncVisible, 800);
      }
    }

    syncVisible();

    const interval = window.setInterval(syncVisible, 400);

    document.addEventListener("click", handleClickCapture, true);

    return () => {
      window.clearInterval(interval);
      document.removeEventListener("click", handleClickCapture, true);
      setVisible(false);
    };
  }, [pathname]);

  if (!visible) return null;

  return (
    <button
      type="button"
      onClick={goBackToListings}
      className="navaxi-demo-internal-back-overlay fixed left-3 top-[4.15rem] z-[2147483647] inline-flex items-center justify-center rounded-full border border-white/25 bg-slate-950 px-3 py-2 text-[11px] font-black uppercase tracking-[0.12em] text-white shadow-2xl shadow-slate-950/60 backdrop-blur active:scale-95 md:left-4 md:top-[4.45rem]"
      aria-label={label}
    >
      ← {label}
    </button>
  );
}
'@

Set-Content -Path $componentFile -Value $componentCode -Encoding UTF8
Log "CREATED/UPDATED: components\DemoViewInternalBackOverlay.tsx"

# -------------------------------------------------------------------
# 2. Force import and mount in app/layout.tsx.
# Remove existing mount/import first, then add fresh.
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
Log "FORCED: imported and mounted DemoViewInternalBackOverlay in app\layout.tsx"

# -------------------------------------------------------------------
# 3. CSS force visibility.
# -------------------------------------------------------------------

Backup-File $globalsFile
$globals = Get-Content -Raw -Path $globalsFile

$cssBlock = @'

/* =========================================================
   Navaxi Demo View Internal Back Overlay
   Live React overlay for /demo-view internal detail panels.
   ========================================================= */
.navaxi-demo-internal-back-overlay {
  display: inline-flex !important;
  visibility: visible !important;
  opacity: 1 !important;
  pointer-events: auto !important;
  position: fixed !important;
  z-index: 2147483647 !important;
}
'@

if ($globals -notmatch "Navaxi Demo View Internal Back Overlay") {
  Add-Content -Path $globalsFile -Value $cssBlock -Encoding UTF8
  Log "PATCHED: added internal back overlay CSS"
} else {
  Log "SKIPPED: internal back overlay CSS already exists"
}

Log ""
Log "SUMMARY"
Log "Created live React overlay for /demo-view internal detail."
Log "Force-mounted it in layout by removing/readding import + JSX."
Log "Detects internal detail repeatedly, not only once."
Log "Stores grid/basic + scroll before detail opens."
Log "Back button returns to stored grid/basic + scroll."
Log "No property route reliance."

Write-Host ""
Write-Host "Force demo-view internal back overlay patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-internal-back-overlay.txt"
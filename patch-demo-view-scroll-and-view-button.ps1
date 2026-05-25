$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "demo-view-scroll-and-view-button-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-demo-view-scroll-view-$stamp" -Force
    Log "BACKUP: $Path.bak-demo-view-scroll-view-$stamp"
  }
}

"PATCH: DEMO VIEW SCROLL + VIEW BUTTON FIX" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$mountFile = Join-Path $root "components\ExistingPromptbarDemoMount.tsx"
$componentsDir = Join-Path $root "components"
$layoutFile = Join-Path $root "app\layout.tsx"
$globalsFile = Join-Path $root "app\globals.css"

if (!(Test-Path $componentsDir)) {
  New-Item -ItemType Directory -Path $componentsDir | Out-Null
}

# -------------------------------------------------------------------
# 1. Remove /demo-view from ExistingPromptbarDemoMount.
# Reason: copied shellpage already has its own promptbar/view controls.
# The extra global promptbar/capture guard can block the View button.
# -------------------------------------------------------------------

if (Test-Path $mountFile) {
  Backup-File $mountFile
  $content = Get-Content -Raw -Path $mountFile
  $original = $content

  $content = $content.Replace('  "/demo-view",', '')
  $content = $content.Replace('  `"/demo-view`",', '')
  $content = $content.Replace('"/demo-view",', '')

  if ($content -ne $original) {
    Set-Content -Path $mountFile -Value $content -Encoding UTF8
    Log "PATCHED: Removed /demo-view from ExistingPromptbarDemoMount allowlist"
  } else {
    Log "NO CHANGE: /demo-view was not found in ExistingPromptbarDemoMount"
  }
} else {
  Log "WARNING: ExistingPromptbarDemoMount.tsx not found"
}

# -------------------------------------------------------------------
# 2. Create DemoViewScrollRescue.
# This does not use MutationObserver loops.
# It scans actual overflowing containers on /demo-view and makes them scrollable.
# -------------------------------------------------------------------

$rescueFile = Join-Path $componentsDir "DemoViewScrollRescue.tsx"
Backup-File $rescueFile

$rescueCode = @'
"use client";

import { useEffect } from "react";
import { usePathname } from "next/navigation";

function isDemoView(pathname: string) {
  return pathname === "/demo-view" || pathname.startsWith("/demo-view/");
}

function classText(element: Element) {
  const raw = element.getAttribute("class") || "";
  return String(raw);
}

function looksLikePromptOrNav(element: Element) {
  const text = element.textContent?.toLowerCase() || "";
  const cls = classText(element).toLowerCase();

  return (
    cls.includes("navbar") ||
    cls.includes("prompt") ||
    cls.includes("composer") ||
    text.includes("search listings") ||
    text.includes("choose city")
  );
}

function rescueScrolling() {
  const html = document.documentElement;
  const body = document.body;

  html.style.overflowY = "auto";
  html.style.overflowX = "hidden";
  html.style.height = "auto";
  html.style.touchAction = "pan-y";

  body.style.overflowY = "auto";
  body.style.overflowX = "hidden";
  body.style.height = "auto";
  body.style.minHeight = "100vh";
  body.style.touchAction = "pan-y";

  document.body.classList.add("navaxi-demo-view-scroll-rescued");

  const candidates = Array.from(
    document.querySelectorAll<HTMLElement>(
      "main, main section, main div, main article"
    )
  );

  for (const element of candidates) {
    if (looksLikePromptOrNav(element)) continue;

    const cls = classText(element);
    const hasScrollLockClass =
      cls.includes("overflow-hidden") ||
      cls.includes("overflow-y-hidden") ||
      cls.includes("overflow-y-auto") ||
      cls.includes("overflow-y-scroll") ||
      cls.includes("snap-y") ||
      cls.includes("snap-mandatory") ||
      cls.includes("h-screen") ||
      cls.includes("h-dvh") ||
      cls.includes("max-h-screen") ||
      cls.includes("max-h-dvh") ||
      cls.includes("h-[calc") ||
      cls.includes("max-h-[calc");

    const actuallyOverflows = element.scrollHeight > element.clientHeight + 16;

    if (hasScrollLockClass || actuallyOverflows) {
      element.style.overflowY = "auto";
      element.style.overflowX = "hidden";
      element.style.WebkitOverflowScrolling = "touch";
      element.style.touchAction = "pan-y";
      element.style.scrollSnapType = "none";
      element.style.overscrollBehaviorY = "contain";

      if (element.clientHeight < 120 && element.scrollHeight > 300) {
        element.style.minHeight = "70vh";
      }

      if (cls.includes("max-h-") || cls.includes("max-h-[calc")) {
        element.style.maxHeight = "none";
      }
    }
  }
}

export default function DemoViewScrollRescue() {
  const pathname = usePathname() || "/";

  useEffect(() => {
    if (!isDemoView(pathname)) return;

    let raf = 0;

    function run() {
      rescueScrolling();
    }

    run();
    raf = window.requestAnimationFrame(run);

    const timers = [
      window.setTimeout(run, 250),
      window.setTimeout(run, 750),
      window.setTimeout(run, 1500),
    ];

    window.addEventListener("resize", run);
    window.addEventListener("orientationchange", run);

    return () => {
      if (raf) window.cancelAnimationFrame(raf);
      timers.forEach((timer) => window.clearTimeout(timer));
      window.removeEventListener("resize", run);
      window.removeEventListener("orientationchange", run);
      document.body.classList.remove("navaxi-demo-view-scroll-rescued");
    };
  }, [pathname]);

  return null;
}
'@

Set-Content -Path $rescueFile -Value $rescueCode -Encoding UTF8
Log "CREATED/UPDATED: components\DemoViewScrollRescue.tsx"

# -------------------------------------------------------------------
# 3. Mount DemoViewScrollRescue.
# -------------------------------------------------------------------

if (!(Test-Path $layoutFile)) {
  throw "Missing app\layout.tsx"
}

Backup-File $layoutFile
$layout = Get-Content -Raw -Path $layoutFile

if ($layout -notmatch "DemoViewScrollRescue") {
  $importLine = 'import DemoViewScrollRescue from "@/components/DemoViewScrollRescue";'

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
    "`$1`r`n        <DemoViewScrollRescue />",
    1
  )

  Set-Content -Path $layoutFile -Value $layout -Encoding UTF8
  Log "PATCHED: Mounted DemoViewScrollRescue in app/layout.tsx"
} else {
  Log "SKIPPED: DemoViewScrollRescue already mounted"
}

# -------------------------------------------------------------------
# 4. Add route-scoped CSS that hides only the extra global promptbar
# if it somehow still appears on demo-view.
# -------------------------------------------------------------------

if (!(Test-Path $globalsFile)) {
  throw "Missing app\globals.css"
}

Backup-File $globalsFile
$globals = Get-Content -Raw -Path $globalsFile

$cssBlock = @'

/* =========================================================
   Navaxi Demo View Scroll Rescue + Promptbar De-Dupe
   /demo-view uses copied shellpage promptbar, not global mount.
   ========================================================= */
body.navaxi-demo-view-route .navaxi-existing-promptbar-demo-mount {
  display: none !important;
  pointer-events: none !important;
}

body.navaxi-demo-view-scroll-rescued {
  overflow-y: auto !important;
  overflow-x: hidden !important;
  height: auto !important;
  min-height: 100vh !important;
  touch-action: pan-y !important;
}

body.navaxi-demo-view-scroll-rescued main {
  touch-action: pan-y !important;
  overscroll-behavior-y: auto !important;
}
'@

if ($globals -notmatch "Navaxi Demo View Scroll Rescue") {
  Add-Content -Path $globalsFile -Value $cssBlock -Encoding UTF8
  Log "PATCHED: Added demo-view scroll rescue CSS"
} else {
  Log "SKIPPED: demo-view scroll rescue CSS already exists"
}

Log ""
Log "SUMMARY"
Log "Removed /demo-view from global ExistingPromptbarDemoMount."
Log "Created /demo-view-only scroll rescue helper."
Log "Mounted DemoViewScrollRescue."
Log "Added CSS to hide extra global promptbar on /demo-view if still present."
Log "Original /shellpage not touched."

Write-Host ""
Write-Host "Demo-view scroll/view-button fix complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-scroll-view-button.txt"
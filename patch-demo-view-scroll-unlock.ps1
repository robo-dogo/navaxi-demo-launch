$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "demo-view-scroll-unlock-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-demo-view-scroll-unlock-$stamp" -Force
    Log "BACKUP: $Path.bak-demo-view-scroll-unlock-$stamp"
  }
}

"PATCH: DEMO VIEW SCROLL UNLOCK" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$componentsDir = Join-Path $root "components"
if (!(Test-Path $componentsDir)) {
  New-Item -ItemType Directory -Path $componentsDir | Out-Null
}

$helperFile = Join-Path $componentsDir "DemoViewScrollUnlock.tsx"
$layoutFile = Join-Path $root "app\layout.tsx"
$globalsFile = Join-Path $root "app\globals.css"

# -------------------------------------------------------------------
# 1. Route-scoped scroll unlock helper.
# Acts ONLY on /demo-view.
# It forces html/body back to normal page scrolling.
# -------------------------------------------------------------------

Backup-File $helperFile

$helperCode = @'
"use client";

import { useEffect } from "react";
import { usePathname } from "next/navigation";

function isDemoView(pathname: string) {
  return pathname === "/demo-view" || pathname.startsWith("/demo-view/");
}

function unlockPageScroll() {
  const html = document.documentElement;
  const body = document.body;

  html.classList.add("navaxi-demo-view-html-scroll-unlocked");
  body.classList.add("navaxi-demo-view-scroll-unlocked");

  html.style.overflow = "auto";
  html.style.overflowY = "auto";
  html.style.height = "auto";
  html.style.minHeight = "100%";

  body.style.overflow = "auto";
  body.style.overflowY = "auto";
  body.style.height = "auto";
  body.style.minHeight = "100vh";
  body.style.position = "static";
  body.style.touchAction = "pan-y";

  if (body.style.top) body.style.top = "";
  if (body.style.left) body.style.left = "";
  if (body.style.right) body.style.right = "";
  if (body.style.bottom) body.style.bottom = "";
}

export default function DemoViewScrollUnlock() {
  const pathname = usePathname() || "/";

  useEffect(() => {
    if (!isDemoView(pathname)) return;

    const html = document.documentElement;
    const body = document.body;

    const previous = {
      htmlClass: html.className,
      bodyClass: body.className,
      htmlOverflow: html.style.overflow,
      htmlOverflowY: html.style.overflowY,
      htmlHeight: html.style.height,
      htmlMinHeight: html.style.minHeight,
      bodyOverflow: body.style.overflow,
      bodyOverflowY: body.style.overflowY,
      bodyHeight: body.style.height,
      bodyMinHeight: body.style.minHeight,
      bodyPosition: body.style.position,
      bodyTouchAction: body.style.touchAction,
      bodyTop: body.style.top,
      bodyLeft: body.style.left,
      bodyRight: body.style.right,
      bodyBottom: body.style.bottom,
    };

    unlockPageScroll();

    const interval = window.setInterval(() => {
      unlockPageScroll();
    }, 250);

    const observer = new MutationObserver(() => {
      unlockPageScroll();
    });

    observer.observe(html, {
      attributes: true,
      attributeFilter: ["style", "class"],
    });

    observer.observe(body, {
      attributes: true,
      attributeFilter: ["style", "class"],
    });

    return () => {
      window.clearInterval(interval);
      observer.disconnect();

      html.className = previous.htmlClass;
      body.className = previous.bodyClass;

      html.style.overflow = previous.htmlOverflow;
      html.style.overflowY = previous.htmlOverflowY;
      html.style.height = previous.htmlHeight;
      html.style.minHeight = previous.htmlMinHeight;

      body.style.overflow = previous.bodyOverflow;
      body.style.overflowY = previous.bodyOverflowY;
      body.style.height = previous.bodyHeight;
      body.style.minHeight = previous.bodyMinHeight;
      body.style.position = previous.bodyPosition;
      body.style.touchAction = previous.bodyTouchAction;
      body.style.top = previous.bodyTop;
      body.style.left = previous.bodyLeft;
      body.style.right = previous.bodyRight;
      body.style.bottom = previous.bodyBottom;
    };
  }, [pathname]);

  return null;
}
'@

Set-Content -Path $helperFile -Value $helperCode -Encoding UTF8
Log "CREATED/UPDATED: components\DemoViewScrollUnlock.tsx"

# -------------------------------------------------------------------
# 2. Mount helper in layout.
# It only acts on /demo-view.
# -------------------------------------------------------------------

if (!(Test-Path $layoutFile)) {
  throw "Missing app\layout.tsx"
}

Backup-File $layoutFile
$layout = Get-Content -Raw -Path $layoutFile

if ($layout -notmatch "DemoViewScrollUnlock") {
  $importLine = 'import DemoViewScrollUnlock from "@/components/DemoViewScrollUnlock";'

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
      "`$1`r`n        <DemoViewScrollUnlock />",
      1
    )
  } else {
    throw "Could not find <body> opening tag in app\layout.tsx"
  }

  Set-Content -Path $layoutFile -Value $layout -Encoding UTF8
  Log "PATCHED: app\layout.tsx mounted DemoViewScrollUnlock"
} else {
  Log "SKIPPED: DemoViewScrollUnlock already mounted"
}

# -------------------------------------------------------------------
# 3. Route-scoped CSS scroll unlock.
# Only /demo-view gets this class from the helper.
# This neutralizes copied shell internal scroll/snap containers.
# -------------------------------------------------------------------

if (!(Test-Path $globalsFile)) {
  throw "Missing app\globals.css"
}

Backup-File $globalsFile
$globals = Get-Content -Raw -Path $globalsFile

$cssBlock = @'

/* =========================================================
   Navaxi Demo View Free Scroll
   Route-scoped emergency unlock for /demo-view only.
   Purpose: copied shellpage visuals remain, but normal website
   scrolling is restored because chatbot/shell panel scrolling
   is disabled for the demo.
   ========================================================= */

html.navaxi-demo-view-html-scroll-unlocked,
body.navaxi-demo-view-scroll-unlocked {
  overflow-y: auto !important;
  overflow-x: hidden !important;
  height: auto !important;
  min-height: 100% !important;
  position: static !important;
  touch-action: pan-y !important;
  overscroll-behavior-y: auto !important;
}

body.navaxi-demo-view-scroll-unlocked {
  min-height: 100vh !important;
}

/* Disable shell-style scroll trapping on the demo-view page only. */
body.navaxi-demo-view-scroll-unlocked main,
body.navaxi-demo-view-scroll-unlocked main > section,
body.navaxi-demo-view-scroll-unlocked main > div {
  overflow: visible !important;
  overflow-y: visible !important;
  max-height: none !important;
  height: auto !important;
  scroll-snap-type: none !important;
}

/* Neutralize copied inner feed scroll containers without changing image/card visuals globally. */
body.navaxi-demo-view-scroll-unlocked main :where(
  [class*="overflow-y-auto"],
  [class*="overflow-y-scroll"],
  [class*="snap-y"],
  [class*="snap-mandatory"],
  [class*="h-screen"],
  [class*="h-dvh"],
  [class*="max-h-screen"],
  [class*="max-h-dvh"],
  [class*="h-[calc"],
  [class*="max-h-[calc"]
) {
  overflow-y: visible !important;
  max-height: none !important;
  height: auto !important;
  scroll-snap-type: none !important;
}

/* Keep browser-native page scrolling smooth and free. */
body.navaxi-demo-view-scroll-unlocked main :where(
  [class*="snap-start"],
  [class*="snap-center"],
  [class*="snap-end"]
) {
  scroll-snap-align: none !important;
}
'@

if ($globals -notmatch "Navaxi Demo View Free Scroll") {
  Add-Content -Path $globalsFile -Value $cssBlock -Encoding UTF8
  Log "PATCHED: app\globals.css added demo-view free scroll CSS"
} else {
  Log "SKIPPED: globals already has demo-view free scroll CSS"
}

Log ""
Log "SUMMARY"
Log "Added DemoViewScrollUnlock helper."
Log "Mounted helper globally, but it only acts on /demo-view."
Log "Forces html/body normal scroll on /demo-view."
Log "Neutralizes copied shell overflow/snap containers on /demo-view only."
Log "Does not touch /shellpage."
Log "Does not change chatbot code."

Write-Host ""
Write-Host "Demo View scroll unlock patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-scroll-unlock.txt"
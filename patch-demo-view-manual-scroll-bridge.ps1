$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "demo-view-manual-scroll-bridge-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-demo-view-manual-scroll-bridge-$stamp" -Force
    Log "BACKUP: $Path.bak-demo-view-manual-scroll-bridge-$stamp"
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

"PATCH: DEMO VIEW MANUAL SCROLL BRIDGE" | Out-File $report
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
# 1. Create manual scroll bridge.
# It acts only on /demo-view.
# It forces wheel/touch gestures to scroll the page even if copied
# shell overlays try to trap them.
# -------------------------------------------------------------------

$bridgeFile = Join-Path $componentsDir "DemoViewManualScrollBridge.tsx"
Backup-File $bridgeFile

$bridgeCode = @'
"use client";

import { useEffect, useRef } from "react";
import { usePathname } from "next/navigation";

function isDemoView(pathname: string) {
  return pathname === "/demo-view" || pathname.startsWith("/demo-view/");
}

function isInteractiveTarget(target: EventTarget | null) {
  const element = target as HTMLElement | null;
  if (!element) return false;

  return Boolean(
    element.closest(
      [
        "input",
        "textarea",
        "select",
        "[contenteditable='true']",
        ".navaxi-demo-view-five-slot-navbar",
        ".navaxi-demo-view-local-promptbar",
        ".navaxi-demo-view-city-control",
        ".navaxi-demo-city-dropdown",
        ".navaxi-demo-view-top-controls",
      ].join(",")
    )
  );
}

function forceBodyScrollable() {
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
  body.style.position = "static";
  body.style.touchAction = "pan-y";

  document.body.classList.add("navaxi-demo-view-manual-scroll-active");
}

export default function DemoViewManualScrollBridge() {
  const pathname = usePathname() || "/";
  const touchYRef = useRef<number | null>(null);

  useEffect(() => {
    if (!isDemoView(pathname)) return;

    forceBodyScrollable();

    function onWheel(event: WheelEvent) {
      if (!isDemoView(window.location.pathname)) return;
      if (isInteractiveTarget(event.target)) return;

      const delta = event.deltaY || 0;
      if (Math.abs(delta) < 1) return;

      event.preventDefault();
      event.stopPropagation();

      window.scrollBy({
        top: delta,
        left: 0,
        behavior: "auto",
      });
    }

    function onTouchStart(event: TouchEvent) {
      if (!isDemoView(window.location.pathname)) return;
      if (isInteractiveTarget(event.target)) {
        touchYRef.current = null;
        return;
      }

      touchYRef.current = event.touches[0]?.clientY ?? null;
    }

    function onTouchMove(event: TouchEvent) {
      if (!isDemoView(window.location.pathname)) return;
      if (isInteractiveTarget(event.target)) return;

      const previousY = touchYRef.current;
      const currentY = event.touches[0]?.clientY ?? null;

      if (previousY === null || currentY === null) {
        touchYRef.current = currentY;
        return;
      }

      const delta = previousY - currentY;

      if (Math.abs(delta) < 2) return;

      event.preventDefault();
      event.stopPropagation();

      window.scrollBy({
        top: delta,
        left: 0,
        behavior: "auto",
      });

      touchYRef.current = currentY;
    }

    function onTouchEnd() {
      touchYRef.current = null;
    }

    function onKeyDown(event: KeyboardEvent) {
      if (!isDemoView(window.location.pathname)) return;
      if (isInteractiveTarget(event.target)) return;

      const keyScroll: Record<string, number> = {
        ArrowDown: 80,
        ArrowUp: -80,
        PageDown: window.innerHeight * 0.85,
        PageUp: -window.innerHeight * 0.85,
        Space: window.innerHeight * 0.75,
      };

      const delta = keyScroll[event.code] ?? keyScroll[event.key];

      if (!delta) return;

      event.preventDefault();

      window.scrollBy({
        top: delta,
        left: 0,
        behavior: "auto",
      });
    }

    window.addEventListener("wheel", onWheel, {
      capture: true,
      passive: false,
    });

    window.addEventListener("touchstart", onTouchStart, {
      capture: true,
      passive: true,
    });

    window.addEventListener("touchmove", onTouchMove, {
      capture: true,
      passive: false,
    });

    window.addEventListener("touchend", onTouchEnd, {
      capture: true,
      passive: true,
    });

    window.addEventListener("keydown", onKeyDown, {
      capture: true,
    });

    const timers = [
      window.setTimeout(forceBodyScrollable, 100),
      window.setTimeout(forceBodyScrollable, 500),
      window.setTimeout(forceBodyScrollable, 1200),
    ];

    return () => {
      window.removeEventListener("wheel", onWheel, true);
      window.removeEventListener("touchstart", onTouchStart, true);
      window.removeEventListener("touchmove", onTouchMove, true);
      window.removeEventListener("touchend", onTouchEnd, true);
      window.removeEventListener("keydown", onKeyDown, true);

      timers.forEach((timer) => window.clearTimeout(timer));

      document.body.classList.remove("navaxi-demo-view-manual-scroll-active");
      touchYRef.current = null;
    };
  }, [pathname]);

  return null;
}
'@

Set-Content -Path $bridgeFile -Value $bridgeCode -Encoding UTF8
Log "CREATED/UPDATED: components\DemoViewManualScrollBridge.tsx"

# -------------------------------------------------------------------
# 2. Mount bridge.
# -------------------------------------------------------------------

Backup-File $layoutFile
Add-LayoutComponent -LayoutFile $layoutFile -ComponentName "DemoViewManualScrollBridge" -ImportLine 'import DemoViewManualScrollBridge from "@/components/DemoViewManualScrollBridge";'

# -------------------------------------------------------------------
# 3. CSS marker only.
# -------------------------------------------------------------------

Backup-File $globalsFile
$globals = Get-Content -Raw -Path $globalsFile

$cssBlock = @'

/* =========================================================
   Navaxi Demo View Manual Scroll Bridge
   Route-scoped helper forces wheel/touch/key scrolling on /demo-view
   when copied shell overlays intercept normal scroll.
   ========================================================= */

body.navaxi-demo-view-manual-scroll-active {
  overflow-y: auto !important;
  overflow-x: hidden !important;
  height: auto !important;
  min-height: 100vh !important;
  position: static !important;
  touch-action: pan-y !important;
}

body.navaxi-demo-view-manual-scroll-active main {
  touch-action: pan-y !important;
}
'@

if ($globals -notmatch "Navaxi Demo View Manual Scroll Bridge") {
  Add-Content -Path $globalsFile -Value $cssBlock -Encoding UTF8
  Log "PATCHED: app\globals.css added manual scroll bridge marker CSS"
} else {
  Log "SKIPPED: manual scroll bridge CSS already exists"
}

Log ""
Log "SUMMARY"
Log "Added /demo-view-only manual wheel/touch/key scroll bridge."
Log "Keeps navbar, city dropdown, promptbar inputs interactive."
Log "Does not touch /shellpage."
Log "This addresses the exact symptom: scrollbar works, center wheel/touch does not."

Write-Host ""
Write-Host "Manual scroll bridge patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-manual-scroll-bridge.txt"
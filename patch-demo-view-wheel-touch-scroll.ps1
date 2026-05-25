$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "demo-view-wheel-touch-scroll-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-demo-view-wheel-touch-scroll-$stamp" -Force
    Log "BACKUP: $Path.bak-demo-view-wheel-touch-scroll-$stamp"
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

"PATCH: DEMO VIEW WHEEL + TOUCH SCROLL" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$componentsDir = Join-Path $root "components"
if (!(Test-Path $componentsDir)) {
  New-Item -ItemType Directory -Path $componentsDir | Out-Null
}

$demoViewFile = Join-Path $root "app\demo-view\page.tsx"
$layoutFile = Join-Path $root "app\layout.tsx"
$globalsFile = Join-Path $root "app\globals.css"

if (!(Test-Path $layoutFile)) {
  throw "Missing app\layout.tsx"
}

if (!(Test-Path $globalsFile)) {
  throw "Missing app\globals.css"
}

# -------------------------------------------------------------------
# 1. Source cleanup in app/demo-view/page.tsx only.
# Remove obvious copied scroll blocking handlers if present.
# -------------------------------------------------------------------

if (Test-Path $demoViewFile) {
  Backup-File $demoViewFile
  $content = Get-Content -Raw -Path $demoViewFile
  $original = $content

  # Remove common scroll/touch preventer props from copied shell source.
  $content = [regex]::Replace($content, '\s+onWheel=\{\([^}]*preventDefault\(\)[^}]*\}', '')
  $content = [regex]::Replace($content, '\s+onTouchMove=\{\([^}]*preventDefault\(\)[^}]*\}', '')
  $content = [regex]::Replace($content, '\s+onScroll=\{\([^}]*preventDefault\(\)[^}]*\}', '')

  # Clean hard scroll-lock classes in copied demo-view source.
  $content = $content.Replace("touch-none", "touch-pan-y")
  $content = $content.Replace("overscroll-none", "overscroll-auto")
  $content = $content.Replace("overflow-hidden", "overflow-visible")
  $content = $content.Replace("overflow-y-hidden", "overflow-y-visible")

  if ($content -ne $original) {
    Set-Content -Path $demoViewFile -Value $content -Encoding UTF8
    Log "PATCHED: app\demo-view\page.tsx scroll blockers/classes cleaned"
  } else {
    Log "NO CHANGE: app\demo-view\page.tsx source cleanup"
  }
} else {
  Log "WARNING: app\demo-view\page.tsx not found"
}

# -------------------------------------------------------------------
# 2. Route-scoped helper: disables large invisible fixed overlays
# that intercept mouse/touch over the content area.
# -------------------------------------------------------------------

$helperFile = Join-Path $componentsDir "DemoViewWheelTouchScrollFix.tsx"
Backup-File $helperFile

$helperCode = @'
"use client";

import { useEffect } from "react";
import { usePathname } from "next/navigation";

function isDemoView(pathname: string) {
  return pathname === "/demo-view" || pathname.startsWith("/demo-view/");
}

function isAllowedInteractiveShell(element: HTMLElement) {
  return Boolean(
    element.closest(".navaxi-demo-view-five-slot-navbar") ||
      element.closest(".navaxi-demo-view-local-promptbar") ||
      element.closest(".navaxi-demo-view-top-controls") ||
      element.closest(".navaxi-demo-view-city-control") ||
      element.closest(".navaxi-demo-city-dropdown") ||
      element.closest("[data-allow-demo-pointer]")
  );
}

function isLargeOverlay(element: HTMLElement) {
  const rect = element.getBoundingClientRect();
  const area = rect.width * rect.height;
  const viewportArea = window.innerWidth * window.innerHeight;

  const className = String(element.getAttribute("class") || "").toLowerCase();
  const isFixedOrAbsolute =
    className.includes("fixed") ||
    className.includes("absolute") ||
    getComputedStyle(element).position === "fixed" ||
    getComputedStyle(element).position === "absolute";

  const coversScreen =
    rect.width > window.innerWidth * 0.72 &&
    rect.height > window.innerHeight * 0.45;

  return isFixedOrAbsolute && coversScreen && area > viewportArea * 0.28;
}

function unlockPageBasics() {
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
  body.style.position = "static";

  document.body.classList.add("navaxi-demo-view-wheel-touch-fixed");
}

function disableBlockingOverlays() {
  unlockPageBasics();

  const candidates = Array.from(
    document.querySelectorAll<HTMLElement>(
      "body > div, body > section, main > div, main > section, .fixed, .absolute, [class*='fixed'], [class*='absolute'], [class*='inset-0']"
    )
  );

  for (const element of candidates) {
    if (isAllowedInteractiveShell(element)) continue;

    const className = String(element.getAttribute("class") || "").toLowerCase();
    const text = element.textContent?.trim().toLowerCase() || "";

    const looksLikeContent =
      Boolean(element.querySelector("img")) ||
      Boolean(element.querySelector("article")) ||
      text.includes("navaxi ai") ||
      text.includes("like") ||
      text.includes("share") ||
      text.includes("save");

    const looksLikeOverlay =
      isLargeOverlay(element) ||
      className.includes("inset-0") ||
      className.includes("backdrop") ||
      className.includes("chat") ||
      className.includes("assistant") ||
      className.includes("modal") ||
      className.includes("drawer") ||
      className.includes("panel");

    if (looksLikeOverlay && !looksLikeContent) {
      element.setAttribute("data-demo-scroll-disabled-overlay", "true");
      element.style.pointerEvents = "none";
      element.style.touchAction = "pan-y";
    }
  }

  const main = document.querySelector("main") as HTMLElement | null;
  if (main) {
    main.style.touchAction = "pan-y";
    main.style.overflowY = "visible";
    main.style.overscrollBehaviorY = "auto";
  }
}

export default function DemoViewWheelTouchScrollFix() {
  const pathname = usePathname() || "/";

  useEffect(() => {
    if (!isDemoView(pathname)) return;

    disableBlockingOverlays();

    const timers = [
      window.setTimeout(disableBlockingOverlays, 100),
      window.setTimeout(disableBlockingOverlays, 400),
      window.setTimeout(disableBlockingOverlays, 1000),
      window.setTimeout(disableBlockingOverlays, 1800),
    ];

    window.addEventListener("resize", disableBlockingOverlays);
    window.addEventListener("orientationchange", disableBlockingOverlays);

    return () => {
      timers.forEach((timer) => window.clearTimeout(timer));
      window.removeEventListener("resize", disableBlockingOverlays);
      window.removeEventListener("orientationchange", disableBlockingOverlays);

      document.body.classList.remove("navaxi-demo-view-wheel-touch-fixed");

      document
        .querySelectorAll<HTMLElement>("[data-demo-scroll-disabled-overlay='true']")
        .forEach((element) => {
          element.style.pointerEvents = "";
          element.style.touchAction = "";
          element.removeAttribute("data-demo-scroll-disabled-overlay");
        });
    };
  }, [pathname]);

  return null;
}
'@

Set-Content -Path $helperFile -Value $helperCode -Encoding UTF8
Log "CREATED/UPDATED: components\DemoViewWheelTouchScrollFix.tsx"

# -------------------------------------------------------------------
# 3. Mount helper.
# -------------------------------------------------------------------

Backup-File $layoutFile
Add-LayoutComponent -LayoutFile $layoutFile -ComponentName "DemoViewWheelTouchScrollFix" -ImportLine 'import DemoViewWheelTouchScrollFix from "@/components/DemoViewWheelTouchScrollFix";'

# -------------------------------------------------------------------
# 4. CSS: /demo-view scroll and pointer pass-through safety.
# -------------------------------------------------------------------

Backup-File $globalsFile
$globals = Get-Content -Raw -Path $globalsFile

$cssBlock = @'

/* =========================================================
   Navaxi Demo View Wheel/Touch Scroll Fix
   Route-scoped. Lets mouse wheel and mobile touch pass through
   copied shell overlays while preserving visible controls.
   ========================================================= */

html:has(body.navaxi-demo-view-wheel-touch-fixed),
body.navaxi-demo-view-wheel-touch-fixed {
  overflow-y: auto !important;
  overflow-x: hidden !important;
  height: auto !important;
  min-height: 100vh !important;
  position: static !important;
  touch-action: pan-y !important;
  overscroll-behavior-y: auto !important;
}

body.navaxi-demo-view-wheel-touch-fixed main {
  overflow: visible !important;
  overflow-y: visible !important;
  height: auto !important;
  max-height: none !important;
  touch-action: pan-y !important;
  overscroll-behavior-y: auto !important;
}

body.navaxi-demo-view-wheel-touch-fixed [data-demo-scroll-disabled-overlay="true"] {
  pointer-events: none !important;
  touch-action: pan-y !important;
}

/* Keep actual demo controls clickable. */
body.navaxi-demo-view-wheel-touch-fixed .navaxi-demo-view-five-slot-navbar,
body.navaxi-demo-view-wheel-touch-fixed .navaxi-demo-view-five-slot-navbar *,
body.navaxi-demo-view-wheel-touch-fixed .navaxi-demo-view-local-promptbar,
body.navaxi-demo-view-wheel-touch-fixed .navaxi-demo-view-local-promptbar *,
body.navaxi-demo-view-wheel-touch-fixed .navaxi-demo-view-city-control,
body.navaxi-demo-view-wheel-touch-fixed .navaxi-demo-view-city-control *,
body.navaxi-demo-view-wheel-touch-fixed .navaxi-demo-city-dropdown,
body.navaxi-demo-view-wheel-touch-fixed .navaxi-demo-city-dropdown * {
  pointer-events: auto !important;
}
'@

if ($globals -notmatch "Navaxi Demo View Wheel/Touch Scroll Fix") {
  Add-Content -Path $globalsFile -Value $cssBlock -Encoding UTF8
  Log "PATCHED: app\globals.css added wheel/touch scroll fix CSS"
} else {
  Log "SKIPPED: wheel/touch scroll fix CSS already exists"
}

Log ""
Log "SUMMARY"
Log "Cleaned demo-view source scroll blocking props/classes."
Log "Added route-scoped wheel/touch scroll fix helper."
Log "Disables pointer events on large invisible overlays only."
Log "Keeps navbar/promptbar/city controls clickable."
Log "No /shellpage edits."

Write-Host ""
Write-Host "Demo-view wheel/touch scroll patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-wheel-touch-scroll.txt"
$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "final-demo-scroll-back-hard-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-final-demo-scroll-back-hard-$stamp" -Force
    Log "BACKUP: $Path.bak-final-demo-scroll-back-hard-$stamp"
  }
}

"FINAL HARD PATCH: DEMO-VIEW SCROLL + PROPERTY BACK" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$demoViewFile = Join-Path $root "app\demo-view\page.tsx"
$layoutFile = Join-Path $root "app\layout.tsx"
$globalsFile = Join-Path $root "app\globals.css"
$componentsDir = Join-Path $root "components"

if (!(Test-Path $componentsDir)) {
  New-Item -ItemType Directory -Path $componentsDir | Out-Null
}

# -------------------------------------------------------------------
# 1. Directly remove copied shell scroll locks from app/demo-view/page.tsx.
# This is source-level, not helper guessing.
# -------------------------------------------------------------------

if (!(Test-Path $demoViewFile)) {
  throw "Missing app\demo-view\page.tsx"
}

Backup-File $demoViewFile
$content = Get-Content -Raw -Path $demoViewFile
$original = $content

# Replace lock/trap Tailwind classes with normal-flow equivalents.
$literalReplacements = @{
  "overflow-hidden" = "overflow-visible"
  "overflow-y-hidden" = "overflow-y-visible"
  "overflow-y-auto" = "overflow-y-visible"
  "overflow-y-scroll" = "overflow-y-visible"
  "snap-y" = ""
  "snap-mandatory" = ""
  "snap-start" = ""
  "snap-center" = ""
  "snap-end" = ""
  "h-screen" = "min-h-screen"
  "h-dvh" = "min-h-screen"
  "max-h-screen" = ""
  "max-h-dvh" = ""
}

foreach ($key in $literalReplacements.Keys) {
  if ($content.Contains($key)) {
    $content = $content.Replace($key, $literalReplacements[$key])
    Log "REPLACED in demo-view: $key -> $($literalReplacements[$key])"
  }
}

# Remove arbitrary fixed calc heights in copied shell classes.
$content = [regex]::Replace($content, '\s+h-\[calc\([^\]]+\)\]', '')
$content = [regex]::Replace($content, '\s+max-h-\[calc\([^\]]+\)\]', '')
$content = [regex]::Replace($content, '\s+min-h-\[calc\([^\]]+\)\]', '')

# Ensure top-level page can breathe.
$content = $content.Replace(
  'className="navaxi-demo-view-shell-copy"',
  'className="navaxi-demo-view-shell-copy navaxi-demo-view-free-page"'
)

# If wrapper marker was not inserted earlier, add a harmless marker class to first main.
if ($content -notmatch "navaxi-demo-view-free-page") {
  $content = [regex]::Replace(
    $content,
    '<main\s+className="',
    '<main className="navaxi-demo-view-free-page ',
    1
  )
}

if ($content -ne $original) {
  Set-Content -Path $demoViewFile -Value $content -Encoding UTF8
  Log "PATCHED: app\demo-view\page.tsx scroll lock classes removed directly"
} else {
  Log "NO CHANGE: app\demo-view\page.tsx"
}

# -------------------------------------------------------------------
# 2. Create simple universal property back button.
# Uses browser history first. This is the most reliable way to return
# to exact previous scroll position/view.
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
    if (typeof window !== "undefined" && window.history.length > 1) {
      window.history.back();
      return;
    }

    router.push("/demo-view");
  }

  return (
    <button
      type="button"
      onClick={goBack}
      className="fixed left-3 top-[4.1rem] z-[999] rounded-full border border-white/20 bg-slate-950/95 px-3 py-2 text-[11px] font-black uppercase tracking-[0.12em] text-white shadow-2xl shadow-slate-950/40 backdrop-blur active:scale-95 md:left-4 md:top-[4.4rem]"
      aria-label="Back to Browse"
    >
      ← Back
    </button>
  );
}
'@

Set-Content -Path $backButtonFile -Value $backButtonCode -Encoding UTF8
Log "CREATED/UPDATED: components\PropertyBackToBrowseButton.tsx"

# -------------------------------------------------------------------
# 3. Mount PropertyBackToBrowseButton in layout.
# It only renders on /property/*.
# -------------------------------------------------------------------

if (!(Test-Path $layoutFile)) {
  throw "Missing app\layout.tsx"
}

Backup-File $layoutFile
$layout = Get-Content -Raw -Path $layoutFile

if ($layout -notmatch "PropertyBackToBrowseButton") {
  $importLine = 'import PropertyBackToBrowseButton from "@/components/PropertyBackToBrowseButton";'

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
    "`$1`r`n        <PropertyBackToBrowseButton />",
    1
  )

  Set-Content -Path $layoutFile -Value $layout -Encoding UTF8
  Log "PATCHED: app\layout.tsx mounted PropertyBackToBrowseButton"
} else {
  Log "SKIPPED: PropertyBackToBrowseButton already mounted"
}

# -------------------------------------------------------------------
# 4. Add strong CSS for /demo-view normal scrolling.
# This is route-scoped to body.navaxi-demo-view-route, which already exists.
# -------------------------------------------------------------------

if (!(Test-Path $globalsFile)) {
  throw "Missing app\globals.css"
}

Backup-File $globalsFile
$globals = Get-Content -Raw -Path $globalsFile

$cssBlock = @'

/* =========================================================
   Navaxi Final Demo View Normal Page Scroll
   Applies only to /demo-view route body class.
   Does not affect original /shellpage.
   ========================================================= */

body.navaxi-demo-view-route,
body.navaxi-demo-view-route html {
  overflow-y: auto !important;
  overflow-x: hidden !important;
  height: auto !important;
  min-height: 100vh !important;
  position: static !important;
  touch-action: pan-y !important;
  overscroll-behavior-y: auto !important;
}

body.navaxi-demo-view-route .navaxi-demo-view-free-page,
body.navaxi-demo-view-route .navaxi-demo-view-shell-copy,
body.navaxi-demo-view-route main {
  overflow: visible !important;
  overflow-y: visible !important;
  height: auto !important;
  min-height: 100vh !important;
  max-height: none !important;
  scroll-snap-type: none !important;
}

/* Kill copied shell scroll-lock classes on demo-view only. */
body.navaxi-demo-view-route .navaxi-demo-view-shell-copy :where(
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
body.navaxi-demo-view-route .navaxi-demo-view-free-page :where(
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

/* Catch arbitrary calc height classes from copied shell. */
body.navaxi-demo-view-route .navaxi-demo-view-shell-copy [class*="h-[calc"],
body.navaxi-demo-view-route .navaxi-demo-view-shell-copy [class*="max-h-[calc"],
body.navaxi-demo-view-route .navaxi-demo-view-free-page [class*="h-[calc"],
body.navaxi-demo-view-route .navaxi-demo-view-free-page [class*="max-h-[calc"] {
  height: auto !important;
  max-height: none !important;
  overflow: visible !important;
  overflow-y: visible !important;
}
'@

if ($globals -notmatch "Navaxi Final Demo View Normal Page Scroll") {
  Add-Content -Path $globalsFile -Value $cssBlock -Encoding UTF8
  Log "PATCHED: app\globals.css added final demo-view normal scroll CSS"
} else {
  Log "SKIPPED: final demo-view normal scroll CSS already exists"
}

Log ""
Log "SUMMARY"
Log "Directly patched app/demo-view/page.tsx to remove copied scroll lock classes."
Log "Added universal ← Back button on /property/* using window.history.back()."
Log "Added /demo-view route-scoped normal scroll CSS."
Log "Original /shellpage not touched."

Write-Host ""
Write-Host "Final hard scroll/back patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-hard-scroll-back.txt"
$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "remove-demo-view-scroll-blockers-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-remove-scroll-blockers-$stamp" -Force
    Log "BACKUP: $Path.bak-remove-scroll-blockers-$stamp"
  }
}

"PATCH: REMOVE DEMO-VIEW SCROLL BLOCKERS" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$layoutFile = Join-Path $root "app\layout.tsx"
$demoViewFile = Join-Path $root "app\demo-view\page.tsx"
$globalsFile = Join-Path $root "app\globals.css"

if (!(Test-Path $layoutFile)) {
  throw "Missing app\layout.tsx"
}

if (!(Test-Path $demoViewFile)) {
  throw "Missing app\demo-view\page.tsx"
}

if (!(Test-Path $globalsFile)) {
  throw "Missing app\globals.css"
}

# -------------------------------------------------------------------
# 1. Remove every experimental scroll helper from layout.
# Keep navbar/search/view/business helpers. Remove scroll-only helpers.
# -------------------------------------------------------------------

Backup-File $layoutFile
$layout = Get-Content -Raw -Path $layoutFile
$originalLayout = $layout

$scrollComponents = @(
  "DemoViewScrollUnlock",
  "DemoViewScrollRescue",
  "DemoViewWheelTouchScrollFix",
  "DemoViewManualScrollBridge",
  "DemoBrowsingContinuity"
)

foreach ($component in $scrollComponents) {
  $layout = [regex]::Replace(
    $layout,
    "import\s+$component\s+from\s+[""']@/components/$component[""'];\s*",
    ""
  )

  $layout = [regex]::Replace(
    $layout,
    "\s*<$component\s*/>",
    ""
  )
}

if ($layout -ne $originalLayout) {
  Set-Content -Path $layoutFile -Value $layout -Encoding UTF8
  Log "PATCHED: removed scroll helper imports/mounts from app\layout.tsx"
} else {
  Log "NO CHANGE: no scroll helper mounts found in app\layout.tsx"
}

# -------------------------------------------------------------------
# 2. Make old scroll helper component files inert.
# This prevents accidental remounting later.
# -------------------------------------------------------------------

$componentsDir = Join-Path $root "components"

$scrollComponentFiles = @(
  "DemoViewScrollUnlock.tsx",
  "DemoViewScrollRescue.tsx",
  "DemoViewWheelTouchScrollFix.tsx",
  "DemoViewManualScrollBridge.tsx",
  "DemoBrowsingContinuity.tsx"
)

foreach ($fileName in $scrollComponentFiles) {
  $path = Join-Path $componentsDir $fileName

  if (Test-Path $path) {
    Backup-File $path

    $componentName = [System.IO.Path]::GetFileNameWithoutExtension($fileName)

    @"
"use client";

export default function $componentName() {
  return null;
}
"@ | Set-Content -Path $path -Encoding UTF8

    Log "PATCHED: made inert components\$fileName"
  }
}

# -------------------------------------------------------------------
# 3. Directly clean demo-view source classes/props.
# No scroll traps inside copied feed/content.
# -------------------------------------------------------------------

Backup-File $demoViewFile
$demoView = Get-Content -Raw -Path $demoViewFile
$originalDemoView = $demoView

# Remove scroll/touch preventDefault handlers if any survived.
$demoView = [regex]::Replace($demoView, '\s+onWheel=\{[^}]*preventDefault\(\)[^}]*\}', '')
$demoView = [regex]::Replace($demoView, '\s+onTouchMove=\{[^}]*preventDefault\(\)[^}]*\}', '')
$demoView = [regex]::Replace($demoView, '\s+onScroll=\{[^}]*preventDefault\(\)[^}]*\}', '')

# Replace copied shell scroll classes in the demo-view source.
$replacements = @{
  "overflow-hidden" = "overflow-visible"
  "overflow-y-hidden" = "overflow-y-visible"
  "overflow-y-auto" = "overflow-y-visible"
  "overflow-y-scroll" = "overflow-y-visible"
  "touch-none" = "touch-pan-y"
  "overscroll-none" = "overscroll-auto"
  "snap-y" = ""
  "snap-x" = ""
  "snap-mandatory" = ""
  "snap-proximity" = ""
  "snap-start" = ""
  "snap-center" = ""
  "snap-end" = ""
  "h-screen" = "min-h-screen"
  "h-dvh" = "min-h-screen"
  "max-h-screen" = ""
  "max-h-dvh" = ""
}

foreach ($key in $replacements.Keys) {
  if ($demoView.Contains($key)) {
    $demoView = $demoView.Replace($key, $replacements[$key])
    Log "REPLACED in demo-view source: $key -> $($replacements[$key])"
  }
}

# Remove arbitrary fixed height/max-height calc classes that came from shell page.
$demoView = [regex]::Replace($demoView, '\s+h-\[calc\([^\]]+\)\]', '')
$demoView = [regex]::Replace($demoView, '\s+max-h-\[calc\([^\]]+\)\]', '')
$demoView = [regex]::Replace($demoView, '\s+min-h-\[calc\([^\]]+\)\]', '')

# Mark the page root as free-scroll if possible.
if ($demoView -notmatch "navaxi-demo-view-free-content") {
  $demoView = [regex]::Replace(
    $demoView,
    '<main\s+className="',
    '<main className="navaxi-demo-view-free-content ',
    1
  )
}

if ($demoView -ne $originalDemoView) {
  Set-Content -Path $demoViewFile -Value $demoView -Encoding UTF8
  Log "PATCHED: app\demo-view\page.tsx source scroll blockers removed"
} else {
  Log "NO CHANGE: app\demo-view\page.tsx source cleanup"
}

# -------------------------------------------------------------------
# 4. Add final route-scoped normal scrolling CSS.
# This does NOT create scroll behavior. It only removes locks.
# Locked navbar/promptbar remain fixed and clickable.
# -------------------------------------------------------------------

Backup-File $globalsFile
$globals = Get-Content -Raw -Path $globalsFile

$cssBlock = @'

/* =========================================================
   Navaxi Demo View Scroll Blocker Removal
   Final route-scoped override: /demo-view content/feed uses normal
   browser scroll. Locked navbar/promptbar stay fixed.
   Original /shellpage untouched.
   ========================================================= */

html:has(body.navaxi-demo-view-route),
body.navaxi-demo-view-route {
  overflow-y: auto !important;
  overflow-x: hidden !important;
  height: auto !important;
  min-height: 100vh !important;
  position: static !important;
  touch-action: pan-y !important;
  overscroll-behavior-y: auto !important;
}

body.navaxi-demo-view-route main,
body.navaxi-demo-view-route .navaxi-demo-view-free-content {
  overflow: visible !important;
  overflow-y: visible !important;
  height: auto !important;
  min-height: 100vh !important;
  max-height: none !important;
  touch-action: pan-y !important;
  overscroll-behavior-y: auto !important;
  scroll-snap-type: none !important;
}

/* Feed/content only: remove scroll traps from copied shell containers. */
body.navaxi-demo-view-route main :where(
  .overflow-hidden,
  .overflow-y-hidden,
  .overflow-y-auto,
  .overflow-y-scroll,
  .touch-none,
  .overscroll-none,
  .snap-y,
  .snap-x,
  .snap-mandatory,
  .snap-proximity,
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
  touch-action: pan-y !important;
  overscroll-behavior-y: auto !important;
  scroll-snap-type: none !important;
  scroll-snap-align: none !important;
}

/* Catch arbitrary Tailwind calc-height classes inside feed/content. */
body.navaxi-demo-view-route main [class*="h-[calc"],
body.navaxi-demo-view-route main [class*="max-h-[calc"],
body.navaxi-demo-view-route main [class*="min-h-[calc"] {
  height: auto !important;
  max-height: none !important;
  min-height: 0 !important;
  overflow: visible !important;
  overflow-y: visible !important;
}

/* Keep locked demo controls alive. */
body.navaxi-demo-view-route .navaxi-demo-view-five-slot-navbar,
body.navaxi-demo-view-route .navaxi-demo-view-five-slot-navbar *,
body.navaxi-demo-view-route .navaxi-demo-view-local-promptbar,
body.navaxi-demo-view-route .navaxi-demo-view-local-promptbar *,
body.navaxi-demo-view-route .navaxi-demo-city-dropdown,
body.navaxi-demo-view-route .navaxi-demo-city-dropdown * {
  pointer-events: auto !important;
  touch-action: manipulation !important;
}
'@

if ($globals -notmatch "Navaxi Demo View Scroll Blocker Removal") {
  Add-Content -Path $globalsFile -Value $cssBlock -Encoding UTF8
  Log "PATCHED: app\globals.css added final scroll blocker removal CSS"
} else {
  Log "SKIPPED: final scroll blocker removal CSS already exists"
}

Log ""
Log "SUMMARY"
Log "Removed scroll helper mounts from layout."
Log "Made old scroll helper components inert."
Log "Removed scroll blocker classes/props from app/demo-view/page.tsx."
Log "Added route-scoped normal scroll override."
Log "Locked navbar/promptbar kept interactive."
Log "Original /shellpage not touched."

Write-Host ""
Write-Host "Demo-view scroll blocker removal patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-remove-scroll-blockers.txt"
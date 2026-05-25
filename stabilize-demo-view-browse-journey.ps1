$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "stabilize-demo-view-browse-journey-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-stabilize-browse-journey-$stamp" -Force
    Log "BACKUP: $Path.bak-stabilize-browse-journey-$stamp"
  }
}

function Write-Utf8NoBom {
  param(
    [string]$Path,
    [string]$Content
  )

  $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
}

"STABILIZE DEMO-VIEW BROWSE JOURNEY" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$demoFile = Join-Path $root "app\demo-view\page.tsx"
$layoutFile = Join-Path $root "app\layout.tsx"
$globalsFile = Join-Path $root "app\globals.css"
$componentsDir = Join-Path $root "components"

if (!(Test-Path $demoFile)) {
  throw "Missing app\demo-view\page.tsx"
}

if (!(Test-Path $layoutFile)) {
  throw "Missing app\layout.tsx"
}

if (!(Test-Path $globalsFile)) {
  throw "Missing app\globals.css"
}

# -------------------------------------------------------------------
# 1. Remove old helper ownership from layout.
# Keep:
# - ExistingPromptbarDemoMount
# - DemoViewRouteClass
# - DemoViewFiveSlotNavbar
# - DemoViewHtmlStyleCleaner
# -------------------------------------------------------------------

$removeComponents = @(
  "DemoViewBasicActions",
  "PropertyBackToBrowseButton",
  "DemoViewLocalPromptbar",
  "DemoViewTopViewControls",
  "DemoViewReturnMemory",
  "DemoViewBasicDetailFix",
  "DemoViewSourceReturnMemory",
  "DemoViewInternalBackButton",
  "DemoViewInternalBackOverlay"
)

Backup-File $layoutFile
$layout = Get-Content -Raw -Path $layoutFile
$originalLayout = $layout

foreach ($component in $removeComponents) {
  $layout = [regex]::Replace(
    $layout,
    "^\s*import\s+$component\s+from\s+[""']@/components/$component[""'];\s*\r?\n",
    "",
    [System.Text.RegularExpressions.RegexOptions]::Multiline
  )

  $layout = [regex]::Replace(
    $layout,
    "\s*<$component\s*/>",
    ""
  )
}

if ($layout -ne $originalLayout) {
  Write-Utf8NoBom -Path $layoutFile -Content $layout
  Log "PATCHED: removed old interfering demo-view helper mounts/imports from layout"
} else {
  Log "NO CHANGE: layout helper removal found nothing new"
}

# Make removed helper component files inert if they exist.
foreach ($component in $removeComponents) {
  $componentFile = Join-Path $componentsDir "$component.tsx"

  if (Test-Path $componentFile) {
    Backup-File $componentFile

@"
"use client";

export default function $component() {
  return null;
}
"@ | Set-Content -Path $componentFile -Encoding UTF8

    Log "PATCHED: made components\$component.tsx inert"
  }
}

# -------------------------------------------------------------------
# 2. Patch demo-view page source.
# -------------------------------------------------------------------

Backup-File $demoFile
$content = Get-Content -Raw -Path $demoFile
$originalContent = $content

# 2A. Replace corrupted verified-badge contents with a safe ASCII marker.
$content = [regex]::Replace(
  $content,
  '(?s)(<span\s+className="grid h-5 w-5[^"]*"\s+title="Verified / verification-ready"\s*>\s*).*?(\s*</span>)',
  '$1V$2'
)

# 2B. Fix accidental class typo everywhere.
$content = $content.Replace("min-min-min-h-screen", "min-h-screen")

# 2C. Remove City Selector from Basic View line.
# The inspected Basic View line looked like:
# <div className={`${surface === "regular" ? ... }`}>{renderCitySelector(surface)}
$content = $content.Replace('>{renderCitySelector(surface)}', '>')

# 2D. Remove Basic View scroll traps.
$content = $content.Replace(
  '? "min-h-screen bg-slate-100 pb-12 pt-4"',
  '? "min-h-screen bg-slate-100 pb-12 pt-4"'
)

$content = $content.Replace(
  ': "h-full min-h-0 overflow-y-visible overscroll-contain bg-slate-900 pb-4"',
  ': "min-h-screen overflow-visible bg-slate-900 pb-4"'
)

$content = $content.Replace(
  ': "grid gap-5 pb-4"',
  ': "grid gap-5 px-0 pb-12"'
)

# 2E. Replace openProperty with clean direct journey logic.
$lines = $content -split "`r?`n"

$openStart = -1
for ($i = 0; $i -lt $lines.Count; $i++) {
  if ($lines[$i] -match '^\s*function\s+openProperty\s*\(property:\s*ShellProperty\)\s*\{') {
    $openStart = $i
    break
  }
}

if ($openStart -lt 0) {
  throw "Could not find function openProperty(property: ShellProperty)"
}

$openEnd = -1
for ($i = $openStart + 1; $i -lt $lines.Count; $i++) {
  if ($lines[$i] -match '^\s*function\s+handleSubmit\s*\(') {
    $openEnd = $i
    break
  }
}

if ($openEnd -lt 0) {
  throw "Could not find function handleSubmit after openProperty"
}

$newOpenProperty = @'
  function openProperty(property: ShellProperty) {
    try {
      window.sessionStorage.setItem(
        "navaxi.demoView.sourceReturn.v1",
        JSON.stringify({
          mode: viewMode === "basic" ? "basic" : "grid",
          scrollY: window.scrollY || document.documentElement.scrollTop || 0,
          propertyId: String(property.id),
          savedAt: Date.now(),
        })
      );
    } catch {
      // Demo-only return state.
    }

    trackShellEvent({
      event_type: "property_opened",
      mode: "browse",
      journey: "browse_journey",
      stage: "property_detail_opened",
      entity_type: "property",
      entity_id: String(property.id),
      metadata: {
        title: safeText(property.title),
        city: safeText(property.city),
        location: safeText(property.location),
        price: safeText(property.price),
        type: safeText(property.type),
      },
    });

    setSelectedPropertyId(String(property.id));
    setPropertyMediaIndex(0);
    setPropertyDetailLiked(false);
    setActiveMode("detail");
    setIsOpen(false);
    setExpandedBasicPropertyId(null);

    window.setTimeout(() => {
      window.scrollTo({
        top: 0,
        behavior: "auto",
      });
    }, 0);
  }

'@

$out = New-Object System.Collections.Generic.List[string]

for ($i = 0; $i -lt $lines.Count; $i++) {
  if ($i -eq $openStart) {
    $newOpenProperty -split "`r?`n" | ForEach-Object { $out.Add($_) }
    Log "PATCHED: replaced openProperty lines $($openStart + 1)-$($openEnd)"
    $i = $openEnd - 1
    continue
  }

  $out.Add($lines[$i])
}

$content = $out -join "`r`n"

if ($content -ne $originalContent) {
  Write-Utf8NoBom -Path $demoFile -Content $content
  Log "PATCHED: app\demo-view\page.tsx stabilized"
} else {
  Log "NO CHANGE: app\demo-view\page.tsx"
}

# -------------------------------------------------------------------
# 3. CSS: prevent copied chatbot screen from blocking browse feed.
# Keep composer/promptbar clickable, but make the large fixed shell layer
# transparent to touch/click.
# -------------------------------------------------------------------

Backup-File $globalsFile
$globals = Get-Content -Raw -Path $globalsFile

$cssBlock = @'

/* =========================================================
   Navaxi Demo Browse Journey Stabilizer
   Purpose:
   - Let /demo-view browse feed own scrolling/touch.
   - Keep promptbar/composer clickable.
   - Stop old fixed shell/chatbot screen from blocking cards.
   ========================================================= */
body.navaxi-demo-view-route .shellpage-chatbot-screen {
  pointer-events: none !important;
}

body.navaxi-demo-view-route .shellpage-chatbot-screen > div:first-child,
body.navaxi-demo-view-route .shellpage-chatbot-screen form,
body.navaxi-demo-view-route .shellpage-chatbot-screen textarea,
body.navaxi-demo-view-route .shellpage-chatbot-screen button {
  pointer-events: auto !important;
}

body.navaxi-demo-view-route .navaxi-demo-view-free-content,
body.navaxi-demo-view-route .navaxi-demo-view-free-page {
  overflow: visible !important;
  touch-action: pan-y !important;
}

body.navaxi-demo-view-route .navaxi-mobile-edge-photo-grid,
body.navaxi-demo-view-route .navaxi-mobile-edge-photo-grid * {
  touch-action: manipulation;
}

body.navaxi-demo-view-route .navaxi-demo-detail-source-back-slot {
  pointer-events: auto !important;
}

body.navaxi-demo-view-route .navaxi-demo-detail-source-back-button {
  pointer-events: auto !important;
}
'@

if ($globals -notmatch "Navaxi Demo Browse Journey Stabilizer") {
  Add-Content -Path $globalsFile -Value $cssBlock -Encoding UTF8
  Log "PATCHED: added demo browse journey stabilizer CSS"
} else {
  Log "SKIPPED: stabilizer CSS already exists"
}

# -------------------------------------------------------------------
# 4. Post-checks
# -------------------------------------------------------------------

Log ""
Log "POST-CHECKS"
Log "Layout demo helper imports:"
Select-String -Path $layoutFile -Pattern 'DemoView|Back|Overlay|Return|Basic|Promptbar|FiveSlot|HtmlStyle' -Context 0,0 |
  Out-File $report -Append

Log ""
Log "Demo-view key lines:"
Select-String -Path $demoFile -Pattern 'function openProperty|sourceReturn|setActiveMode\("detail"\)|scrollTo|renderBrowseBasicView|renderCitySelector\(surface\)|Verified / verification-ready|min-min-min|shellpage-chatbot-screen' -Context 2,4 |
  Out-File $report -Append

Log ""
Log "Globals stabilizer:"
Select-String -Path $globalsFile -Pattern 'Navaxi Demo Browse Journey Stabilizer|shellpage-chatbot-screen|pointer-events' -Context 1,2 |
  Out-File $report -Append

Log ""
Log "SUMMARY"
Log "Removed old layout helper ownership except core route/prompt/navbar/html cleaner."
Log "Made removed helper component files inert."
Log "Cleaned verified badge junk text."
Log "Removed Basic View city selector call."
Log "Reduced Basic View scroll-trap classes."
Log "openProperty now saves browse scroll but opens detail at top."
Log "Fixed shellpage-chatbot-screen pointer-events so it cannot block browse cards."

Write-Host ""
Write-Host "Demo browse journey stabilization patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-browse-stabilizer.txt"
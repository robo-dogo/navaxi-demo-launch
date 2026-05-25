$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "inspect-demo-view-browse-journey-current-safe-$stamp.txt"
$file = Join-Path $root "app\demo-view\page.tsx"
$layoutFile = Join-Path $root "app\layout.tsx"
$globalsFile = Join-Path $root "app\globals.css"
$componentsDir = Join-Path $root "components"

"INSPECT DEMO-VIEW BROWSE JOURNEY - CURRENT SAFE" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Root: $root" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing app\demo-view\page.tsx"
}

$content = Get-Content -Raw -Path $file
$lines = Get-Content -Path $file

function Section {
  param([string]$Title)

  "" | Out-File $report -Append
  ("=" * 110) | Out-File $report -Append
  $Title | Out-File $report -Append
  ("=" * 110) | Out-File $report -Append
}

function Search-Term {
  param(
    [string]$Title,
    [string]$Pattern,
    [int]$Before = 3,
    [int]$After = 6
  )

  Section $Title

  try {
    $matches = Select-String -Path $file -Pattern $Pattern -Context $Before,$After

    if ($matches) {
      $matches | ForEach-Object {
        "LINE $($_.LineNumber)" | Out-File $report -Append
        $_.ToString() | Out-File $report -Append
        "" | Out-File $report -Append
      }
    } else {
      "NO MATCHES: $Pattern" | Out-File $report -Append
    }
  } catch {
    "SEARCH FAILED: $Pattern" | Out-File $report -Append
    $_.Exception.Message | Out-File $report -Append
  }
}

function Dump-Range {
  param(
    [string]$Title,
    [int]$Start,
    [int]$End
  )

  Section $Title

  if ($Start -lt 1) { $Start = 1 }
  if ($End -gt $lines.Count) { $End = $lines.Count }

  for ($i = $Start; $i -le $End; $i++) {
    "{0,5}: {1}" -f $i, $lines[$i - 1] | Out-File $report -Append
  }
}

Section "FILE BASIC INFO"
"Line count: $($lines.Count)" | Out-File $report -Append
"activeMode count: $(([regex]::Matches($content, 'activeMode')).Count)" | Out-File $report -Append
"viewMode count: $(([regex]::Matches($content, 'viewMode')).Count)" | Out-File $report -Append
"openProperty count: $(([regex]::Matches($content, 'openProperty')).Count)" | Out-File $report -Append
"renderBrowseBasicView count: $(([regex]::Matches($content, 'renderBrowseBasicView')).Count)" | Out-File $report -Append
"renderPropertyDetailExperience count: $(([regex]::Matches($content, 'renderPropertyDetailExperience')).Count)" | Out-File $report -Append
"sourceReturn count: $(([regex]::Matches($content, 'navaxi\.demoView\.sourceReturn')).Count)" | Out-File $report -Append

Search-Term "A. JUNK / NON-ASCII / SPECIAL CHARACTER SUSPECTS" '[^\x00-\x7F]|min-min-min|undefined|NaN|\[object Object\]' 2 4

Search-Term "B. BROWSE JOURNEY STATE CONTROLS" 'const \[activeMode|const \[viewMode|function openProperty|setActiveMode\("detail"\)|setActiveMode\("browse"\)|setViewMode|sourceReturn|scrollY|scrollTo' 4 8

Search-Term "C. GRID / PHOTO VIEW RENDER PATH" 'function renderBrowseMode|viewMode === "basic"|renderPageCanvas|20 visible|visible listings|openProperty\(property\)|onClick=\{\(\) => openProperty' 4 8

Search-Term "D. BASIC VIEW RENDER PATH" 'function renderBrowseBasicView|basic-view-slab|expandedBasicPropertyId|setExpandedBasicPropertyId|renderCitySelector|Choose City|selectedCity|isCitySelectorOpen' 4 10

Search-Term "E. DETAIL PAGE RENDER PATH" 'function renderPropertyDetailExperience|function renderDetailMode|navaxi-demo-detail-source-back|Back to Listings|Contact Owner|View in Map|copyDemoListingLink|Save' 4 10

Search-Term "F. SCROLL / FREEZE SUSPECT CLASSES IN DEMO-VIEW" 'overflow-hidden|overflow-y-hidden|overflow-y-auto|overflow-y-scroll|touch-none|overscroll-none|overscroll-contain|snap-y|snap-mandatory|h-full|min-h-0|h-screen|h-\[|max-h-\[|fixed|inset-0|pointer-events-none|pointer-events-auto' 3 5

Search-Term "G. COPIED SHELL / CHATBOT ELEMENTS STILL IN DEMO-VIEW" 'Shellpage|shell|chatbot|AI shell|promptbar|isOpen|setIsOpen|renderPayload|businessModes|mode_opened|DemoWorkspaceNav|floating|canvas|chat' 3 6

Search-Term "H. BASIC ACTION BUTTONS / DETAIL BUTTON WIRING" 'label: "Like"|label: "Share"|label: "Save"|label: "Details"|Details|onClick: undefined|handleBasicShare|toggleBasicLike|openProperty' 4 8

Search-Term "I. CITY SELECTOR / AREA SELECTOR IN BASIC OR BROWSE" 'renderCitySelector|Choose City|selectedCity|selectedArea|isCitySelectorOpen|isAreaSelectorOpen|All Cities|All Areas' 4 8

$basic = Select-String -Path $file -Pattern 'function renderBrowseBasicView' | Select-Object -First 1
if ($basic) {
  Dump-Range "RANGE: renderBrowseBasicView full start area" ($basic.LineNumber - 20) ($basic.LineNumber + 240)
}

$browse = Select-String -Path $file -Pattern 'function renderBrowseMode' | Select-Object -First 1
if ($browse) {
  Dump-Range "RANGE: renderBrowseMode grid/photo path" ($browse.LineNumber - 20) ($browse.LineNumber + 180)
}

$detail = Select-String -Path $file -Pattern 'function renderPropertyDetailExperience' | Select-Object -First 1
if ($detail) {
  Dump-Range "RANGE: renderPropertyDetailExperience current function" ($detail.LineNumber - 10) ($detail.LineNumber + 260)
}

$openProp = Select-String -Path $file -Pattern 'function openProperty' | Select-Object -First 1
if ($openProp) {
  Dump-Range "RANGE: openProperty current wiring" ($openProp.LineNumber - 15) ($openProp.LineNumber + 65)
}

$pageCanvas = Select-String -Path $file -Pattern 'function renderPageCanvas' | Select-Object -First 1
if ($pageCanvas) {
  Dump-Range "RANGE: renderPageCanvas browse/detail routing" ($pageCanvas.LineNumber - 20) ($pageCanvas.LineNumber + 150)
}

Section "LAYOUT MOUNTS THAT MAY STILL INTERFERE"
if (Test-Path $layoutFile) {
  Select-String -Path $layoutFile -Pattern 'DemoView|PublicAIShell|ExistingPromptbar|Back|Scroll|Cleaner|Overlay|Return|FiveSlot|HtmlStyle' -Context 2,2 |
    Out-File $report -Append
} else {
  "layout.tsx not found" | Out-File $report -Append
}

Section "COMPONENTS WITH DEMO-VIEW / SCROLL / BACK / OVERLAY NAMES"
if (Test-Path $componentsDir) {
  Get-ChildItem $componentsDir -File |
    Where-Object { $_.Name -match 'DemoView|Back|Scroll|Overlay|Return|Promptbar|AIShell|FiveSlot|HtmlStyle' } |
    Select-Object Name, FullName, Length, LastWriteTime |
    Format-Table -AutoSize |
    Out-File $report -Append
} else {
  "components dir not found" | Out-File $report -Append
}

Section "GLOBALS CSS DEMO-VIEW RULES"
if (Test-Path $globalsFile) {
  Select-String -Path $globalsFile -Pattern 'navaxi-demo|demo-view|overflow|touch-action|pointer-events|scroll|back-button|five-slot|html' -Context 2,3 |
    Out-File $report -Append
} else {
  "globals.css not found" | Out-File $report -Append
}

Section "REPORT SUMMARY / WHAT TO SEND"
"Send these sections first:" | Out-File $report -Append
"1. A. JUNK / NON-ASCII / SPECIAL CHARACTER SUSPECTS" | Out-File $report -Append
"2. D. BASIC VIEW RENDER PATH" | Out-File $report -Append
"3. F. SCROLL / FREEZE SUSPECT CLASSES IN DEMO-VIEW" | Out-File $report -Append
"4. RANGE: renderBrowseBasicView full start area" | Out-File $report -Append
"5. RANGE: openProperty current wiring" | Out-File $report -Append
"6. LAYOUT MOUNTS THAT MAY STILL INTERFERE" | Out-File $report -Append
"7. GLOBALS CSS DEMO-VIEW RULES" | Out-File $report -Append

Write-Host ""
Write-Host "Inspection complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Open the report path above in Notepad."
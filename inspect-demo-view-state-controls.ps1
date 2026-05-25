$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "inspect-demo-view-state-controls-$stamp.txt"
$file = Join-Path $root "app\demo-view\page.tsx"

"INSPECT demo-view state controls" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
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
  ("=" * 100) | Out-File $report -Append
  $Title | Out-File $report -Append
  ("=" * 100) | Out-File $report -Append
}

function Search-Term {
  param(
    [string]$Title,
    [string]$Pattern,
    [int]$Before = 4,
    [int]$After = 8
  )

  Section $Title

  $matches = Select-String -Path $file -Pattern $Pattern -Context $Before,$After

  if ($matches) {
    $matches | ForEach-Object {
      "LINE $($_.LineNumber)" | Out-File $report -Append
      $_.ToString() | Out-File $report -Append
      "" | Out-File $report -Append
    }
  } else {
    "NO MATCHES for pattern: $Pattern" | Out-File $report -Append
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
"Contains useState count: $(([regex]::Matches($content, 'useState')).Count)" | Out-File $report -Append
"Contains selectedProperty count: $(([regex]::Matches($content, 'selectedProperty')).Count)" | Out-File $report -Append
"Contains activeView/viewMode count: $(([regex]::Matches($content, 'activeView|viewMode|browseMode|shellMode|currentView')).Count)" | Out-File $report -Append
"Contains Back source button: $($content -match 'navaxi-demo-detail-source-back-button')" | Out-File $report -Append

Search-Term "STATE DECLARATIONS: useState" "useState" 2 5
Search-Term "VIEW MODE KEYWORDS" "viewMode|activeView|browseMode|currentView|view|mode|shellMode|displayMode" 3 6
Search-Term "GRID/BASIC KEYWORDS" "grid|basic|photo|browse" 3 6
Search-Term "DETAIL/SELECTED PROPERTY KEYWORDS" "selectedProperty|setSelectedProperty|propertyDetail|detail|activeProperty|selectedListing|setSelected" 4 8
Search-Term "CLICK HANDLERS" "onClick|handle.*Click|open.*Detail|set.*Detail|set.*Property" 4 8
Search-Term "DETAIL HERO AREA" "activeMedia|h-\[56svh\]|Property detail|Contact Owner|Report Listing|Description" 5 8
Search-Term "SOURCE BACK BUTTON AREA" "navaxi-demo-detail-source-back|Back to Listings|sourceReturn|internalReturn" 4 8
Search-Term "NAVBAR CUSTOM EVENTS OR WINDOW EVENTS" "addEventListener|dispatchEvent|CustomEvent|sessionStorage|localStorage" 4 8

# Dump around likely selectedProperty / activeMedia area.
$activeMediaMatch = Select-String -Path $file -Pattern "activeMedia" | Select-Object -First 1
if ($activeMediaMatch) {
  Dump-Range "RANGE AROUND activeMedia/detail hero" ($activeMediaMatch.LineNumber - 35) ($activeMediaMatch.LineNumber + 90)
}

$selectedMatch = Select-String -Path $file -Pattern "selectedProperty" | Select-Object -First 1
if ($selectedMatch) {
  Dump-Range "RANGE AROUND first selectedProperty" ($selectedMatch.LineNumber - 35) ($selectedMatch.LineNumber + 90)
}

$basicMatch = Select-String -Path $file -Pattern "Basic" | Select-Object -First 1
if ($basicMatch) {
  Dump-Range "RANGE AROUND first Basic" ($basicMatch.LineNumber - 40) ($basicMatch.LineNumber + 110)
}

$gridMatch = Select-String -Path $file -Pattern "Grid|Photo" | Select-Object -First 1
if ($gridMatch) {
  Dump-Range "RANGE AROUND first Grid/Photo" ($gridMatch.LineNumber - 40) ($gridMatch.LineNumber + 110)
}

Section "RECOMMENDED NEXT STEP"
"Send this report file or paste the sections:" | Out-File $report -Append
"1. STATE DECLARATIONS: useState" | Out-File $report -Append
"2. DETAIL/SELECTED PROPERTY KEYWORDS" | Out-File $report -Append
"3. RANGE AROUND activeMedia/detail hero" | Out-File $report -Append
"4. CLICK HANDLERS" | Out-File $report -Append

Write-Host ""
Write-Host "Inspection complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Open report:"
Write-Host "notepad `"$report`""
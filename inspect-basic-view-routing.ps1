$ErrorActionPreference = "Stop"

$root = Get-Location
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$out = Join-Path $outDir "inspect-basic-view-routing.txt"
$shell = Join-Path $root "app\shellpage\page.tsx"

function Write-Header($text) {
  Add-Content -Path $out -Value ""
  Add-Content -Path $out -Value "============================================================"
  Add-Content -Path $out -Value $text
  Add-Content -Path $out -Value "============================================================"
}

function Write-Range($file, $start, $end, $title) {
  Write-Header $title

  $lines = Get-Content -LiteralPath $file
  $start = [Math]::Max(1, $start)
  $end = [Math]::Min($lines.Count, $end)

  for ($i = $start; $i -le $end; $i++) {
    Add-Content -Path $out -Value ("{0,5}: {1}" -f $i, $lines[$i - 1])
  }
}

function Find-Line($file, $pattern) {
  $result = Select-String -LiteralPath $file -Pattern $pattern | Select-Object -First 1
  if ($result) { return $result.LineNumber }
  return $null
}

function Find-All($file, $pattern, $title) {
  Write-Header $title
  Select-String -LiteralPath $file -Pattern $pattern -Context 2,4 |
    ForEach-Object {
      Add-Content -Path $out -Value $_.ToString()
      Add-Content -Path $out -Value ""
    }
}

Remove-Item -LiteralPath $out -ErrorAction SilentlyContinue

Add-Content -Path $out -Value "BASIC VIEW ROUTING INSPECTION"
Add-Content -Path $out -Value ("Root: " + $root)
Add-Content -Path $out -Value ("Shell file: " + $shell)
Add-Content -Path $out -Value ("Generated: " + (Get-Date))

if (-not (Test-Path $shell)) {
  throw "Missing shellpage file: $shell"
}

# Current shellpage routing/function map.
Find-All $shell "viewMode|setViewMode|renderBrowseBasicView|renderBrowseMode|renderPayload|renderPageCanvas|activeMode === `"browse`"|regularDetail|detail" "SHELLPAGE ROUTING MATCHES"

$line = Find-Line $shell "function renderBrowseBasicView"
if ($line) { Write-Range $shell ($line - 20) ($line + 260) "renderBrowseBasicView CURRENT BLOCK" }

$line = Find-Line $shell "function renderBrowseMode"
if ($line) { Write-Range $shell ($line - 20) ($line + 180) "renderBrowseMode CURRENT BLOCK" }

$line = Find-Line $shell "function renderPayload"
if ($line) { Write-Range $shell ($line - 20) ($line + 70) "renderPayload CURRENT BLOCK" }

$line = Find-Line $shell "function renderPageCanvas"
if ($line) { Write-Range $shell ($line - 20) ($line + 260) "renderPageCanvas CURRENT BLOCK" }

$line = Find-Line $shell "setViewMode"
if ($line) { Write-Range $shell ($line - 20) ($line + 60) "VIEW BUTTON CURRENT BLOCK" }

# Find likely app page references. There are multiple app pages, so inspect candidates.
Write-Header "APP PAGE CANDIDATES"
Get-ChildItem -Path (Join-Path $root "app") -Recurse -Filter "page.tsx" |
  ForEach-Object {
    Add-Content -Path $out -Value $_.FullName
  }

Write-Header "APP PAGE / COMPONENT GRID + SCROLL REFERENCES"
$searchFiles = @()
$searchFiles += Get-ChildItem -Path (Join-Path $root "app") -Recurse -Include "*.tsx" -File
$searchFiles += Get-ChildItem -Path (Join-Path $root "components") -Recurse -Include "*.tsx" -File -ErrorAction SilentlyContinue

$patterns = @(
  "aspect-square",
  "grid-cols-3",
  "snap-y",
  "snap-start",
  "overflow-y-auto",
  "viewMode",
  "Basic",
  "Instagram",
  "property grid",
  "properties.map",
  "combinedProperties"
)

foreach ($p in $patterns) {
  Add-Content -Path $out -Value ""
  Add-Content -Path $out -Value "---- Pattern: $p ----"
  $searchFiles |
    Select-String -Pattern $p -SimpleMatch -Context 2,4 |
    ForEach-Object {
      Add-Content -Path $out -Value $_.ToString()
      Add-Content -Path $out -Value ""
    }
}

Write-Host ""
Write-Host "Inspection written to:"
Write-Host $out
Write-Host ""
Write-Host "Open it with:"
Write-Host "notepad `"$out`""
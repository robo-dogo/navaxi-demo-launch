$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outFile = Join-Path $root "inspect-shellpage-city-selector-current-output.txt"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$lines = New-Object System.Collections.Generic.List[string]
$content = Get-Content $file

function Add-Section($title) {
  $lines.Add("")
  $lines.Add("============================================================")
  $lines.Add($title)
  $lines.Add("============================================================")
}

function Add-Range($start, $end) {
  for ($i = $start; $i -le $end; $i++) {
    if ($i -ge 1 -and $i -le $content.Count) {
      $lines.Add(("{0,5}: {1}" -f $i, $content[$i - 1]))
    }
  }
}

function Add-Pattern($pattern, $before = 20, $after = 70) {
  $matches = Select-String -Path $file -SimpleMatch -Pattern $pattern -Context $before,$after

  Add-Section "PATTERN: $pattern"

  if (-not $matches) {
    $lines.Add("No matches.")
    return
  }

  foreach ($match in $matches) {
    $lines.Add("")
    $lines.Add("LINE: $($match.LineNumber)")
    $lines.Add("MATCH: $($match.Line.Trim())")
    $lines.Add("--- before ---")

    foreach ($pre in $match.Context.PreContext) {
      $lines.Add($pre)
    }

    $lines.Add("--- match ---")
    $lines.Add($match.Line)

    $lines.Add("--- after ---")

    foreach ($post in $match.Context.PostContext) {
      $lines.Add($post)
    }
  }
}

$lines.Add("=== Shellpage City/Area Selector Current Inspection ===")
$lines.Add("File: $file")
$lines.Add("Generated: $(Get-Date)")

Add-Section "Top imports and helpers"
Add-Range 1 180

Add-Pattern "demoListings"
Add-Pattern "centralListings"
Add-Pattern "demoListingSuccess"
Add-Pattern "combinedProperties"
Add-Pattern "visibleProperties"
Add-Pattern "shellVisibleProperties"
Add-Pattern "selectedCity"
Add-Pattern "selectedShellCity"
Add-Pattern "renderCitySelector"
Add-Pattern "renderShellCitySelector"
Add-Pattern "renderBrowseBasicView"
Add-Pattern "navaxi-mobile-edge-photo-grid"
Add-Pattern "Instagram-style property grid"
Add-Pattern "viewMode"
Add-Pattern "basic"
Add-Pattern "City Selector"

$lines | Set-Content -Path $outFile -Encoding UTF8

Write-Host ""
Write-Host "Inspection complete."
Write-Host "Output file:"
Write-Host $outFile
Write-Host ""
Write-Host "Open it with:"
Write-Host "notepad .\inspect-shellpage-city-selector-current-output.txt"
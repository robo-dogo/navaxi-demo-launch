$ErrorActionPreference = "Stop"

$root = Get-Location
$outFile = Join-Path $root "inspect-demo-central-patch-target-output.txt"

$demoListingFile = Join-Path $root "app\demo-listing\page.tsx"
$demoVaultFile = Join-Path $root "lib\demoVault.ts"
$centralStoreFile = Join-Path $root "lib\demoCentralStore.ts"

$lines = New-Object System.Collections.Generic.List[string]

function Add-Section($title) {
  $lines.Add("")
  $lines.Add("============================================================")
  $lines.Add($title)
  $lines.Add("============================================================")
}

function Add-FileRange($file, $start, $end) {
  if (-not (Test-Path $file)) {
    $lines.Add("Missing file: $file")
    return
  }

  $content = Get-Content $file

  for ($i = $start; $i -le $end; $i++) {
    if ($i -ge 1 -and $i -le $content.Count) {
      $lines.Add(("{0,5}: {1}" -f $i, $content[$i - 1]))
    }
  }
}

function Add-PatternContext($file, $pattern, $before = 25, $after = 60) {
  if (-not (Test-Path $file)) {
    $lines.Add("Missing file: $file")
    return
  }

  $matches = Select-String -Path $file -SimpleMatch -Pattern $pattern -Context $before,$after

  if (-not $matches) {
    $lines.Add("No matches for pattern: $pattern")
    return
  }

  foreach ($match in $matches) {
    $lines.Add("")
    $lines.Add("FILE: $($match.Path)")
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

$lines.Add("=== Navaxi Demo Central Patch Target Inspection ===")
$lines.Add("Root: $root")
$lines.Add("Generated: $(Get-Date)")

Add-Section "app\demo-listing\page.tsx imports and top area"
Add-FileRange $demoListingFile 1 80

Add-Section "app\demo-listing\page.tsx saveListing function"
Add-PatternContext $demoListingFile "function saveListing" 20 90

Add-Section "app\demo-listing\page.tsx addDemoListing usage"
Add-PatternContext $demoListingFile "addDemoListing" 20 60

Add-Section "app\demo-listing\page.tsx setSavedListingId usage"
Add-PatternContext $demoListingFile "setSavedListingId" 10 40

Add-Section "lib\demoVault.ts imports/types/top"
Add-FileRange $demoVaultFile 1 130

Add-Section "lib\demoVault.ts addDemoListing function"
Add-PatternContext $demoVaultFile "export function addDemoListing" 20 90

Add-Section "lib\demoCentralStore.ts exports check"
Add-FileRange $centralStoreFile 1 220

$lines | Set-Content -Path $outFile -Encoding UTF8

Write-Host ""
Write-Host "Inspection complete."
Write-Host "Output file:"
Write-Host $outFile
Write-Host ""
Write-Host "Open it with:"
Write-Host "notepad .\inspect-demo-central-patch-target-output.txt"
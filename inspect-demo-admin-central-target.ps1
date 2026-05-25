$ErrorActionPreference = "Stop"

$root = Get-Location
$outFile = Join-Path $root "inspect-demo-admin-central-target-output.txt"

$adminPage = Join-Path $root "app\demo-admin\page.tsx"
$demoVaultLib = Join-Path $root "lib\demoVault.ts"
$centralStore = Join-Path $root "lib\demoCentralStore.ts"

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

function Add-PatternContext($file, $pattern, $before = 20, $after = 70) {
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

$lines.Add("=== Demo Admin Central Patch Target Inspection ===")
$lines.Add("Root: $root")
$lines.Add("Generated: $(Get-Date)")

Add-Section "app\demo-admin\page.tsx top imports/state"
Add-FileRange $adminPage 1 140

Add-Section "app\demo-admin\page.tsx load/refresh listings"
Add-PatternContext $adminPage "loadDemoListings" 25 80

Add-Section "app\demo-admin\page.tsx useEffect"
Add-PatternContext $adminPage "useEffect" 20 60

Add-Section "app\demo-admin\page.tsx listings render"
Add-PatternContext $adminPage "listings.map" 30 100

Add-Section "app\demo-admin\page.tsx empty state"
Add-PatternContext $adminPage "No demo listings yet" 25 80

Add-Section "app\demo-admin\page.tsx stats"
Add-PatternContext $adminPage "totalListings" 25 80

Add-Section "lib\demoVault.ts DemoListing type"
Add-PatternContext $demoVaultLib "export type DemoListing" 0 50

Add-Section "lib\demoCentralStore.ts exports"
Add-FileRange $centralStore 1 180

$lines | Set-Content -Path $outFile -Encoding UTF8

Write-Host ""
Write-Host "Inspection complete."
Write-Host "Output file:"
Write-Host $outFile
Write-Host ""
Write-Host "Open it with:"
Write-Host "notepad .\inspect-demo-admin-central-target-output.txt"
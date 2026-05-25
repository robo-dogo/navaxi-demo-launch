$ErrorActionPreference = "Stop"

$root = Get-Location
$outFile = Join-Path $root "inspect-demo-vault-central-target-output.txt"

$vaultPage = Join-Path $root "app\demo-vault\page.tsx"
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

function Add-PatternContext($file, $pattern, $before = 20, $after = 60) {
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

$lines.Add("=== Demo Vault Central Patch Target Inspection ===")
$lines.Add("Root: $root")
$lines.Add("Generated: $(Get-Date)")

Add-Section "app\demo-vault\page.tsx top imports/state"
Add-FileRange $vaultPage 1 120

Add-Section "app\demo-vault\page.tsx refreshVault"
Add-PatternContext $vaultPage "function refreshVault" 15 45

Add-Section "app\demo-vault\page.tsx useEffect"
Add-PatternContext $vaultPage "useEffect" 10 35

Add-Section "app\demo-vault\page.tsx exportVault"
Add-PatternContext $vaultPage "function exportVault" 15 45

Add-Section "app\demo-vault\page.tsx importVault"
Add-PatternContext $vaultPage "function importVault" 15 55

Add-Section "app\demo-vault\page.tsx listings render"
Add-PatternContext $vaultPage "listings.map" 25 90

Add-Section "app\demo-vault\page.tsx empty state"
Add-PatternContext $vaultPage "No demo listings yet" 25 70

Add-Section "app\demo-vault\page.tsx simulateOpen"
Add-PatternContext $vaultPage "function simulateOpen" 15 45

Add-Section "app\demo-vault\page.tsx simulateShare"
Add-PatternContext $vaultPage "function simulateShare" 15 45

Add-Section "lib\demoVault.ts DemoListing type"
Add-PatternContext $demoVaultLib "export type DemoListing" 0 60

Add-Section "lib\demoCentralStore.ts CentralDemoListing type"
Add-PatternContext $centralStore "export type CentralDemoListing" 0 30

$lines | Set-Content -Path $outFile -Encoding UTF8

Write-Host ""
Write-Host "Inspection complete."
Write-Host "Output file:"
Write-Host $outFile
Write-Host ""
Write-Host "Open it with:"
Write-Host "notepad .\inspect-demo-vault-central-target-output.txt"
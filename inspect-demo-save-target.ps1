$ErrorActionPreference = "Stop"

$root = Get-Location
$outFile = Join-Path $root "inspect-demo-save-target-output.txt"

$searchRoots = @(
  "app",
  "components",
  "lib",
  "data"
)

$patterns = @(
  "Save to Demo Vault",
  "Review Listing",
  "Create Another Listing",
  "localStorage",
  "demo-vault",
  "demo-admin",
  "setItem",
  "getItem"
)

$files = foreach ($folder in $searchRoots) {
  $path = Join-Path $root $folder
  if (Test-Path $path) {
    Get-ChildItem -Path $path -Recurse -Include *.tsx,*.ts,*.jsx,*.js -File
  }
}

$lines = New-Object System.Collections.Generic.List[string]

$lines.Add("=== Navaxi / StayFinder Demo Save Target Inspection ===")
$lines.Add("Root: $root")
$lines.Add("Generated: $(Get-Date)")
$lines.Add("")

foreach ($pattern in $patterns) {
  $lines.Add("")
  $lines.Add("============================================================")
  $lines.Add("PATTERN: $pattern")
  $lines.Add("============================================================")

  $matches = $files | Select-String -SimpleMatch -Pattern $pattern -Context 6,10

  if (-not $matches) {
    $lines.Add("No matches.")
    continue
  }

  foreach ($match in $matches) {
    $lines.Add("")
    $lines.Add("FILE: $($match.Path)")
    $lines.Add("LINE: $($match.LineNumber)")
    $lines.Add("MATCH: $($match.Line.Trim())")

    if ($match.Context.PreContext) {
      $lines.Add("--- before ---")
      foreach ($pre in $match.Context.PreContext) {
        $lines.Add($pre)
      }
    }

    $lines.Add("--- match ---")
    $lines.Add($match.Line)

    if ($match.Context.PostContext) {
      $lines.Add("--- after ---")
      foreach ($post in $match.Context.PostContext) {
        $lines.Add($post)
      }
    }

    $lines.Add("")
  }
}

$lines | Set-Content -Path $outFile -Encoding UTF8

Write-Host ""
Write-Host "Inspection complete."
Write-Host "Output file created:"
Write-Host $outFile
Write-Host ""
Write-Host "Open it with:"
Write-Host "notepad .\inspect-demo-save-target-output.txt"
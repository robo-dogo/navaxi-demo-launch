$ErrorActionPreference = "Stop"

$root = Get-Location
$outFile = Join-Path $root "inspect-admin-home-ui-target-output.txt"

$targets = @(
  "app\demo-admin\page.tsx",
  "app\demo-admin-hub\page.tsx",
  "app\demo-admin-listing\page.tsx",
  "app\demo-admin-listings\page.tsx",
  "components\DemoWorkspaceNav.tsx"
)

$patterns = @(
  "Control Room",
  "hubCards",
  "Listing Desk",
  "Lead Desk",
  "Analytics Board",
  "Business Briefing",
  "icon",
  "href:",
  "DemoWorkspaceNav",
  "Enter Section",
  "Admin Home",
  "Data Vault",
  "Create Listing",
  "Readiness Gate"
)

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

function Add-PatternContext($file, $pattern, $before = 12, $after = 35) {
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

$lines.Add("=== Admin Home UI Target Inspection ===")
$lines.Add("Root: $root")
$lines.Add("Generated: $(Get-Date)")

foreach ($relative in $targets) {
  $file = Join-Path $root $relative

  Add-Section "$relative top 180 lines"
  Add-FileRange $file 1 180

  foreach ($pattern in $patterns) {
    Add-Section "$relative :: pattern [$pattern]"
    Add-PatternContext $file $pattern
  }
}

$lines | Set-Content -Path $outFile -Encoding UTF8

Write-Host ""
Write-Host "Inspection complete."
Write-Host "Output file:"
Write-Host $outFile
Write-Host ""
Write-Host "Open it with:"
Write-Host "notepad .\inspect-admin-home-ui-target-output.txt"
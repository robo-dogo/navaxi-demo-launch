$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "force-demo-view-cards-interactive-$stamp.txt"
$file = Join-Path $root "app\globals.css"

"FORCE demo-view cards interactive" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing app\globals.css"
}

Copy-Item $file "$file.bak-force-demo-cards-interactive-$stamp" -Force
"BACKUP: $file.bak-force-demo-cards-interactive-$stamp" | Out-File $report -Append

$css = Get-Content -Raw -Path $file

$block = @'

/* =========================================================
   Navaxi Demo View Card Interaction Override
   Purpose:
   Some copied shell/demo helper code can apply inline preview styles:
   opacity: 0.28; filter: grayscale(...); pointer-events: none.
   For the customer-facing /demo-view browse journey, property cards
   must always remain visible and clickable.
   ========================================================= */

body.navaxi-demo-view-route .navaxi-demo-view-free-content button[aria-label^="Open"],
body.navaxi-demo-view-route .navaxi-demo-view-free-page button[aria-label^="Open"],
body.navaxi-demo-view-route .navaxi-demo-view-free-content article,
body.navaxi-demo-view-route .navaxi-demo-view-free-page article {
  opacity: 1 !important;
  filter: none !important;
  pointer-events: auto !important;
}

body.navaxi-demo-view-route .navaxi-demo-view-free-content button[aria-label^="Open"] *,
body.navaxi-demo-view-route .navaxi-demo-view-free-page button[aria-label^="Open"] *,
body.navaxi-demo-view-route .navaxi-demo-view-free-content article *,
body.navaxi-demo-view-route .navaxi-demo-view-free-page article * {
  pointer-events: auto !important;
}

body.navaxi-demo-view-route .navaxi-demo-view-free-content [style*="pointer-events: none"],
body.navaxi-demo-view-route .navaxi-demo-view-free-page [style*="pointer-events: none"] {
  opacity: 1 !important;
  filter: none !important;
  pointer-events: auto !important;
}

body.navaxi-demo-view-route .navaxi-demo-view-free-content [style*="grayscale"],
body.navaxi-demo-view-route .navaxi-demo-view-free-page [style*="grayscale"] {
  opacity: 1 !important;
  filter: none !important;
  pointer-events: auto !important;
}
'@

if ($css -notmatch "Navaxi Demo View Card Interaction Override") {
  Add-Content -Path $file -Value $block -Encoding UTF8
  "PATCHED: added demo-view card interaction override to globals.css" | Out-File $report -Append
} else {
  "SKIPPED: override already exists" | Out-File $report -Append
}

"" | Out-File $report -Append
"Post-check:" | Out-File $report -Append
Select-String -Path $file -Pattern 'Navaxi Demo View Card Interaction Override|pointer-events: auto|grayscale|aria-label\^="Open"' -Context 1,3 |
  Out-File $report -Append

Write-Host ""
Write-Host "Demo-view card interaction override complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-force-card-interaction.txt"
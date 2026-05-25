$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "fix-demo-browsing-continuity-target-$stamp.txt"
$file = Join-Path $root "components\DemoBrowsingContinuity.tsx"

"FIX DemoBrowsingContinuity target TypeScript error" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing components\DemoBrowsingContinuity.tsx"
}

Copy-Item $file "$file.bak-fix-target-$stamp" -Force
"BACKUP: $file.bak-fix-target-$stamp" | Out-File $report -Append

$content = Get-Content -Raw -Path $file
$original = $content

$content = $content.Replace(
  "propertyId: findPropertyId(target),",
  "propertyId: findPropertyId(target ?? null),"
)

if ($content -ne $original) {
  Set-Content -Path $file -Value $content -Encoding UTF8
  "PATCHED: findPropertyId(target) -> findPropertyId(target ?? null)" | Out-File $report -Append
} else {
  "NO CHANGE: expected line was not found." | Out-File $report -Append
}

Write-Host ""
Write-Host "DemoBrowsingContinuity target fix complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-scroll-unlock-2.txt"
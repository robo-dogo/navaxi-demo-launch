$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "fix-demo-lead-store-preferred-location-$stamp.txt"
$file = Join-Path $root "lib\demoLeadStore.ts"

"FIX demoLeadStore preferred_location TypeScript error" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing lib\demoLeadStore.ts"
}

Copy-Item $file "$file.bak-fix-demo-lead-store-preferred-location-$stamp" -Force
"BACKUP: $file.bak-fix-demo-lead-store-preferred-location-$stamp" | Out-File $report -Append

$content = Get-Content -Raw -Path $file
$original = $content

$content = $content.Replace(
  'payload.preferred_location',
  'payloadRecord["preferred_location"]'
)

if ($content -ne $original) {
  Set-Content -Path $file -Value $content -Encoding UTF8
  "PATCHED: payload.preferred_location -> payloadRecord[`"preferred_location`"]" | Out-File $report -Append
} else {
  "NO CHANGE: payload.preferred_location was not found." | Out-File $report -Append
}

Write-Host ""
Write-Host "preferred_location fix complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run build again:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-leadstore-2.txt"
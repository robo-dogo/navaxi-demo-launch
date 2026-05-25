$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"
if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "fix-demo-poster-type-unknown-$stamp.txt"
$file = Join-Path $root "app\demo-vault\page.tsx"

"FIX DemoPosterType unknown value" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing app\demo-vault\page.tsx"
}

Copy-Item $file "$file.bak-fix-demo-poster-type-unknown-$stamp" -Force
"BACKUP: $file.bak-fix-demo-poster-type-unknown-$stamp" | Out-File $report -Append

$content = Get-Content -Raw -Path $file

$content = $content.Replace(
  'type DemoPosterType = "regular" | "consultant" | "admin";',
  'type DemoPosterType = "regular" | "consultant" | "admin" | "unknown";'
)

Set-Content -Path $file -Value $content -Encoding UTF8

"PATCHED: DemoPosterType now allows unknown." | Out-File $report -Append

Write-Host ""
Write-Host "DemoPosterType unknown fix complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run build again:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-3.txt"
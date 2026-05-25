$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "fix-demo-lead-store-payload-$stamp.txt"
$file = Join-Path $root "lib\demoLeadStore.ts"

"FIX demoLeadStore payload TypeScript error" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing lib\demoLeadStore.ts"
}

Copy-Item $file "$file.bak-fix-demo-lead-store-payload-$stamp" -Force
"BACKUP: $file.bak-fix-demo-lead-store-payload-$stamp" | Out-File $report -Append

$content = Get-Content -Raw -Path $file
$original = $content

# Add a safe flexible object view before the failing leadInputToRow({ ... }) block.
# This is intentionally narrow: only where payload.customer_name is present.
if ($content -match "payload\.customer_name" -and $content -notmatch "const\s+payloadRecord\s*=\s*payload\s+as\s+Record<string,\s*unknown>;") {
  $content = [regex]::Replace(
    $content,
    "(\r?\n\s*)return\s+leadInputToRow\(\{",
    "`$1const payloadRecord = payload as Record<string, unknown>;`$1`$1return leadInputToRow({",
    1
  )

  "PATCHED: inserted payloadRecord cast before leadInputToRow." | Out-File $report -Append
}

# Replace only the known direct payload field reads from the failing block.
$replacements = @{
  "payload.customer_name" = 'payloadRecord["customer_name"]'
  "payload.name" = 'payloadRecord["name"]'
  "payload.phone" = 'payloadRecord["phone"]'
  "payload.contact" = 'payloadRecord["contact"]'
  "payload.requirement" = 'payloadRecord["requirement"]'
  "payload.need" = 'payloadRecord["need"]'
  "payload.budget" = 'payloadRecord["budget"]'
  "payload.location" = 'payloadRecord["location"]'
  "payload.city" = 'payloadRecord["city"]'
  "payload.area" = 'payloadRecord["area"]'
  "payload.source" = 'payloadRecord["source"]'
  "payload.status" = 'payloadRecord["status"]'
  "payload.notes" = 'payloadRecord["notes"]'
}

foreach ($key in $replacements.Keys) {
  if ($content.Contains($key)) {
    $content = $content.Replace($key, $replacements[$key])
    "PATCHED: $key -> $($replacements[$key])" | Out-File $report -Append
  }
}

if ($content -ne $original) {
  Set-Content -Path $file -Value $content -Encoding UTF8
  "DONE: lib\demoLeadStore.ts updated." | Out-File $report -Append
} else {
  "NO CHANGE: expected payload fields were not found or already patched." | Out-File $report -Append
}

Write-Host ""
Write-Host "demoLeadStore payload fix complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run build again:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-leadstore.txt"
$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "fix-demo-lead-store-assigned-fields-$stamp.txt"
$file = Join-Path $root "lib\demoLeadStore.ts"

"FIX demoLeadStore remaining payload field TypeScript errors" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing lib\demoLeadStore.ts"
}

Copy-Item $file "$file.bak-fix-demo-lead-store-assigned-fields-$stamp" -Force
"BACKUP: $file.bak-fix-demo-lead-store-assigned-fields-$stamp" | Out-File $report -Append

$content = Get-Content -Raw -Path $file
$original = $content

$replacements = @{
  "payload.assigned_to" = 'payloadRecord["assigned_to"]'
  "payload.assignedConsultant" = 'payloadRecord["assignedConsultant"]'
  "payload.agent" = 'payloadRecord["agent"]'
  "payload.email" = 'payloadRecord["email"]'
  "payload.message" = 'payloadRecord["message"]'
  "payload.created_at" = 'payloadRecord["created_at"]'
  "payload.createdAt" = 'payloadRecord["createdAt"]'
  "payload.updated_at" = 'payloadRecord["updated_at"]'
  "payload.updatedAt" = 'payloadRecord["updatedAt"]'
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
  "NO CHANGE: listed payload fields were not found." | Out-File $report -Append
}

# Report any remaining direct payload.field reads so we can catch them fast.
"" | Out-File $report -Append
"Remaining direct payload.* reads:" | Out-File $report -Append
$remaining = Select-String -Path $file -Pattern 'payload\.[A-Za-z_][A-Za-z0-9_]*' -AllMatches
if ($remaining) {
  $remaining | ForEach-Object {
    "LINE $($_.LineNumber): $($_.Line.Trim())" | Out-File $report -Append
  }
} else {
  "None found." | Out-File $report -Append
}

Write-Host ""
Write-Host "assigned fields fix complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run build again:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-leadstore-3.txt"
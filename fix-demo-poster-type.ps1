$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"
if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "fix-demo-poster-type-$stamp.txt"
$file = Join-Path $root "app\demo-vault\page.tsx"

"FIX DemoPosterType BUILD ERROR" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing app\demo-vault\page.tsx"
}

Copy-Item $file "$file.bak-fix-demo-poster-type-$stamp" -Force
"BACKUP: $file.bak-fix-demo-poster-type-$stamp" | Out-File $report -Append

$content = Get-Content -Raw -Path $file

if ($content -match "type\s+DemoPosterType\s*=") {
  "SKIPPED: DemoPosterType already exists." | Out-File $report -Append
} else {
  $typeLine = 'type DemoPosterType = "regular" | "consultant" | "admin";'

  # Insert after "use client"; if present.
  if ($content -match '"use client";') {
    $content = $content.Replace(
      '"use client";',
      '"use client";' + "`r`n`r`n" + $typeLine
    )
  } else {
    # Otherwise insert before first import.
    $content = $typeLine + "`r`n`r`n" + $content
  }

  Set-Content -Path $file -Value $content -Encoding UTF8
  "PATCHED: Added DemoPosterType union type." | Out-File $report -Append
}

Write-Host ""
Write-Host "DemoPosterType fix complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run build again:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-2.txt"
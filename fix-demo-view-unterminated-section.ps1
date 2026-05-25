$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "fix-demo-view-unterminated-section-$stamp.txt"
$file = Join-Path $root "app\demo-view\page.tsx"

"FIX demo-view unterminated hero section tag" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing app\demo-view\page.tsx"
}

Copy-Item $file "$file.bak-fix-unterminated-section-$stamp" -Force
"BACKUP: $file.bak-fix-unterminated-section-$stamp" | Out-File $report -Append

$content = Get-Content -Raw -Path $file
$original = $content

# Repair the broken hero opening tag caused by the previous source-level insertion.
# It should become:
# <section className="relative h-[56svh] min-h-[22rem] overflow-visible bg-slate-950">
$content = [regex]::Replace(
  $content,
  '<section\s+className="relative\s+h-\[56svh\]\s*(?=\r?\n\s*<img)',
  '<section className="relative h-[56svh] min-h-[22rem] overflow-visible bg-slate-950">',
  1
)

# Also repair if the malformed string has trailing whitespace before the img tag.
$content = [regex]::Replace(
  $content,
  '<section\s+className="relative\s+h-\[56svh\]\s+<img',
  '<section className="relative h-[56svh] min-h-[22rem] overflow-visible bg-slate-950">`r`n          <img',
  1
)

if ($content -ne $original) {
  Set-Content -Path $file -Value $content -Encoding UTF8
  "PATCHED: repaired broken <section className=`"relative h-[56svh]...`"> tag." | Out-File $report -Append
} else {
  "NO CHANGE: expected broken section pattern not found." | Out-File $report -Append
  "" | Out-File $report -Append
  "Nearby h-[56svh] lines:" | Out-File $report -Append
  Select-String -Path $file -Pattern 'h-\[56svh\]' -Context 3,5 | Out-File $report -Append
}

Write-Host ""
Write-Host "demo-view unterminated section fix complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-section-fix.txt"
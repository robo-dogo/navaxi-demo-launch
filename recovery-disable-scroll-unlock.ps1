$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "recovery-disable-scroll-unlock-$stamp.txt"
$layoutFile = Join-Path $root "app\layout.tsx"
$globalsFile = Join-Path $root "app\globals.css"

"RECOVERY: Disable DemoViewScrollUnlock" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append

if (!(Test-Path $layoutFile)) {
  throw "Missing app\layout.tsx"
}

Copy-Item $layoutFile "$layoutFile.bak-recovery-disable-scroll-unlock-$stamp" -Force
$layout = Get-Content -Raw -Path $layoutFile

$layout = [regex]::Replace(
  $layout,
  'import\s+DemoViewScrollUnlock\s+from\s+["'']@/components/DemoViewScrollUnlock["''];\s*',
  ''
)

$layout = [regex]::Replace(
  $layout,
  '\s*<DemoViewScrollUnlock\s*/>',
  ''
)

Set-Content -Path $layoutFile -Value $layout -Encoding UTF8
"PATCHED: Removed DemoViewScrollUnlock import/mount from app\layout.tsx" | Out-File $report -Append

# Leave component file as backup/code, but make it inert if imported accidentally later.
$helperFile = Join-Path $root "components\DemoViewScrollUnlock.tsx"
if (Test-Path $helperFile) {
  Copy-Item $helperFile "$helperFile.bak-recovery-disable-scroll-unlock-$stamp" -Force

  @'
"use client";

export default function DemoViewScrollUnlock() {
  return null;
}
'@ | Set-Content -Path $helperFile -Encoding UTF8

  "PATCHED: DemoViewScrollUnlock made inert." | Out-File $report -Append
}

# Remove the heavy CSS block from last scroll patch if present.
if (Test-Path $globalsFile) {
  Copy-Item $globalsFile "$globalsFile.bak-recovery-disable-scroll-unlock-$stamp" -Force
  $globals = Get-Content -Raw -Path $globalsFile

  $globals = [regex]::Replace(
    $globals,
    '(?s)\r?\n?/\* =========================================================\s*Navaxi Demo View Free Scroll.*?scroll-snap-align:\s*none !important;\s*\}\s*',
    ''
  )

  Set-Content -Path $globalsFile -Value $globals -Encoding UTF8
  "PATCHED: Removed heavy Demo View Free Scroll CSS block if present." | Out-File $report -Append
}

Write-Host ""
Write-Host "Recovery patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Now stop dev server with Ctrl+C, then run:"
Write-Host "npm run dev"
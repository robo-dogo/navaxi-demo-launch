$ErrorActionPreference = "Stop"

$root = Get-Location
$shellFile = Join-Path $root "app\shellpage\page.tsx"
$cssFile = Join-Path $root "app\globals.css"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$shellBackup = Join-Path $outDir "shellpage-before-rollback-desktop-width-$stamp.tsx"
$cssBackup = Join-Path $outDir "globals-before-rollback-desktop-width-$stamp.css"
$buildOut = Join-Path $outDir "rollback-desktop-width-build-$stamp.txt"

Copy-Item -LiteralPath $shellFile -Destination $shellBackup
Copy-Item -LiteralPath $cssFile -Destination $cssBackup

$shell = Get-Content -LiteralPath $shellFile -Raw
$css = Get-Content -LiteralPath $cssFile -Raw

# 1) Remove only the marker class added in the last width experiment.
$shell = $shell.Replace(
  'className="shellpage-chatbot-screen-width mx-auto h-full min-h-0 w-full max-w-6xl"',
  'className="mx-auto h-full min-h-0 w-full max-w-6xl"'
)

# 2) Remove only the desktop width override block added in the last patch.
$css = [regex]::Replace(
  $css,
  '(?s)\r?\n/\* Shellpage true desktop width lock\..*?@media \(min-width: 1200px\) and \(hover: hover\) and \(pointer: fine\) \{\s*\.shellpage-chatbot-screen-width \{\s*max-width: 80rem !important;\s*\}\s*\}\s*',
  "`r`n",
  1
)

Set-Content -LiteralPath $shellFile -Value $shell -Encoding UTF8
Set-Content -LiteralPath $cssFile -Value $css -Encoding UTF8

npm run build *> $buildOut
$code = $LASTEXITCODE

Write-Host ""
Write-Host "Shell backup:"
Write-Host $shellBackup
Write-Host ""
Write-Host "CSS backup:"
Write-Host $cssBackup
Write-Host ""
Write-Host "Build output:"
Write-Host $buildOut
Write-Host ""

if ($code -ne 0) {
  Write-Host "Build failed. Send the build output file."
  exit $code
}

Write-Host "Rollback complete. Last desktop-width experiment removed. Build green."
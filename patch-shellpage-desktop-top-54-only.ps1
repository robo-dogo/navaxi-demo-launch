$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\globals.css"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "globals-before-desktop-top-54-only-$stamp.css"
$buildOut = Join-Path $outDir "desktop-top-54-only-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# Desktop-only correction.
# Restore desktop chatbot screen top to 54px.
# Keep existing desktop bottom value untouched.
$content = [regex]::Replace(
  $content,
  '(@media \(min-width: 1081px\) \{\s*\.shellpage-chatbot-screen \{\s*)top:\s*[^;]+;',
  '${1}top: 54px !important;',
  1
)

Set-Content -LiteralPath $file -Value $content -Encoding UTF8

npm run build *> $buildOut
$code = $LASTEXITCODE

Write-Host ""
Write-Host "Backup:"
Write-Host $backup
Write-Host ""
Write-Host "Build output:"
Write-Host $buildOut
Write-Host ""

if ($code -ne 0) {
  Write-Host "Build failed. Send the build output file."
  exit $code
}

Write-Host "Desktop chatbot screen top restored to 54px only. Build green."
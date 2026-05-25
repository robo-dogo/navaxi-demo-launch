$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\globals.css"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "globals-before-desktop-pointer-fine-$stamp.css"
$buildOut = Join-Path $outDir "desktop-pointer-fine-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

$content = $content.Replace(
  '@media (min-width: 1200px) {
  .shellpage-chatbot-screen {
    top: 54px !important;
    margin-bottom: 44px !important;
  }
}',
  '@media (min-width: 1200px) and (hover: hover) and (pointer: fine) {
  .shellpage-chatbot-screen {
    top: 54px !important;
    margin-bottom: 44px !important;
  }
}'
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

Write-Host "Desktop override restricted to mouse/trackpad desktop only. Build green."
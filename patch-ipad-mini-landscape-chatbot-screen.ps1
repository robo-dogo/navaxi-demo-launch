$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\globals.css"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "globals-before-ipad-mini-landscape-$stamp.css"
$buildOut = Join-Path $outDir "ipad-mini-landscape-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

$old = @'
@media (min-width: 1000px) and (max-width: 1080px) and (orientation: landscape) {
  .shellpage-chatbot-screen {
    top: 54px !important;
    bottom: 70px !important;
    margin-bottom: 9px !important;
  }
}
'@

$new = @'
@media (min-width: 1000px) and (max-width: 1080px) and (orientation: landscape) {
  .shellpage-chatbot-screen {
    top: 104px !important;
    bottom: 70px !important;
    margin-bottom: 9px !important;
    padding-left: 12px !important;
    padding-right: 12px !important;
  }
}
'@

if (-not $content.Contains($old)) {
  throw "Could not find the existing iPad Mini landscape media query. Stop before patching."
}

$content = $content.Replace($old, $new)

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

Write-Host "iPad Mini landscape chatbot screen updated. Build green."
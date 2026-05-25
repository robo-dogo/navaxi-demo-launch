$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\globals.css"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "globals-before-ipad-pro-mb-44-only-$stamp.css"
$buildOut = Join-Path $outDir "ipad-pro-mb-44-only-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

$block = @'

/* Shellpage iPad Pro landscape only.
   Only adjust chatbot screen margin-bottom. */
@media (min-width: 1081px) and (max-width: 1366px) and (orientation: landscape) and (hover: none) and (pointer: coarse) {
  .shellpage-chatbot-screen {
    margin-bottom: 44px !important;
  }
}
'@

if ($content -notmatch "Shellpage iPad Pro landscape only") {
  $content = $content.TrimEnd() + "`r`n" + $block + "`r`n"
} else {
  $content = [regex]::Replace(
    $content,
    '(?s)/\* Shellpage iPad Pro landscape only\..*?@media \(min-width: 1081px\).*?\}\s*\}',
    $block.Trim(),
    1
  ) + "`r`n"
}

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

Write-Host "iPad Pro landscape margin-bottom 44px applied only. Build green."
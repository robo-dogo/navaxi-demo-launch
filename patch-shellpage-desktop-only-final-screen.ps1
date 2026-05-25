$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\globals.css"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "globals-before-desktop-only-final-screen-$stamp.css"
$buildOut = Join-Path $outDir "desktop-only-final-screen-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

$block = @'

/* Shellpage true desktop final override.
   Do not affect mobile, tablet, or iPad Mini bands. */
@media (min-width: 1200px) {
  .shellpage-chatbot-screen {
    top: 54px !important;
    margin-bottom: 44px !important;
  }
}
'@

if ($content -notmatch "Shellpage true desktop final override") {
  $content = $content.TrimEnd() + "`r`n" + $block + "`r`n"
} else {
  $content = [regex]::Replace(
    $content,
    '(?s)/\* Shellpage true desktop final override\..*?@media \(min-width: 1200px\) \{.*?\n\}',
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

Write-Host "Desktop-only chatbot screen override applied. Build green."
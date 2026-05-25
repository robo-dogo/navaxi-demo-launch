$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\globals.css"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "globals-before-desktop-ipadpro-bottom-23-$stamp.css"
$buildOut = Join-Path $outDir "desktop-ipadpro-bottom-23-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

$block = @'

/* Shellpage desktop + iPad Pro landscape correction.
   Keep top aligned to 104px and outer bottom aligned to 23px. */
@media (min-width: 1081px) {
  .shellpage-chatbot-screen {
    top: 104px !important;
    bottom: 23px !important;
  }
}
'@

if ($content -notmatch "Shellpage desktop \+ iPad Pro landscape correction") {
  $content = $content.TrimEnd() + "`r`n" + $block + "`r`n"
} else {
  $content = [regex]::Replace(
    $content,
    '(?s)/\* Shellpage desktop \+ iPad Pro landscape correction\..*?@media \(min-width: 1081px\) \{.*?\n\}',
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

Write-Host "Desktop + iPad Pro landscape chatbot screen corrected: top 104px, bottom 23px. Build green."
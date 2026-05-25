$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\globals.css"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "globals-before-transition-band-104-$stamp.css"
$buildOut = Join-Path $outDir "transition-band-104-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

$block = @'

/* Shellpage tablet-to-desktop transition band.
   Keeps chatbot screen stable around the breakpoint danger zone. */
@media (min-width: 758px) and (max-width: 999px) {
  .shellpage-chatbot-screen {
    top: 104px !important;
    margin-bottom: 24px !important;
  }
}
'@

if ($content -notmatch "Shellpage tablet-to-desktop transition band") {
  $content = $content.TrimEnd() + "`r`n" + $block + "`r`n"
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

Write-Host "Transition band patched: 758px-999px uses top 104px and margin-bottom 24px. Build green."
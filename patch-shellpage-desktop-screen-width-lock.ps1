$ErrorActionPreference = "Stop"

$root = Get-Location
$shellFile = Join-Path $root "app\shellpage\page.tsx"
$cssFile = Join-Path $root "app\globals.css"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$shellBackup = Join-Path $outDir "shellpage-before-desktop-screen-width-lock-$stamp.tsx"
$cssBackup = Join-Path $outDir "globals-before-desktop-screen-width-lock-$stamp.css"
$buildOut = Join-Path $outDir "desktop-screen-width-lock-build-$stamp.txt"

Copy-Item -LiteralPath $shellFile -Destination $shellBackup
Copy-Item -LiteralPath $cssFile -Destination $cssBackup

$shell = Get-Content -LiteralPath $shellFile -Raw

# Add marker class only to the chatbot screen width wrapper.
# Do not touch the promptbar wrapper.
$old = 'className="mx-auto h-full min-h-0 w-full max-w-6xl"'
$new = 'className="shellpage-chatbot-screen-width mx-auto h-full min-h-0 w-full max-w-6xl"'

if ($shell.Contains($new)) {
  Write-Host "Marker class already exists. Skipping JSX marker patch."
} elseif ($shell.Contains($old)) {
  $shell = $shell.Replace($old, $new)
} else {
  throw "Could not find chatbot screen width wrapper. Stop before patching."
}

Set-Content -LiteralPath $shellFile -Value $shell -Encoding UTF8

$css = Get-Content -LiteralPath $cssFile -Raw

$block = @'

/* Shellpage true desktop width lock.
   Desktop/mouse only. Does not affect mobile, tablet, or iPad touch views. */
@media (min-width: 1200px) and (hover: hover) and (pointer: fine) {
  .shellpage-chatbot-screen-width {
    max-width: 80rem !important;
  }
}
'@

if ($css -notmatch "Shellpage true desktop width lock") {
  $css = $css.TrimEnd() + "`r`n" + $block + "`r`n"
}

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

Write-Host "Desktop-only chatbot screen width widened to max-w-7xl equivalent. Build green."
$ErrorActionPreference = "Stop"

$root = Get-Location
$shellFile = Join-Path $root "app\shellpage\page.tsx"
$cssFile = Join-Path $root "app\globals.css"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$shellBackup = Join-Path $outDir "shellpage-before-edge-photo-grid-$stamp.tsx"
$cssBackup = Join-Path $outDir "globals-before-edge-photo-grid-$stamp.css"
$buildOut = Join-Path $outDir "shellpage-edge-photo-grid-build-$stamp.txt"

Copy-Item -LiteralPath $shellFile -Destination $shellBackup
Copy-Item -LiteralPath $cssFile -Destination $cssBackup

$shell = Get-Content -LiteralPath $shellFile -Raw
$css = Get-Content -LiteralPath $cssFile -Raw

# Add marker class to every Instagram-style Browse grid in shellpage.
# This affects the chatbot Browse grid and the regular page-canvas Browse grid.
$oldClass = 'className="grid grid-cols-3 gap-[2px] sm:gap-[6px] lg:grid-cols-5 lg:gap-2"'
$newClass = 'className="navaxi-mobile-edge-photo-grid grid grid-cols-3 gap-[2px] sm:gap-[6px] lg:grid-cols-5 lg:gap-2"'

if (-not $shell.Contains($oldClass) -and -not $shell.Contains("navaxi-mobile-edge-photo-grid")) {
  throw "Could not find shellpage Instagram grid class. Stop before patching."
}

$shell = $shell.Replace($oldClass, $newClass)

Set-Content -LiteralPath $shellFile -Value $shell -Encoding UTF8

$cssBlock = @'

/* Navaxi shellpage Browse photo grid:
   mobile/tablet edge-to-edge photo feed.
   Desktop resets to normal contained layout. */
@media (max-width: 1023px) {
  .navaxi-mobile-edge-photo-grid {
    position: relative;
    left: 50%;
    width: 100vw;
    transform: translateX(-50%);
  }
}

@media (min-width: 1024px) {
  .navaxi-mobile-edge-photo-grid {
    left: auto;
    width: auto;
    transform: none;
  }
}
'@

if ($css -notmatch "Navaxi shellpage Browse photo grid") {
  $css = $css.TrimEnd() + "`r`n" + $cssBlock + "`r`n"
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

Write-Host "Mobile/tablet Browse photo grid made edge-to-edge. Build green."
$ErrorActionPreference = "Stop"

$root = Get-Location
$shellFile = Join-Path $root "app\shellpage\page.tsx"
$cssFile = Join-Path $root "app\globals.css"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$shellBackup = Join-Path $outDir "shellpage-before-ipad-mini-$stamp.tsx"
$cssBackup = Join-Path $outDir "globals-before-ipad-mini-$stamp.css"
$buildOut = Join-Path $outDir "ipad-mini-exception-build-$stamp.txt"

Copy-Item -LiteralPath $shellFile -Destination $shellBackup
Copy-Item -LiteralPath $cssFile -Destination $cssBackup

$shell = Get-Content -LiteralPath $shellFile -Raw

# Add one marker class to the chatbot screen fixed section only.
# Do not alter existing top/bottom/mb values.
$oldShellClass = 'className="fixed inset-x-0 top-[104px] bottom-[calc(3.45rem-18px)] z-40 mx-auto mb-[22px] w-full px-3 md:top-[54px] md:bottom-[calc(3.65rem-18px)] md:mb-0 lg:top-[54px] lg:bottom-[calc(5.55rem-18px)] lg:mb-0 lg:px-6"'

$newShellClass = 'className="shellpage-chatbot-screen fixed inset-x-0 top-[104px] bottom-[calc(3.45rem-18px)] z-40 mx-auto mb-[22px] w-full px-3 md:top-[54px] md:bottom-[calc(3.65rem-18px)] md:mb-0 lg:top-[54px] lg:bottom-[calc(5.55rem-18px)] lg:mb-0 lg:px-6"'

if (-not $shell.Contains($oldShellClass)) {
  throw "Could not find exact chatbot screen section class. Stop before patching."
}

$shell = $shell.Replace($oldShellClass, $newShellClass)

Set-Content -LiteralPath $shellFile -Value $shell -Encoding UTF8

$css = Get-Content -LiteralPath $cssFile -Raw

$ipadCss = @'

/* Shellpage compact tablet exceptions.
   Keep locked shell behavior untouched everywhere else. */
@media (min-width: 768px) and (max-width: 820px) and (orientation: portrait) {
  .shellpage-chatbot-screen {
    top: 104px !important;
    bottom: 40px !important;
    margin-bottom: 24px !important;
  }
}

@media (min-width: 1000px) and (max-width: 1080px) and (orientation: landscape) {
  .shellpage-chatbot-screen {
    top: 54px !important;
    bottom: 70px !important;
    margin-bottom: 9px !important;
  }
}
'@

if ($css -notmatch "Shellpage compact tablet exceptions") {
  $css = $css.TrimEnd() + "`r`n" + $ipadCss + "`r`n"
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

Write-Host "iPad Mini exception applied. Build green."
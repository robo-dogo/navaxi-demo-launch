$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-tablet-desktop-screen-height-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-tablet-desktop-screen-height-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

$old = 'className="fixed inset-x-0 top-[104px] bottom-[calc(3.45rem-18px)] z-40 mx-auto mb-[22px] w-full px-3 md:top-[53px] md:bottom-[calc(3.65rem-18px)] md:mb-0 lg:top-[104px] lg:bottom-[calc(5.55rem-18px)] lg:mb-[22px] lg:px-6"'

$new = 'className="fixed inset-x-0 top-[104px] bottom-[calc(3.45rem-18px)] z-40 mx-auto mb-[22px] w-full px-3 md:top-[54px] md:bottom-[calc(3.65rem-18px)] md:mb-0 lg:top-[54px] lg:bottom-[calc(5.55rem-18px)] lg:mb-0 lg:px-6"'

if (-not $content.Contains($old)) {
  throw "Could not find exact chatbot screen section class. Stop before patching."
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

Write-Host "Tablet + desktop chatbot screen height values applied. Build green."
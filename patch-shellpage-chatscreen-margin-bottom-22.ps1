$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-chatscreen-mb-22-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-chatscreen-mb-22-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# Target only the z-40 chatbot screen fixed section.
# Adds the DevTools-tested margin-bottom: 22px equivalent.
$pattern = 'className="fixed inset-x-0 top-\[104px\] bottom-\[calc\(3\.45rem-18px\)\] z-40 mx-auto w-full px-3 md:top-\[104px\] md:bottom-\[calc\(3\.65rem-18px\)\] lg:top-\[104px\] lg:bottom-\[calc\(5\.55rem-18px\)\] lg:px-6"'

$replacement = 'className="fixed inset-x-0 top-[104px] bottom-[calc(3.45rem-18px)] z-40 mx-auto mb-[22px] w-full px-3 md:top-[104px] md:bottom-[calc(3.65rem-18px)] lg:top-[104px] lg:bottom-[calc(5.55rem-18px)] lg:px-6"'

if (-not [regex]::IsMatch($content, $pattern)) {
  throw "Could not find the exact chatbot screen section class. Stop before patching."
}

$content = [regex]::Replace($content, $pattern, $replacement, 1)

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

Write-Host "Chatbot screen margin-bottom 22px applied. Build green."
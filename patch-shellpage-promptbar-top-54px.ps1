$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-promptbar-top-54px-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-promptbar-top-54px-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

$content = $content.Replace(
  'top-[55px] z-50 mx-auto w-full max-w-6xl px-3 md:top-[55px]',
  'top-[54px] z-50 mx-auto w-full max-w-6xl px-3 md:top-[54px]'
)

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

Write-Host "Promptbar mobile/tablet top changed from 55px to 54px. Build green."
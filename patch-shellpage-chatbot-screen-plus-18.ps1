$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-chatbot-screen-plus-18-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-chatbot-screen-plus-18-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Increase the overall chatbot screen length by 18px from the bottom side.
#    This targets the chatbot screen fixed panel, not the promptbar.
$content = $content.Replace(
  'bottom-[3.35rem]',
  'bottom-[calc(3.35rem-18px)]'
)

$content = $content.Replace(
  'md:bottom-[3.45rem]',
  'md:bottom-[calc(3.45rem-18px)]'
)

$content = $content.Replace(
  'lg:bottom-[5.6rem]',
  'lg:bottom-[calc(5.6rem-18px)]'
)

# Fallbacks in case current file has the later tuned values.
$content = $content.Replace(
  'bottom-[3.45rem]',
  'bottom-[calc(3.45rem-18px)]'
)

$content = $content.Replace(
  'md:bottom-[3.65rem]',
  'md:bottom-[calc(3.65rem-18px)]'
)

$content = $content.Replace(
  'lg:bottom-[5.55rem]',
  'lg:bottom-[calc(5.55rem-18px)]'
)

# 2) Remove the inner desktop bottom reserve that was reducing chatbot screen visibility.
$content = $content.Replace(
  'lg:border-b-[74px] lg:border-slate-950',
  'lg:border-b-0'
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

Write-Host "Chatbot screen increased by 18px and inner bottom reserve removed. Build green."
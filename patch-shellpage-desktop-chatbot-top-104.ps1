$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-desktop-chatbot-top-104-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-desktop-chatbot-top-104-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# Only target the z-40 chatbot screen fixed panel.
# Do not touch the z-50 promptbar.
$content = [regex]::Replace(
  $content,
  '(className="fixed inset-x-0 top-\[[^\]]+\] bottom-\[[^\]]+\] z-40[^"]*?)lg:top-\[[^\]]+\]',
  '${1}lg:top-[104px]',
  1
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

Write-Host "Desktop chatbot screen top set to 104px. Build green."
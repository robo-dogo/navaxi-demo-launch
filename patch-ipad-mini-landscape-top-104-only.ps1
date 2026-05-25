$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\globals.css"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "globals-before-ipad-mini-landscape-top-104-only-$stamp.css"
$buildOut = Join-Path $outDir "ipad-mini-landscape-top-104-only-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# iPad Mini landscape only: force chatbot screen top to 104px.
# No bottom/margin/padding/promptbar/desktop/mobile changes.
$content = [regex]::Replace(
  $content,
  '(@media \(min-width: 1000px\) and \(max-width: 1080px\) and \(orientation: landscape\) \{\s*\.shellpage-chatbot-screen \{\s*)top:\s*[^;]+;',
  '${1}top: 104px !important;',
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

Write-Host "iPad Mini landscape top set to 104px only. Build green."
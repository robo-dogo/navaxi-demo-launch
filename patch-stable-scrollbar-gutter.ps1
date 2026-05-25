$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\globals.css"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "globals-before-scrollbar-gutter-$stamp.css"
$buildOut = Join-Path $outDir "scrollbar-gutter-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

if ($content -notmatch "scrollbar-gutter") {
  $content = $content -replace "html\s*\{([^}]*)\}", "html {`n  scroll-behavior: smooth;`n  scrollbar-gutter: stable;`n}"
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

Write-Host "Scrollbar gutter stabilized. Build green."
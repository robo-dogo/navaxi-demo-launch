$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "components\Navbar.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "navbar-before-mobile-dock-blue-strip-$stamp.tsx"
$buildOut = Join-Path $outDir "mobile-dock-blue-strip-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

$old = 'className="stayfinder-floating-navbar fixed inset-x-0 bottom-0 z-50 border-t border-white/20 bg-slate-950/92 px-1 py-1 shadow-2xl backdrop-blur-xl lg:hidden"'

$new = 'className="stayfinder-floating-navbar fixed inset-x-0 bottom-0 z-50 border-0 bg-transparent px-1 py-1 shadow-none backdrop-blur-0 lg:hidden"'

if (-not $content.Contains($old)) {
  throw "Could not find mobile/tablet business dock class. Stop before patching."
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

Write-Host "Mobile/tablet business dock blue strip removed. Build green."
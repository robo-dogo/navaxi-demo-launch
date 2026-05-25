$ErrorActionPreference = "Stop"

$root = Get-Location
$files = @(
  (Join-Path $root "components\Navbar.tsx"),
  (Join-Path $root "app\shellpage\page.tsx")
)

$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$buildOut = Join-Path $outDir "navaxi-visible-branding-build-$stamp.txt"

foreach ($file in $files) {
  if (-not (Test-Path $file)) {
    throw "Missing file: $file"
  }

  $name = Split-Path $file -Leaf
  $backup = Join-Path $outDir "$name-before-navaxi-branding-$stamp.bak"
  Copy-Item -LiteralPath $file -Destination $backup

  $content = Get-Content -LiteralPath $file -Raw

  # Visible brand text only. Lowercase CSS marker classes like stayfinder-* are intentionally untouched.
  $content = $content.Replace("StayFinder", "Navaxi AI")
  $content = $content.Replace("stay finder", "Navaxi AI")
  $content = $content.Replace("Stay Finder", "Navaxi AI")

  # Demo/formal naming touchpoints.
  $content = $content.Replace(
    "AI Real Estate Platform",
    "Navaxi AI Real Estate Solutions"
  )

  Set-Content -LiteralPath $file -Value $content -Encoding UTF8

  Write-Host "Patched visible branding in:"
  Write-Host $file
  Write-Host "Backup:"
  Write-Host $backup
  Write-Host ""
}

npm run build *> $buildOut
$code = $LASTEXITCODE

Write-Host ""
Write-Host "Build output:"
Write-Host $buildOut
Write-Host ""

if ($code -ne 0) {
  Write-Host "Build failed. Send the build output file."
  exit $code
}

Write-Host "Visible branding updated to Navaxi AI. Build green."
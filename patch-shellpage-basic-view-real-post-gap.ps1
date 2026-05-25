$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-basic-view-real-post-gap-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-basic-view-real-post-gap-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# Basic View regular page:
# The grey separator is visible, but posts still touch.
# Add actual card margin on regular-surface posts.

$old = 'surface === "regular" ? "min-h-[calc(100svh-5.25rem)]'
$new = 'surface === "regular" ? "mb-10 min-h-[calc(100svh-5.25rem)]'

if (-not $content.Contains($old) -and -not $content.Contains($new)) {
  throw "Could not find Basic View regular article class. Stop before patching."
}

$content = $content.Replace($old, $new)

# Also add a little top breathing room to the regular Basic View feed if it is not already there.
$content = $content.Replace(
  'surface === "regular" ? "min-h-screen bg-slate-200 pb-10"',
  'surface === "regular" ? "min-h-screen bg-slate-200 pb-12 pt-4"'
)

Set-Content -LiteralPath $file -Value $content -Encoding UTF8

cmd /c "npm run build > `"$buildOut`" 2>&1"
$code = $LASTEXITCODE

Write-Host ""
Write-Host "Backup:"
Write-Host $backup
Write-Host ""
Write-Host "Build output:"
Write-Host $buildOut
Write-Host ""

if ($code -ne 0) {
  Write-Host "Build failed. Open/send the build output file:"
  Write-Host $buildOut
  exit $code
}

Write-Host "Basic View post spacing patched. Build green."
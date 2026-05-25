$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-remove-3dmap-action-row-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-remove-3dmap-action-row-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# Remove only the "View in 3D Map" button from the Property Detail top action row.
# The separate slim "View in Map" section under Details remains untouched.
$view3dButtonPattern = '(?s)\s*<button type="button" className=`\$\{dark \? "bg-white/8 text-white ring-white/10 hover:bg-white/12" : "bg-white text-slate-950 ring-slate-200 hover:bg-slate-50"\} shrink-0 rounded-full px-4 py-2\.5 text-xs font-black shadow-sm ring-1 transition active:scale-95`>\s*View in 3D Map\s*</button>'

if ([regex]::IsMatch($content, $view3dButtonPattern)) {
  $content = [regex]::Replace($content, $view3dButtonPattern, "", 1)
} else {
  Write-Host "Exact View in 3D Map action-row button not found. Trying fallback."

  $fallbackPattern = '(?s)\s*<button[^>]*>\s*View in 3D Map\s*</button>'
  if ([regex]::IsMatch($content, $fallbackPattern)) {
    $content = [regex]::Replace($content, $fallbackPattern, "", 1)
  } else {
    throw "Could not find View in 3D Map action-row button. Stop before patching."
  }
}

# Make sure Contact Owner remains the far-right green action after Use AI.
$content = $content.Replace(
  '<button type="button" className="shrink-0 rounded-full bg-emerald-400 px-4 py-2.5 text-xs font-black text-slate-950 shadow-sm">
              Contact Owner
            </button>',
  '<button type="button" className="shrink-0 rounded-full bg-emerald-400 px-4 py-2.5 text-xs font-black text-slate-950 shadow-sm">
              Contact Owner
            </button>'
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

Write-Host "Property Detail action row fixed. Build green."
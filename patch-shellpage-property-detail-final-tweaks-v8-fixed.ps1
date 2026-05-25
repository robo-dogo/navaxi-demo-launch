$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-property-detail-final-tweaks-v8-fixed-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-property-detail-final-tweaks-v8-fixed-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Remove the stray separator/mojibake between area and location in the hero overlay.
# Safe regex: targets the JSX expression instead of hardcoding the broken character.
$areaLocationPattern = '\{safeText\(selectedProperty\.area\)\s*\|\|\s*"Area pending"\}.*?\{safeText\(selectedProperty\.location\)\s*\|\|\s*safeText\(selectedProperty\.city\)\s*\|\|\s*"Location pending"\}'
$areaLocationReplacement = '{safeText(selectedProperty.area) || "Area pending"} {safeText(selectedProperty.location) || safeText(selectedProperty.city) || "Location pending"}'

if ([regex]::IsMatch($content, $areaLocationPattern)) {
  $content = [regex]::Replace($content, $areaLocationPattern, $areaLocationReplacement, 1)
} else {
  Write-Host "Area/location hero overlay pattern not found. Continuing."
}

# 2) Reorder the action row:
# Like / Share / Save / spacer / Use AI / View in 3D Map / Contact Owner
$oldActionTail = @'
            <div className="min-w-3 flex-1" />

            <button type="button" className="shrink-0 rounded-full bg-emerald-400 px-4 py-2.5 text-xs font-black text-slate-950 shadow-sm">
              Contact Owner
            </button>
            <button type="button" className={`${dark ? "bg-white/8 text-white ring-white/10 hover:bg-white/12" : "bg-white text-slate-950 ring-slate-200 hover:bg-slate-50"} shrink-0 rounded-full px-4 py-2.5 text-xs font-black shadow-sm ring-1 transition active:scale-95`}>
              Use AI
            </button>
            <button type="button" className={`${dark ? "bg-white/8 text-white ring-white/10 hover:bg-white/12" : "bg-white text-slate-950 ring-slate-200 hover:bg-slate-50"} shrink-0 rounded-full px-4 py-2.5 text-xs font-black shadow-sm ring-1 transition active:scale-95`}>
              View in 3D Map
            </button>
'@

$newActionTail = @'
            <div className="min-w-3 flex-1" />

            <button type="button" className={`${dark ? "bg-white/8 text-white ring-white/10 hover:bg-white/12" : "bg-white text-slate-950 ring-slate-200 hover:bg-slate-50"} shrink-0 rounded-full px-4 py-2.5 text-xs font-black shadow-sm ring-1 transition active:scale-95`}>
              Use AI
            </button>
            <button type="button" className={`${dark ? "bg-white/8 text-white ring-white/10 hover:bg-white/12" : "bg-white text-slate-950 ring-slate-200 hover:bg-slate-50"} shrink-0 rounded-full px-4 py-2.5 text-xs font-black shadow-sm ring-1 transition active:scale-95`}>
              View in 3D Map
            </button>
            <button type="button" className="shrink-0 rounded-full bg-emerald-400 px-4 py-2.5 text-xs font-black text-slate-950 shadow-sm">
              Contact Owner
            </button>
'@

if ($content.Contains($oldActionTail)) {
  $content = $content.Replace($oldActionTail, $newActionTail)
} else {
  Write-Host "Action row tail already changed or pattern not found. Continuing."
}

# 3) Add a slim View in Map section after Details and before AI Property Intelligence.
$aiAnchor = @'
          <div className={`${dark ? "bg-white/6 ring-white/10" : "bg-white ring-slate-200"} mt-4 rounded-[1.5rem] p-4 ring-1`}>
            <p className={`${dark ? "text-emerald-300" : "text-emerald-600"} text-[11px] font-black uppercase tracking-[0.22em]`}>
              AI Property Intelligence
            </p>
'@

$mapSection = @'
          <div className={`${dark ? "bg-white/6 ring-white/10" : "bg-white ring-slate-200"} mt-4 rounded-[1.25rem] px-4 py-3 ring-1`}>
            <div className="flex flex-wrap items-center justify-between gap-3">
              <div>
                <p className={`${dark ? "text-emerald-300" : "text-emerald-600"} text-[10px] font-black uppercase tracking-[0.2em]`}>
                  View in Map
                </p>
                <p className={`${dark ? "text-white/60" : "text-slate-500"} mt-1 text-xs font-semibold`}>
                  Location preview and future 3D/map intelligence.
                </p>
              </div>
              <button type="button" className={`${dark ? "bg-white/8 text-white ring-white/10 hover:bg-white/12" : "bg-slate-950 text-white ring-slate-950 hover:bg-slate-800"} shrink-0 rounded-full px-4 py-2.5 text-xs font-black shadow-sm ring-1 transition active:scale-95`}>
                Open Map
              </button>
            </div>
          </div>

'@

if ($content -notmatch "Location preview and future 3D/map intelligence") {
  if (-not $content.Contains($aiAnchor)) {
    throw "Could not find AI Property Intelligence anchor. Stop before patching."
  }

  $content = $content.Replace($aiAnchor, $mapSection + $aiAnchor)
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

Write-Host "Property Detail final tweaks v8 fixed patched. Build green."
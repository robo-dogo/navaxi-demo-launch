$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-browse-overlay-yellow-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-browse-overlay-yellow-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Replace the existing bottom overlay in BOTH Browse grids:
# old: title + price
# new: location + area
$oldBottom = @'
                  <div className="absolute inset-x-0 bottom-0 bg-gradient-to-t from-slate-950/90 via-slate-950/45 to-transparent p-2 opacity-100 transition md:opacity-0 md:group-hover:opacity-100 md:group-focus:opacity-100">
                    <p className="line-clamp-1 text-[10px] font-black text-white">
                      {safeText(property.title) || "Property"}
                    </p>
                    <p className="mt-0.5 line-clamp-1 text-[9px] font-bold text-white/70">
                      {safeText(property.price) || "On request"}
                    </p>
                  </div>
'@

$newBottom = @'
                  <div className="absolute inset-x-0 bottom-0 bg-gradient-to-t from-slate-950/90 via-slate-950/45 to-transparent p-2 opacity-100 transition md:opacity-0 md:group-hover:opacity-100 md:group-focus:opacity-100">
                    <p className="line-clamp-1 text-[10px] font-black text-white">
                      {safeText(property.location) || safeText(property.city) || "Location pending"}
                    </p>
                    <p className="mt-0.5 line-clamp-1 text-[9px] font-bold text-white/75">
                      {safeText(property.area) || "Area pending"}
                    </p>
                  </div>
'@

if (-not $content.Contains($oldBottom)) {
  throw "Could not find old Browse bottom overlay. Stop before patching."
}

$content = $content.Replace($oldBottom, $newBottom)

# 2) Replace the existing top-left demo/status pill cluster in BOTH Browse grids:
# old: Demo/status pills
# new: small green verified badge + optional tiny Demo marker
$oldTop = @'
                  <div className="absolute left-1.5 top-1.5 flex flex-wrap gap-1">
                    {isDemoListing && (
                      <span className="rounded-full bg-emerald-300 px-1.5 py-0.5 text-[8px] font-black text-slate-950 shadow">
                        Demo
                      </span>
                    )}

                    {safeText(property.status) && (
                      <span className="rounded-full bg-slate-950/80 px-1.5 py-0.5 text-[8px] font-black text-white shadow">
                        {safeText(property.status)}
                      </span>
                    )}
                  </div>
'@

$newTop = @'
                  <div className="absolute left-1.5 top-1.5 flex items-center gap-1">
                    <span
                      className="grid h-4 w-4 place-items-center rounded-full bg-emerald-400 text-[9px] font-black text-slate-950 shadow-md"
                      title="Verified / verification-ready"
                    >
                      ✓
                    </span>

                    {isDemoListing && (
                      <span className="grid h-4 w-4 place-items-center rounded-full bg-white/85 text-[8px] font-black text-slate-950 shadow-md">
                        D
                      </span>
                    )}
                  </div>

                  <div className="absolute right-1.5 top-1.5 text-right">
                    <p className="max-w-[5.75rem] truncate text-[10px] font-black leading-none text-yellow-300 drop-shadow-[0_1px_2px_rgba(0,0,0,0.9)]">
                      {safeText(property.price) || "On request"}
                    </p>
                    <p className="mt-1 text-[11px] font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.9)]">
                      {safeText(property.bedrooms) || "-"}
                    </p>
                  </div>
'@

if (-not $content.Contains($oldTop)) {
  throw "Could not find old Browse top badge cluster. Stop before patching."
}

$content = $content.Replace($oldTop, $newTop)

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

Write-Host "Browse tile overlay updated with yellow price, bedroom number, verified badge, location, and area. Build green."
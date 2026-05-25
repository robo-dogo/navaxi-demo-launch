$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-browse-overlay-position-v2-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-browse-overlay-position-v2-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Bottom overlay:
# Move sq.ft/area above location and push text to the far bottom-left corner.
$oldBottom = @'
                  <div className="absolute inset-x-0 bottom-0 bg-gradient-to-t from-slate-950/90 via-slate-950/50 to-transparent p-2">
                    <p className="line-clamp-1 text-[10px] font-black text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.9)]">
                      {safeText(property.location) || safeText(property.city) || "Location pending"}
                    </p>
                    <p className="mt-0.5 line-clamp-1 text-[9px] font-bold text-white/80 drop-shadow-[0_1px_2px_rgba(0,0,0,0.9)]">
                      {safeText(property.area) || "Area pending"}
                    </p>
                  </div>
'@

$newBottom = @'
                  <div className="absolute inset-x-0 bottom-0 bg-gradient-to-t from-slate-950/90 via-slate-950/50 to-transparent pb-1 pl-1 pr-2 pt-6">
                    <p className="line-clamp-1 text-[9px] font-black leading-none text-white/85 drop-shadow-[0_1px_2px_rgba(0,0,0,0.9)]">
                      {safeText(property.area) || "Area pending"}
                    </p>
                    <p className="mt-0.5 line-clamp-1 text-[10px] font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.9)]">
                      {safeText(property.location) || safeText(property.city) || "Location pending"}
                    </p>
                  </div>
'@

if (-not $content.Contains($oldBottom)) {
  throw "Could not find current Browse bottom overlay. Stop before patching."
}

$content = $content.Replace($oldBottom, $newBottom)

# 2) Top-right overlay:
# Move price/BHK pill to the top-most edge of the square.
$oldTopRight = @'
                  <div className="absolute right-1.5 top-1.5 text-right">
                    <div className="inline-grid justify-items-end rounded-lg bg-blue-700/50 px-1.5 py-1 shadow-[0_2px_8px_rgba(0,0,0,0.35)] backdrop-blur-[1px]">
                      <p className="max-w-[5.75rem] truncate text-[10px] font-black leading-none text-yellow-300 drop-shadow-[0_1px_2px_rgba(0,0,0,0.9)]">
                        {safeText(property.price) || "On request"}
                      </p>
                      <p className="mt-1 text-[10px] font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.9)]">
                        {safeText(property.bedrooms) || "-"} BHK
                      </p>
                    </div>
                  </div>
'@

$newTopRight = @'
                  <div className="absolute right-0 top-0 text-right">
                    <div className="inline-grid justify-items-end rounded-bl-lg bg-blue-700/50 px-1.5 py-1 shadow-[0_2px_8px_rgba(0,0,0,0.35)] backdrop-blur-[1px]">
                      <p className="max-w-[5.75rem] truncate text-[10px] font-black leading-none text-yellow-300 drop-shadow-[0_1px_2px_rgba(0,0,0,0.9)]">
                        {safeText(property.price) || "On request"}
                      </p>
                      <p className="mt-1 text-[10px] font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.9)]">
                        {safeText(property.bedrooms) || "-"} BHK
                      </p>
                    </div>
                  </div>
'@

if (-not $content.Contains($oldTopRight)) {
  throw "Could not find current Browse top-right price block. Stop before patching."
}

$content = $content.Replace($oldTopRight, $newTopRight)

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

Write-Host "Browse tile overlay repositioned. Build green."
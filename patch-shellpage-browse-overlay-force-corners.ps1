$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-browse-overlay-force-corners-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-browse-overlay-force-corners-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# Force price/BHK block into the absolute top-right corner.
# This regex targets Browse tile blocks containing property.price + property.bedrooms.
$pricePattern = '(?s)<div className="absolute right-[^"]* top-[^"]* text-right">\s*<div className="inline-grid.*?\{safeText\(property\.price\).*?\{safeText\(property\.bedrooms\).*?</div>\s*</div>'

$priceReplacement = @'
                  <div className="absolute right-0 top-0 z-20 text-right">
                    <div className="inline-grid justify-items-end rounded-bl-xl bg-blue-700/50 px-1.5 py-1 shadow-[0_2px_8px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
                      <p className="max-w-[5.75rem] truncate text-[10px] font-black leading-none text-yellow-300 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                        {safeText(property.price) || "On request"}
                      </p>
                      <p className="mt-1 text-[10px] font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                        {safeText(property.bedrooms) || "-"} BHK
                      </p>
                    </div>
                  </div>
'@

$priceMatches = [regex]::Matches($content, $pricePattern)

if ($priceMatches.Count -lt 1) {
  throw "Could not find Browse price/BHK overlay block. Stop before patching."
}

$content = [regex]::Replace($content, $pricePattern, $priceReplacement)

# Force area/location block into the absolute bottom-left corner.
# This regex targets Browse tile bottom overlay blocks containing property.area + property.location/city.
$locationPattern = '(?s)<div className="absolute inset-x-0 bottom-0[^"]*".*?\{safeText\(property\.area\).*?\{safeText\(property\.location\) \|\| safeText\(property\.city\).*?</div>'

$locationReplacement = @'
                  <div className="absolute bottom-0 left-0 z-20 max-w-[82%] rounded-tr-xl bg-slate-950/55 px-1.5 py-1 shadow-[0_2px_8px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
                    <p className="line-clamp-1 text-[9px] font-black leading-none text-white/85 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                      {safeText(property.area) || "Area pending"}
                    </p>
                    <p className="mt-0.5 line-clamp-1 text-[10px] font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                      {safeText(property.location) || safeText(property.city) || "Location pending"}
                    </p>
                  </div>
'@

$locationMatches = [regex]::Matches($content, $locationPattern)

if ($locationMatches.Count -lt 1) {
  throw "Could not find Browse area/location overlay block. Stop before patching."
}

$content = [regex]::Replace($content, $locationPattern, $locationReplacement)

Set-Content -LiteralPath $file -Value $content -Encoding UTF8

npm run build *> $buildOut
$code = $LASTEXITCODE

Write-Host ""
Write-Host "Price overlay blocks patched: $($priceMatches.Count)"
Write-Host "Location overlay blocks patched: $($locationMatches.Count)"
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

Write-Host "Browse tile overlays forced into top-right and bottom-left corners. Build green."
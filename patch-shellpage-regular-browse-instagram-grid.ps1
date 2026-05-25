$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-regular-browse-instagram-grid-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-regular-browse-instagram-grid-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# Replace only the regular page canvas Browse grid.
# This targets the renderPageCanvas activeMode === "browse" grid,
# not the chatbot Browse grid already patched.

$old = @'
          <div className="grid grid-cols-2 gap-3 md:grid-cols-3 lg:grid-cols-4">
            {combinedProperties.slice(0, 8).map((property) => (
              <button
                key={String(property.id)}
                type="button"
                onClick={() => openProperty(property)}
                className="group overflow-hidden rounded-[1.4rem] bg-white text-left shadow-sm ring-1 ring-slate-200 transition hover:-translate-y-0.5 hover:shadow-xl"
              >
                <img
                  src={normalizeImageSrc(property.image)}
                  alt={safeText(property.title) || "Property"}
                  className="h-40 w-full object-cover transition duration-500 group-hover:scale-105"
                />
                <div className="p-3">
                  <h3 className="truncate text-sm font-black text-slate-950">
                    {safeText(property.title) || "Property"}
                  </h3>
                  <p className="mt-1 truncate text-xs font-semibold text-slate-500">
                    {safeText(property.location) || safeText(property.city)}
                  </p>
                </div>
              </button>
            ))}
          </div>
'@

$new = @'
          <div className="grid grid-cols-3 gap-[2px] sm:gap-[6px] lg:grid-cols-5 lg:gap-2">
            {combinedProperties.slice(0, 20).map((property) => {
              const isDemoListing = String(property.id).startsWith("demo-");

              return (
                <button
                  key={String(property.id)}
                  type="button"
                  onClick={() => openProperty(property)}
                  className="group relative aspect-square overflow-hidden bg-slate-200 focus:outline-none"
                  title={safeText(property.title) || "Property"}
                >
                  <img
                    src={normalizeImageSrc(property.image)}
                    alt={safeText(property.title) || "Property image"}
                    className="h-full w-full object-cover transition duration-300 group-hover:scale-105 group-focus:scale-105 group-active:scale-105"
                  />

                  <div className="absolute inset-x-0 bottom-0 bg-gradient-to-t from-slate-950/90 via-slate-950/45 to-transparent p-2 opacity-100 transition md:opacity-0 md:group-hover:opacity-100 md:group-focus:opacity-100">
                    <p className="line-clamp-1 text-[10px] font-black text-white">
                      {safeText(property.title) || "Property"}
                    </p>
                    <p className="mt-0.5 line-clamp-1 text-[9px] font-bold text-white/70">
                      {safeText(property.price) || "On request"}
                    </p>
                  </div>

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
                </button>
              );
            })}
          </div>
'@

if (-not $content.Contains($old)) {
  throw "Could not find regular page Browse card grid. Stop before patching."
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

Write-Host "Regular page Browse canvas now uses the Instagram-style square property grid. Build green."
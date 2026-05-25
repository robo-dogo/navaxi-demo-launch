$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-browse-instagram-grid-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-browse-instagram-grid-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

$pattern = '(?s)  function renderBrowseMode\(\) \{.*?\n  function renderListingMode\(\) \{'

$replacement = @'
  function renderBrowseMode() {
    return (
      <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-3">
        <div className="shrink-0 rounded-[1.35rem] bg-white/8 p-3 ring-1 ring-white/10">
          <div className="flex flex-wrap items-start justify-between gap-3">
            <div>
              <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-300">
                Navaxi Browse
              </p>
              <h2 className="mt-1 text-lg font-black text-white">
                Instagram-style property grid
              </h2>
              <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
                Demo listings appear first. Tap a tile to open Detail.
              </p>
            </div>

            <div className="flex gap-2">
              <button
                type="button"
                onClick={() => setActiveMode("listing")}
                className="rounded-full bg-emerald-300 px-3 py-2 text-xs font-black text-slate-950 transition active:scale-95"
              >
                Post
              </button>

              {demoListings.length > 0 && (
                <button
                  type="button"
                  onClick={() => {
                    setDemoListings([]);
                    setDemoListingSuccess("");
                  }}
                  className="rounded-full bg-white/10 px-3 py-2 text-xs font-black text-white transition hover:bg-white/15 active:scale-95"
                >
                  Clear demo
                </button>
              )}
            </div>
          </div>
        </div>

        <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
          {demoListings.length > 0 && (
            <div className="mb-2 rounded-[1.1rem] bg-emerald-300 px-3 py-2 text-slate-950">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-700">
                Demo listings active
              </p>
              <p className="mt-0.5 text-xs font-black">
                {demoListings.length} posted listing{demoListings.length === 1 ? "" : "s"} in this browser.
              </p>
            </div>
          )}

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
        </div>
      </div>
    );
  }

  function renderListingMode() {
'@

if (-not [regex]::IsMatch($content, $pattern)) {
  throw "Could not find renderBrowseMode block. Stop before patching."
}

$content = [regex]::Replace($content, $pattern, $replacement, 1)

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

Write-Host "Shellpage Browse now uses the Instagram-style square property grid. Build green."
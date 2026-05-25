$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-browse-feed-polish-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-browse-feed-polish-build-$stamp.txt"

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
                Feed with demo listings on top
              </h2>
              <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
                Posted demo listings appear first, then sample marketplace listings.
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
            <div className="mb-3 rounded-[1.25rem] bg-emerald-300 p-3 text-slate-950">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-700">
                Demo listings active
              </p>
              <p className="mt-1 text-sm font-black">
                {demoListings.length} locally posted listing{demoListings.length === 1 ? "" : "s"} in this browser.
              </p>
              <p className="mt-1 text-xs font-bold text-slate-700">
                These survive refresh and can be opened in Detail. Share links carry listing data in the URL for demo only.
              </p>
            </div>
          )}

          <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
            {combinedProperties.slice(0, 12).map((property) => {
              const isDemoListing = String(property.id).startsWith("demo-");

              return (
                <button
                  key={String(property.id)}
                  type="button"
                  onClick={() => openProperty(property)}
                  className="group overflow-hidden rounded-[1.35rem] bg-white/8 text-left ring-1 ring-white/10 transition hover:-translate-y-0.5 hover:bg-white/12 hover:ring-emerald-300/35 active:scale-[0.99]"
                >
                  <div className="relative">
                    <img
                      src={normalizeImageSrc(property.image)}
                      alt={safeText(property.title) || "Property"}
                      className="h-36 w-full object-cover transition duration-500 group-hover:scale-105"
                    />

                    <div className="absolute left-2 top-2 flex flex-wrap gap-1">
                      {isDemoListing && (
                        <span className="rounded-full bg-emerald-300 px-2 py-1 text-[10px] font-black text-slate-950 shadow">
                          Demo posted
                        </span>
                      )}

                      {safeText(property.status) && (
                        <span className="rounded-full bg-slate-950/85 px-2 py-1 text-[10px] font-black text-white shadow">
                          {safeText(property.status)}
                        </span>
                      )}
                    </div>
                  </div>

                  <div className="grid gap-2 p-3">
                    <div>
                      <h3 className="line-clamp-1 text-sm font-black text-white">
                        {safeText(property.title) || "Property listing"}
                      </h3>
                      <p className="mt-1 line-clamp-1 text-xs font-semibold text-white/55">
                        {safeText(property.location) || safeText(property.city) || "Location pending"}
                      </p>
                    </div>

                    <div className="grid grid-cols-2 gap-2">
                      <div className="rounded-2xl bg-white/8 px-3 py-2 ring-1 ring-white/10">
                        <p className="text-[9px] font-black uppercase tracking-[0.14em] text-white/30">
                          Price
                        </p>
                        <p className="mt-0.5 line-clamp-1 text-xs font-black text-white">
                          {safeText(property.price) || "On request"}
                        </p>
                      </div>

                      <div className="rounded-2xl bg-white/8 px-3 py-2 ring-1 ring-white/10">
                        <p className="text-[9px] font-black uppercase tracking-[0.14em] text-white/30">
                          Type
                        </p>
                        <p className="mt-0.5 line-clamp-1 text-xs font-black text-white">
                          {safeText(property.type) || "Property"}
                        </p>
                      </div>
                    </div>

                    <div className="flex items-center justify-between gap-2">
                      <span className="text-[10px] font-black uppercase tracking-[0.16em] text-emerald-300">
                        Open detail
                      </span>
                      <span className="grid h-7 w-7 place-items-center rounded-full bg-white text-sm font-black text-slate-950 transition group-hover:translate-x-0.5">
                        →
                      </span>
                    </div>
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

Write-Host "Browse/feed polished for demo flow. Build green."
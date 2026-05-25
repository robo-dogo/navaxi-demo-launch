$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-browse-basic-view-toggle-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-browse-basic-view-toggle-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Add a helper renderer for Basic View before renderBrowseMode.
$browseAnchor = '  function renderBrowseMode() {'

$basicViewFunction = @'
  function renderBrowseBasicView() {
    return (
      <div className="h-full min-h-0 overflow-y-auto overscroll-contain snap-y snap-mandatory bg-slate-950">
        {combinedProperties.slice(0, 12).map((property) => {
          const isDemoListing = String(property.id).startsWith("demo-");

          return (
            <section
              key={String(property.id)}
              className="relative min-h-full snap-start bg-slate-950 text-white"
            >
              <div className="relative h-[64svh] min-h-[24rem] overflow-hidden bg-slate-900">
                <img
                  src={normalizeImageSrc(property.image)}
                  alt={safeText(property.title) || "Property"}
                  className="h-full w-full object-cover"
                />

                <div className="absolute inset-0 bg-gradient-to-b from-slate-950/35 via-transparent to-slate-950/85" />

                <div className="absolute left-2 top-2 z-20 flex items-center gap-1">
                  <span
                    className="grid h-6 w-6 place-items-center rounded-full bg-emerald-400 text-slate-950 shadow-md"
                    title="Verified"
                    aria-label="Verified"
                  >
                    <svg viewBox="0 0 24 24" className="h-3.5 w-3.5" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                      <path d="M5 12.5 9.5 17 19 7" />
                    </svg>
                  </span>

                  {isDemoListing && (
                    <span className="rounded-full bg-white/85 px-2 py-1 text-[10px] font-black uppercase tracking-[0.12em] text-slate-950 shadow-md">
                      Demo
                    </span>
                  )}
                </div>

                <div className="absolute right-0 top-0 z-20 text-right">
                  <div className="inline-grid justify-items-end rounded-bl-2xl bg-blue-700/50 px-3 py-2 shadow-[0_2px_10px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
                    <p className="max-w-[8rem] truncate text-sm font-black leading-none text-yellow-300 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                      {safeText(property.price) || "On request"}
                    </p>
                    <p className="mt-1 text-xs font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                      {safeText(property.bedrooms) || "-"} BHK
                    </p>
                  </div>
                </div>

                <div className="absolute bottom-0 left-0 z-20 max-w-[66%] rounded-tr-2xl bg-slate-950/55 px-3 py-2 shadow-[0_2px_10px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
                  <p className="line-clamp-1 text-xs font-black leading-none text-white/85 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                    {safeText(property.area) || "Area pending"}
                  </p>
                  <p className="mt-1 line-clamp-1 text-lg font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                    {safeText(property.location) || safeText(property.city) || "Location pending"}
                  </p>
                </div>
              </div>

              <div className="px-3 py-3">
                <div className="flex flex-nowrap items-center gap-2 overflow-x-auto">
                  {[
                    {
                      label: "Like",
                      icon: (
                        <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                          <path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.6l-1-1a5.5 5.5 0 0 0-7.8 7.8l1 1L12 21l7.8-7.6 1-1a5.5 5.5 0 0 0 0-7.8Z" />
                        </svg>
                      ),
                    },
                    {
                      label: "Share",
                      icon: (
                        <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                          <path d="M22 2 11 13" />
                          <path d="M22 2 15 22l-4-9-9-4 20-7Z" />
                        </svg>
                      ),
                    },
                    {
                      label: "Save",
                      icon: (
                        <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                          <path d="M6 3h12a1 1 0 0 1 1 1v17l-7-4-7 4V4a1 1 0 0 1 1-1Z" />
                        </svg>
                      ),
                    },
                  ].map((item) => (
                    <button
                      key={item.label}
                      type="button"
                      onClick={item.label === "Share" ? () => copyDemoListingLink(property) : undefined}
                      className="grid h-9 w-9 shrink-0 place-items-center rounded-full bg-white/8 text-white shadow-sm ring-1 ring-white/10 transition hover:bg-white/12 active:scale-95"
                      title={item.label}
                      aria-label={item.label}
                    >
                      {item.icon}
                    </button>
                  ))}

                  <div className="min-w-3 flex-1" />

                  <button
                    type="button"
                    className="shrink-0 rounded-full bg-white/8 px-4 py-2.5 text-xs font-black text-white shadow-sm ring-1 ring-white/10 transition hover:bg-white/12 active:scale-95"
                  >
                    Use AI
                  </button>

                  <button
                    type="button"
                    className="shrink-0 rounded-full bg-emerald-400 px-4 py-2.5 text-xs font-black text-slate-950 shadow-sm"
                  >
                    Contact Owner
                  </button>
                </div>

                <h3 className="mt-4 text-xl font-black leading-tight">
                  {safeText(property.title) || "Property listing"}
                </h3>
                <p className="mt-2 line-clamp-3 text-sm font-semibold leading-6 text-white/65">
                  {safeText(property.description) ||
                    "Basic View shows one property per screen, giving users a calmer decision flow than the dense photo grid."}
                </p>

                <button
                  type="button"
                  onClick={() => openProperty(property)}
                  className="mt-4 rounded-full bg-white px-5 py-3 text-sm font-black text-slate-950 shadow-lg transition active:scale-95"
                >
                  Open Detail
                </button>
              </div>
            </section>
          );
        })}
      </div>
    );
  }

'@

if ($content.Contains($browseAnchor) -and $content -notmatch "renderBrowseBasicView") {
  $content = $content.Replace($browseAnchor, $basicViewFunction + $browseAnchor)
}

# 2) Make chatbot Browse use Basic View when viewMode === "basic".
$oldBrowseStart = @'
  function renderBrowseMode() {
    return (
      <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-3">
'@

$newBrowseStart = @'
  function renderBrowseMode() {
    if (viewMode === "basic") return renderBrowseBasicView();

    return (
      <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-3">
'@

if (-not $content.Contains($oldBrowseStart)) {
  throw "Could not find renderBrowseMode start. Stop before patching."
}

$content = $content.Replace($oldBrowseStart, $newBrowseStart)

# 3) Make the View button actually switch the Browse display and label it clearly.
$content = $content.Replace(
  'title="Photo grid / basic view"',
  'title={viewMode === "photo" ? "Switch to Basic View" : "Switch to Photo Grid"}'
)

$content = $content.Replace(
  '          View
        </button>',
  '          {viewMode === "photo" ? "Basic" : "Grid"}
        </button>'
)

# 4) Make regular page Browse also respect Basic View.
$regularBrowsePattern = '(?s)    if \(activeMode === "browse"\) \{\s*return \('
$regularBrowseReplacement = @'
    if (activeMode === "browse") {
      if (viewMode === "basic") {
        return (
          <div className="h-[calc(100svh-7rem)] overflow-hidden rounded-none bg-slate-950">
            {renderBrowseBasicView()}
          </div>
        );
      }

      return (
'@

if (-not [regex]::IsMatch($content, $regularBrowsePattern)) {
  throw "Could not find regular Browse branch. Stop before patching."
}

$content = [regex]::Replace($content, $regularBrowsePattern, $regularBrowseReplacement, 1)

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

Write-Host "Browse Basic View toggle patched. Build green."
$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-basic-view-hard-fix-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-basic-view-hard-fix-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Remove old jumpy collapsible state if present.
$content = [regex]::Replace(
  $content,
  '\r?\n\s*const \[expandedBasicPropertyId,\s*setExpandedBasicPropertyId\] = useState<string \| null>\(null\);',
  ''
)

# 2) Replace Basic View renderer completely.
# New behavior:
# - social-media vertical feed
# - one property post per screen-ish
# - no Contact Owner / Use AI
# - no Open Detail
# - no jumpy collapsible drawer
# - details are regular content below the image/action row
$basicViewPattern = '(?s)  function renderBrowseBasicView\(.*?\n  function renderBrowseMode\(\) \{'

$newBasicView = @'
  function renderBrowseBasicView(surface: "chatbot" | "regular" = "chatbot") {
    return (
      <div
        className={`${surface === "regular" ? "h-[calc(100svh-7rem)] min-h-[34rem]" : "h-full min-h-0"} overflow-y-auto overscroll-contain bg-slate-950`}
      >
        {combinedProperties.slice(0, 12).map((property) => {
          const propertyId = String(property.id);
          const isDemoListing = propertyId.startsWith("demo-");

          const dimensionItems = [
            {
              icon: "bed",
              label: "Bedrooms",
              value: safeText(property.bedrooms) || "-",
            },
            {
              icon: "bath",
              label: "Bathrooms",
              value: safeText((property as Record<string, unknown>).bathrooms) || "2",
            },
            {
              icon: "parking",
              label: "Parking",
              value: safeText((property as Record<string, unknown>).parking) || "1",
            },
            {
              icon: "floor",
              label: "Floor",
              value: safeText((property as Record<string, unknown>).floor) || "1",
            },
          ];

          return (
            <article
              key={propertyId}
              className={`${surface === "regular" ? "min-h-[calc(100svh-7rem)]" : "min-h-full"} bg-slate-950 text-white`}
            >
              <div className="relative h-[70svh] min-h-[25rem] overflow-hidden bg-slate-900">
                <img
                  src={normalizeImageSrc(property.image)}
                  alt={safeText(property.title) || "Property"}
                  className="h-full w-full object-cover"
                  onDoubleClick={() => setPropertyDetailLiked(true)}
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

                <div className="absolute bottom-0 left-0 z-20 max-w-[54%] rounded-tr-2xl bg-slate-950/55 px-3 py-2 shadow-[0_2px_10px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
                  <p className="line-clamp-1 text-xs font-black leading-none text-white/85 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                    {safeText(property.area) || "Area pending"}
                  </p>
                  <p className="mt-1 line-clamp-1 text-lg font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                    {safeText(property.location) || safeText(property.city) || "Location pending"}
                  </p>
                </div>

                <div className="absolute bottom-2 right-1 z-20 grid grid-cols-2 gap-1">
                  {dimensionItems.map((item) => (
                    <div
                      key={item.label}
                      className="relative grid h-8 w-8 place-items-center rounded-xl bg-slate-950/60 text-[10px] font-black text-white shadow-xl ring-1 ring-white/15 backdrop-blur"
                      title={item.label}
                    >
                      {item.icon === "bed" ? (
                        <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                          <path d="M4 11V6" />
                          <path d="M20 11V8a2 2 0 0 0-2-2h-7v5" />
                          <path d="M4 11h16v7" />
                          <path d="M4 18v-3" />
                          <path d="M8 11V8h3" />
                        </svg>
                      ) : item.icon === "bath" ? (
                        <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                          <path d="M5 11h14v3a5 5 0 0 1-5 5H10a5 5 0 0 1-5-5v-3Z" />
                          <path d="M8 11V6a3 3 0 0 1 6 0" />
                          <path d="M4 21h16" />
                        </svg>
                      ) : item.icon === "parking" ? (
                        <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                          <path d="M7 20V4h7a4 4 0 0 1 0 8H7" />
                          <path d="M7 12h7" />
                        </svg>
                      ) : (
                        <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                          <path d="M4 20h16" />
                          <path d="M6 16h12" />
                          <path d="M8 12h8" />
                          <path d="M10 8h4" />
                        </svg>
                      )}

                      <span className="absolute -right-1 -top-1 grid h-4 min-w-4 place-items-center rounded-full bg-emerald-400 px-1 text-[9px] font-black text-slate-950 ring-2 ring-slate-950">
                        {item.value}
                      </span>
                    </div>
                  ))}
                </div>
              </div>

              <div className="px-3 py-3">
                <div className="flex flex-nowrap items-center gap-2">
                  {[
                    {
                      label: "Like",
                      onClick: () => setPropertyDetailLiked((current) => !current),
                      icon: (
                        <svg viewBox="0 0 24 24" className="h-5 w-5" fill={propertyDetailLiked ? "currentColor" : "none"} stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                          <path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.6l-1-1a5.5 5.5 0 0 0-7.8 7.8l1 1L12 21l7.8-7.6 1-1a5.5 5.5 0 0 0 0-7.8Z" />
                        </svg>
                      ),
                    },
                    {
                      label: "Share",
                      onClick: () => copyDemoListingLink(property),
                      icon: (
                        <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                          <path d="M22 2 11 13" />
                          <path d="M22 2 15 22l-4-9-9-4 20-7Z" />
                        </svg>
                      ),
                    },
                    {
                      label: "Save",
                      onClick: undefined,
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
                      onClick={item.onClick}
                      className="grid h-9 w-9 shrink-0 place-items-center rounded-full bg-white/8 text-white shadow-sm ring-1 ring-white/10 transition hover:bg-white/12 active:scale-95"
                      title={item.label}
                      aria-label={item.label}
                    >
                      {item.icon}
                    </button>
                  ))}
                </div>

                <h3 className="mt-3 line-clamp-1 text-lg font-black leading-tight">
                  {safeText(property.title) || "Property listing"}
                </h3>

                <p className="mt-2 text-sm font-semibold leading-6 text-white/65">
                  {safeText(property.description) ||
                    "Basic View keeps discovery simple. Scroll further inside the post for details, then continue to the next property."}
                </p>

                <div className="mt-3 overflow-hidden rounded-[1.25rem] bg-white/6 ring-1 ring-white/10">
                  <div className="px-4 py-3">
                    <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-300">
                      Property Details
                    </p>
                  </div>

                  <div className="overflow-hidden rounded-b-[1.25rem] ring-1 ring-white/10">
                    {[
                      ["Price", safeText(property.price) || "On request"],
                      ["Type", safeText(property.type) || "Property"],
                      ["Bedrooms", safeText(property.bedrooms) || "-"],
                      ["Area", safeText(property.area) || "Area pending"],
                      ["Location", safeText(property.location) || safeText(property.city) || "Location pending"],
                      ["Status", safeText(property.status) || "Verification pending"],
                    ].map(([label, value], index) => (
                      <div
                        key={label}
                        className={`${index % 2 === 0 ? "bg-white/5" : "bg-white/[0.025]"} grid grid-cols-[7rem_1fr] gap-3 px-3 py-2 text-sm`}
                      >
                        <p className="text-[10px] font-black uppercase tracking-[0.14em] text-white/40">
                          {label}
                        </p>
                        <p className="font-bold text-white/80">{value}</p>
                      </div>
                    ))}
                  </div>
                </div>
              </div>
            </article>
          );
        })}
      </div>
    );
  }

  function renderBrowseMode() {
'@

if (-not [regex]::IsMatch($content, $basicViewPattern)) {
  throw "Could not find renderBrowseBasicView block. Stop before patching."
}

$content = [regex]::Replace($content, $basicViewPattern, $newBasicView, 1)

# 3) Ensure chatbot Browse uses chatbot surface.
$content = $content.Replace(
  'if (viewMode === "basic") return renderBrowseBasicView();',
  'if (viewMode === "basic") return renderBrowseBasicView("chatbot");'
)

# 4) Force REGULAR Browse branch to return the same Basic View renderer directly.
$renderPageStart = $content.IndexOf("  function renderPageCanvas()")
if ($renderPageStart -lt 0) {
  throw "Could not find renderPageCanvas. Stop before patching."
}

$before = $content.Substring(0, $renderPageStart)
$pageCanvas = $content.Substring($renderPageStart)

$regularBrowseStart = '    if (activeMode === "browse") {'

$idx = $pageCanvas.IndexOf($regularBrowseStart)
if ($idx -lt 0) {
  throw "Could not find regular Browse branch inside renderPageCanvas. Stop before patching."
}

$insertAfter = $idx + $regularBrowseStart.Length

# Remove old first-level basic wrapper immediately after regular Browse branch if present.
$pageCanvas = [regex]::Replace(
  $pageCanvas,
  '(?s)(    if \(activeMode === "browse"\) \{\s*)if \(viewMode === "basic"\) \{.*?\}\s*return \(',
  '$1return (',
  1
)

# Recalculate after cleanup.
$idx = $pageCanvas.IndexOf($regularBrowseStart)
$insertAfter = $idx + $regularBrowseStart.Length

$basicCondition = @'

      if (viewMode === "basic") {
        return renderBrowseBasicView("regular");
      }
'@

if ($pageCanvas.IndexOf('return renderBrowseBasicView("regular");', $idx) -lt 0) {
  $pageCanvas = $pageCanvas.Insert($insertAfter, $basicCondition)
}

$content = $before + $pageCanvas

# 5) Make main regular canvas uncage Browse so Basic View is not trapped in a white rounded card.
# Safe exact replacements only if current old wrappers are present.
$content = $content.Replace(
  '<section className="mx-auto min-h-screen max-w-7xl px-4 pb-28 pt-24">',
  '<section className={`mx-auto min-h-screen max-w-7xl pb-28 ${activeMode === "browse" ? "px-0 pt-24 lg:px-4" : "px-4 pt-24"}`}>'
)

$content = $content.Replace(
  '<div className="rounded-[2rem] bg-white/85 p-4 shadow-xl ring-1 ring-slate-200/80 backdrop-blur md:p-6">',
  '<div className={`${activeMode === "browse" ? "rounded-none bg-transparent p-0 shadow-none ring-0 md:p-0" : "rounded-[2rem] bg-white/85 p-4 shadow-xl ring-1 ring-slate-200/80 backdrop-blur md:p-6"}`}>'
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

Write-Host "Basic View hard-fixed for regular website Browse. Build green."
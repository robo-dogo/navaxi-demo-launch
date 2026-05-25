$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-property-detail-hero-v1-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-property-detail-hero-v1-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Add media carousel index state.
$viewModeLine = '  const [viewMode, setViewMode] = useState<"photo" | "basic">("photo");'

if ($content.Contains($viewModeLine) -and $content -notmatch "propertyMediaIndex") {
  $content = $content.Replace(
    $viewModeLine,
    $viewModeLine + "`r`n" + '  const [propertyMediaIndex, setPropertyMediaIndex] = useState(0);'
  )
}

# 2) Uncage chatbot payload for Browse + Detail only.
$content = $content.Replace(
  'className={`min-h-0 ${activeMode === "browse" ? "overflow-visible p-0" : "overflow-hidden p-2 md:p-3"}`}',
  'className={`min-h-0 ${["browse", "detail", "regularDetail"].includes(activeMode) ? "overflow-visible p-0" : "overflow-hidden p-2 md:p-3"}`}'
)

$content = $content.Replace(
  'className={`h-full min-h-0 ${activeMode === "browse" ? "overflow-visible rounded-none bg-transparent p-0 ring-0" : "overflow-hidden rounded-[1.55rem] bg-white/5 p-2 ring-1 ring-white/10"}`}',
  'className={`h-full min-h-0 ${["browse", "detail", "regularDetail"].includes(activeMode) ? "overflow-visible rounded-none bg-transparent p-0 ring-0" : "overflow-hidden rounded-[1.55rem] bg-white/5 p-2 ring-1 ring-white/10"}`}'
)

# 3) Uncage regular page canvas for Browse + Detail only.
$content = $content.Replace(
  'className={`mx-auto min-h-screen max-w-7xl pb-28 pt-24 ${activeMode === "browse" ? "px-0 lg:px-4" : "px-4"}`}',
  'className={`mx-auto min-h-screen max-w-7xl pb-28 pt-24 ${["browse", "detail", "regularDetail"].includes(activeMode) ? "px-0 lg:px-4" : "px-4"}`}'
)

$content = $content.Replace(
  'className={`${activeMode === "browse" ? "rounded-none bg-transparent p-0 shadow-none ring-0 md:p-0" : "rounded-[2rem] bg-white/85 p-4 shadow-xl ring-1 ring-slate-200/80 backdrop-blur md:p-6"}`}',
  'className={`${["browse", "detail", "regularDetail"].includes(activeMode) ? "rounded-none bg-transparent p-0 shadow-none ring-0 md:p-0" : "rounded-[2rem] bg-white/85 p-4 shadow-xl ring-1 ring-slate-200/80 backdrop-blur md:p-6"}`}'
)

# 4) Hide shellpage canvas intro header for Detail so image starts immediately.
$content = $content.Replace(
  'className="flex flex-wrap items-start justify-between gap-4"',
  'className={`${["detail", "regularDetail"].includes(activeMode) ? "hidden" : "flex flex-wrap items-start justify-between gap-4"}`}'
)

$content = $content.Replace(
  '          <div className="mt-6">
            {renderPageCanvas()}',
  '          <div className={`${["detail", "regularDetail"].includes(activeMode) ? "mt-0" : "mt-6"}`}>
            {renderPageCanvas()}'
)

# 5) Insert shared Property Detail experience renderer before renderDetailMode.
$detailAnchor = '  function renderDetailMode() {'

$detailExperience = @'
  function renderPropertyDetailExperience(surface: "dark" | "light") {
    if (!selectedProperty) {
      return (
        <div className="grid h-full min-h-[22rem] place-items-center bg-slate-950 p-6 text-center text-white">
          <div>
            <h2 className="text-xl font-black">No property selected</h2>
            <p className="mt-2 text-sm font-semibold text-white/55">
              Open Browse and select a property first.
            </p>
          </div>
        </div>
      );
    }

    const dark = surface === "dark";
    const mediaItems = [
      safeText(selectedProperty.image),
      "/property2.jpg",
      "/property3.jpg",
      "/property4.jpg",
      "/property5.jpg",
    ]
      .filter(Boolean)
      .map((item) => normalizeImageSrc(item));

    const activeMedia =
      mediaItems[((propertyMediaIndex % mediaItems.length) + mediaItems.length) % mediaItems.length] ||
      normalizeImageSrc(selectedProperty.image);

    const dimensionItems = [
      {
        icon: "🛏",
        label: "Bedrooms",
        value: safeText(selectedProperty.bedrooms) || "-",
      },
      {
        icon: "🛁",
        label: "Bathrooms",
        value: safeText((selectedProperty as Record<string, unknown>).bathrooms) || "2",
      },
      {
        icon: "🅿",
        label: "Parking",
        value: safeText((selectedProperty as Record<string, unknown>).parking) || "1",
      },
      {
        icon: "▣",
        label: "Area",
        value: safeText(selectedProperty.area) || "-",
      },
    ];

    const moveMedia = (direction: number) => {
      setPropertyMediaIndex((current) => {
        const total = mediaItems.length || 1;
        return (current + direction + total) % total;
      });
    };

    return (
      <div className={`${dark ? "h-full min-h-0 overflow-y-auto overscroll-contain bg-slate-950 text-white" : "bg-[#f8fafc] text-slate-950"}`}>
        <section className="relative h-[50svh] min-h-[20rem] overflow-hidden bg-slate-950">
          <img
            src={activeMedia}
            alt={safeText(selectedProperty.title) || "Property detail"}
            className="h-full w-full object-cover"
          />

          <div className="absolute inset-0 bg-gradient-to-b from-slate-950/45 via-transparent to-slate-950/80" />

          <button
            type="button"
            onClick={() => moveMedia(-1)}
            className="absolute left-2 top-1/2 z-30 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-xl font-black text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/70 active:scale-95"
            aria-label="Previous media"
          >
            ‹
          </button>

          <button
            type="button"
            onClick={() => moveMedia(1)}
            className="absolute right-2 top-1/2 z-30 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-xl font-black text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/70 active:scale-95"
            aria-label="Next media"
          >
            ›
          </button>

          <div className="absolute left-2 top-2 z-20 flex flex-wrap items-center gap-1">
            <span className="grid h-6 w-6 place-items-center rounded-full bg-emerald-400 text-[12px] font-black text-slate-950 shadow-md">
              ✓
            </span>
            <span className="rounded-full bg-slate-950/60 px-2 py-1 text-[10px] font-black uppercase tracking-[0.12em] text-white shadow-md backdrop-blur">
              Verified
            </span>
            {String(selectedProperty.id).startsWith("demo-") && (
              <span className="rounded-full bg-white/85 px-2 py-1 text-[10px] font-black uppercase tracking-[0.12em] text-slate-950 shadow-md">
                Demo
              </span>
            )}
          </div>

          <div className="absolute right-0 top-0 z-20 text-right">
            <div className="inline-grid justify-items-end rounded-bl-2xl bg-blue-700/50 px-3 py-2 shadow-[0_2px_10px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
              <p className="max-w-[8rem] truncate text-sm font-black leading-none text-yellow-300 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                {safeText(selectedProperty.price) || "On request"}
              </p>
              <p className="mt-1 text-xs font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                {safeText(selectedProperty.bedrooms) || "-"} BHK
              </p>
            </div>
          </div>

          <div className="absolute bottom-0 left-0 z-20 max-w-[72%] rounded-tr-2xl bg-slate-950/55 px-3 py-2 shadow-[0_2px_10px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
            <p className="line-clamp-1 text-lg font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
              {safeText(selectedProperty.title) || "Selected property"}
            </p>
            <p className="mt-1 line-clamp-1 text-xs font-black leading-none text-white/85 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
              {safeText(selectedProperty.area) || "Area pending"} · {safeText(selectedProperty.location) || safeText(selectedProperty.city) || "Location pending"}
            </p>
          </div>

          <div className="absolute bottom-2 right-2 z-20 flex max-w-[46%] flex-wrap justify-end gap-2">
            {dimensionItems.map((item) => (
              <div
                key={item.label}
                className="relative grid h-9 w-9 place-items-center rounded-2xl bg-slate-950/60 text-base text-white shadow-xl ring-1 ring-white/15 backdrop-blur"
                title={item.label}
              >
                <span>{item.icon}</span>
                <span className="absolute -right-1 -top-1 grid h-5 min-w-5 place-items-center rounded-full bg-emerald-400 px-1 text-[10px] font-black text-slate-950 ring-2 ring-slate-950">
                  {item.value}
                </span>
              </div>
            ))}
          </div>
        </section>

        <section className={`${dark ? "px-3 pb-5 pt-3" : "px-3 pb-8 pt-3 md:px-4"}`}>
          <div className="flex items-center justify-start gap-2">
            {[
              ["♡", "Like"],
              ["↗", "Share"],
              ["🔖", "Save"],
            ].map(([icon, label]) => (
              <button
                key={label}
                type="button"
                onClick={label === "Share" ? () => copyDemoListingLink(selectedProperty) : undefined}
                className={`${dark ? "bg-white/8 text-white ring-white/10 hover:bg-white/12" : "bg-white text-slate-950 ring-slate-200 hover:bg-slate-50"} grid h-10 w-10 place-items-center rounded-full text-lg font-black shadow-sm ring-1 transition active:scale-95`}
                title={label}
              >
                {icon}
              </button>
            ))}
          </div>

          <div className="mt-4 grid gap-4 lg:grid-cols-[1fr_22rem]">
            <div className={`${dark ? "bg-white/6 ring-white/10" : "bg-white ring-slate-200"} rounded-[1.5rem] p-4 ring-1`}>
              <p className={`${dark ? "text-emerald-300" : "text-emerald-600"} text-[11px] font-black uppercase tracking-[0.22em]`}>
                Description
              </p>
              <p className={`${dark ? "text-white/70" : "text-slate-600"} mt-3 text-sm font-semibold leading-6`}>
                {safeText(selectedProperty.description) ||
                  "This property detail page is designed to become an immersive proof-and-action page: media first, key facts on the image, social actions below, then description and next steps."}
              </p>
            </div>

            <aside className="rounded-[1.5rem] bg-slate-950 p-4 text-white shadow-xl ring-1 ring-white/10">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-300">
                Action
              </p>
              <h3 className="mt-2 text-lg font-black">Interested?</h3>
              <p className="mt-2 text-xs font-semibold leading-5 text-white/60">
                Contact the owner, share the listing, or ask Navaxi AI to help with next steps.
              </p>

              <div className="mt-4 grid gap-2">
                <button type="button" className="rounded-full bg-emerald-400 px-4 py-3 text-sm font-black text-slate-950">
                  Contact Owner
                </button>
                <button
                  type="button"
                  onClick={() => copyDemoListingLink(selectedProperty)}
                  className="rounded-full bg-white/10 px-4 py-3 text-sm font-black text-white"
                >
                  Copy Share Link
                </button>
                <button type="button" className="rounded-full bg-white/10 px-4 py-3 text-sm font-black text-white">
                  Contact AI
                </button>
              </div>

              <button type="button" className="mt-4 text-xs font-black uppercase tracking-[0.18em] text-red-300 underline-offset-4 hover:underline">
                Report Listing
              </button>
            </aside>
          </div>

          <div className={`${dark ? "bg-white/6 ring-white/10" : "bg-white ring-slate-200"} mt-4 rounded-[1.5rem] p-4 ring-1`}>
            <p className={`${dark ? "text-emerald-300" : "text-emerald-600"} text-[11px] font-black uppercase tracking-[0.22em]`}>
              AI Property Intelligence
            </p>
            <h3 className={`${dark ? "text-white" : "text-slate-950"} mt-2 text-xl font-black`}>
              Reserved intelligence section
            </h3>
            <p className={`${dark ? "text-white/60" : "text-slate-600"} mt-2 text-sm font-semibold leading-6`}>
              Future data can include verification notes, pricing context, legal awareness, missing information,
              location risk signals, media quality checks, and Navaxi recommendations.
            </p>
          </div>
        </section>
      </div>
    );
  }

'@

if ($content.Contains($detailAnchor) -and $content -notmatch "renderPropertyDetailExperience") {
  $content = $content.Replace($detailAnchor, $detailExperience + $detailAnchor)
}

# 6) Replace chatbot Detail + Regular Detail functions with the shared renderer.
$detailFunctionsPattern = '(?s)  function renderDetailMode\(\) \{.*?\n  function renderChatMode\(\) \{'

$detailFunctionsReplacement = @'
  function renderDetailMode() {
    return renderPropertyDetailExperience("dark");
  }

  function renderRegularDetailMode() {
    return renderPropertyDetailExperience("light");
  }

  function renderChatMode() {
'@

if (-not [regex]::IsMatch($content, $detailFunctionsPattern)) {
  throw "Could not find renderDetailMode/renderRegularDetailMode block. Stop before patching."
}

$content = [regex]::Replace($content, $detailFunctionsPattern, $detailFunctionsReplacement, 1)

# 7) Replace regular page-canvas Detail branch with shared light renderer.
$canvasDetailPattern = '(?s)    if \(\(activeMode === "detail" \|\| activeMode === "regularDetail"\) && selectedProperty\) \{.*?\n    if \(activeMode === "maindesk"\) \{'

$canvasDetailReplacement = @'
    if (activeMode === "detail" || activeMode === "regularDetail") {
      return renderPropertyDetailExperience("light");
    }

    if (activeMode === "maindesk") {
'@

if (-not [regex]::IsMatch($content, $canvasDetailPattern)) {
  throw "Could not find regular page-canvas Detail branch. Stop before patching."
}

$content = [regex]::Replace($content, $canvasDetailPattern, $canvasDetailReplacement, 1)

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

Write-Host "Property detail hero v1 integrated. Build green."
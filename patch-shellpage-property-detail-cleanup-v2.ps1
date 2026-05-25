$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-property-detail-cleanup-v2-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-property-detail-cleanup-v2-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Reduce the mysterious top padding for Detail/Regular Detail only.
# Browse keeps edge grid behavior. Other modes keep pt-24.
$oldCanvasSection = 'className={`mx-auto min-h-screen max-w-7xl pb-28 pt-24 ${["browse", "detail", "regularDetail"].includes(activeMode) ? "px-0 lg:px-4" : "px-4"}`}'
$newCanvasSection = 'className={`mx-auto min-h-screen max-w-7xl pb-28 ${["detail", "regularDetail"].includes(activeMode) ? "pt-[4.35rem] md:pt-[4.35rem] lg:pt-[4.7rem]" : "pt-24"} ${["browse", "detail", "regularDetail"].includes(activeMode) ? "px-0 lg:px-4" : "px-4"}`}'

if (-not $content.Contains($oldCanvasSection)) {
  throw "Could not find page-canvas section wrapper. Stop before patching."
}

$content = $content.Replace($oldCanvasSection, $newCanvasSection)

# 2) Replace emoji dimension icons with clean text/icon abbreviations.
$content = $content.Replace('icon: "🛏"', 'icon: "BED"')
$content = $content.Replace('icon: "🛁"', 'icon: "BTH"')
$content = $content.Replace('icon: "🅿"', 'icon: "P"')
$content = $content.Replace('icon: "▣"', 'icon: "SQ"')

# Tighten dimension icon display for text abbreviations.
$content = $content.Replace(
  'className="relative grid h-9 w-9 place-items-center rounded-2xl bg-slate-950/60 text-base text-white shadow-xl ring-1 ring-white/15 backdrop-blur"',
  'className="relative grid h-9 w-9 place-items-center rounded-2xl bg-slate-950/60 text-[10px] font-black text-white shadow-xl ring-1 ring-white/15 backdrop-blur"'
)

# 3) Replace strange Like/Share/Save symbols with clear compact text labels.
$oldSocial = @'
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
'@

$newSocial = @'
            {[
              ["Like", "Like"],
              ["Share", "Share"],
              ["Save", "Save"],
            ].map(([icon, label]) => (
              <button
                key={label}
                type="button"
                onClick={label === "Share" ? () => copyDemoListingLink(selectedProperty) : undefined}
                className={`${dark ? "bg-white/8 text-white ring-white/10 hover:bg-white/12" : "bg-white text-slate-950 ring-slate-200 hover:bg-slate-50"} h-9 rounded-full px-3 text-[11px] font-black shadow-sm ring-1 transition active:scale-95`}
                title={label}
              >
                {icon}
              </button>
            ))}
'@

if (-not $content.Contains($oldSocial)) {
  throw "Could not find social action row block. Stop before patching."
}

$content = $content.Replace($oldSocial, $newSocial)

# 4) Replace the large CTA aside with a compact one-line CTA strip.
$oldCtaAside = @'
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
'@

$newCtaAside = @'
            <aside className="rounded-[1.5rem] bg-slate-950 p-3 text-white shadow-xl ring-1 ring-white/10">
              <div className="flex flex-wrap items-center gap-2">
                <button type="button" className="rounded-full bg-emerald-400 px-4 py-2.5 text-xs font-black text-slate-950">
                  Contact Owner
                </button>
                <button
                  type="button"
                  onClick={() => copyDemoListingLink(selectedProperty)}
                  className="rounded-full bg-white/10 px-4 py-2.5 text-xs font-black text-white"
                >
                  Share Link
                </button>
                <button type="button" className="rounded-full bg-white/10 px-4 py-2.5 text-xs font-black text-white">
                  Contact AI
                </button>
                <button type="button" className="ml-auto text-[10px] font-black uppercase tracking-[0.16em] text-red-300 underline-offset-4 hover:underline">
                  Report
                </button>
              </div>
            </aside>
'@

if (-not $content.Contains($oldCtaAside)) {
  throw "Could not find large CTA aside block. Stop before patching."
}

$content = $content.Replace($oldCtaAside, $newCtaAside)

# 5) Make the description + CTA grid less tall by letting CTA sit naturally.
$content = $content.Replace(
  'className="mt-4 grid gap-4 lg:grid-cols-[1fr_22rem]"',
  'className="mt-4 grid gap-3 lg:grid-cols-[1fr_auto] lg:items-start"'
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

Write-Host "Property Detail cleanup v2 patched. Build green."
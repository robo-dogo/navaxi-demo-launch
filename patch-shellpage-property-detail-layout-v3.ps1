$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-property-detail-layout-v3-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-property-detail-layout-v3-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Reduce Detail-only top gap further.
$content = $content.Replace(
  'pt-[4.35rem] md:pt-[4.35rem] lg:pt-[4.7rem]',
  'pt-[3.25rem] md:pt-[3.25rem] lg:pt-[3.5rem]'
)

# 2) Rename Contact AI to Use AI wherever visible.
$content = $content.Replace("Contact AI", "Use AI")

# 3) Replace the Description + CTA block with:
# social actions remain above,
# then one-line CTA,
# then Description,
# then Details table.
$oldBlock = @'
          <div className="mt-4 grid gap-3 lg:grid-cols-[1fr_auto] lg:items-start">
            <div className={`${dark ? "bg-white/6 ring-white/10" : "bg-white ring-slate-200"} rounded-[1.5rem] p-4 ring-1`}>
              <p className={`${dark ? "text-emerald-300" : "text-emerald-600"} text-[11px] font-black uppercase tracking-[0.22em]`}>
                Description
              </p>
              <p className={`${dark ? "text-white/70" : "text-slate-600"} mt-3 text-sm font-semibold leading-6`}>
                {safeText(selectedProperty.description) ||
                  "This property detail page is designed to become an immersive proof-and-action page: media first, key facts on the image, social actions below, then description and next steps."}
              </p>
            </div>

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
                  Use AI
                </button>
                <button type="button" className="ml-auto text-[10px] font-black uppercase tracking-[0.16em] text-red-300 underline-offset-4 hover:underline">
                  Report
                </button>
              </div>
            </aside>
          </div>
'@

$newBlock = @'
          <div className="mt-3 flex flex-wrap items-center gap-2">
            <button type="button" className="rounded-full bg-emerald-400 px-4 py-2.5 text-xs font-black text-slate-950 shadow-sm">
              Contact Owner
            </button>
            <button type="button" className={`${dark ? "bg-white/8 text-white ring-white/10 hover:bg-white/12" : "bg-white text-slate-950 ring-slate-200 hover:bg-slate-50"} rounded-full px-4 py-2.5 text-xs font-black shadow-sm ring-1 transition active:scale-95`}>
              Use AI
            </button>
          </div>

          <div className={`${dark ? "bg-white/6 ring-white/10" : "bg-white ring-slate-200"} mt-4 rounded-[1.5rem] p-4 ring-1`}>
            <p className={`${dark ? "text-emerald-300" : "text-emerald-600"} text-[11px] font-black uppercase tracking-[0.22em]`}>
              Description
            </p>
            <p className={`${dark ? "text-white/70" : "text-slate-600"} mt-3 text-sm font-semibold leading-6`}>
              {safeText(selectedProperty.description) ||
                "This property detail page is designed to become an immersive proof-and-action page: media first, key facts on the image, social actions below, then description and next steps."}
            </p>
          </div>

          <div className={`${dark ? "bg-white/6 ring-white/10" : "bg-white ring-slate-200"} mt-4 rounded-[1.5rem] p-4 ring-1`}>
            <p className={`${dark ? "text-emerald-300" : "text-emerald-600"} text-[11px] font-black uppercase tracking-[0.22em]`}>
              Details
            </p>

            <div className="mt-3 overflow-hidden rounded-[1.1rem] ring-1 ring-slate-200/20">
              {[
                ["Title", safeText(selectedProperty.title) || "Selected property"],
                ["Location", safeText(selectedProperty.location) || safeText(selectedProperty.city) || "Location pending"],
                ["Price", safeText(selectedProperty.price) || "On request"],
                ["Type", safeText(selectedProperty.type) || "Property"],
                ["Bedrooms", safeText(selectedProperty.bedrooms) || "-"],
                ["Bathrooms", safeText((selectedProperty as Record<string, unknown>).bathrooms) || "2"],
                ["Parking", safeText((selectedProperty as Record<string, unknown>).parking) || "1"],
                ["Area", safeText(selectedProperty.area) || "Area pending"],
                ["Status", safeText(selectedProperty.status) || "Verification pending"],
              ].map(([label, value], index) => (
                <div
                  key={label}
                  className={`${dark ? index % 2 === 0 ? "bg-white/5" : "bg-white/[0.025]" : index % 2 === 0 ? "bg-slate-50" : "bg-white"} grid grid-cols-[8rem_1fr] gap-3 px-3 py-2 text-sm`}
                >
                  <p className={`${dark ? "text-white/40" : "text-slate-400"} font-black uppercase tracking-[0.14em] text-[10px]`}>
                    {label}
                  </p>
                  <p className={`${dark ? "text-white/80" : "text-slate-700"} font-bold`}>
                    {value}
                  </p>
                </div>
              ))}
            </div>
          </div>
'@

if (-not $content.Contains($oldBlock)) {
  throw "Could not find current Description + CTA block. Stop before patching."
}

$content = $content.Replace($oldBlock, $newBlock)

# 4) Replace AI section with AI section + Report section at the bottom.
$oldAiBlock = @'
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
'@

$newAiBlock = @'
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

          <div className={`${dark ? "bg-red-400/10 ring-red-300/20" : "bg-red-50 ring-red-200"} mt-4 rounded-[1.5rem] p-4 ring-1`}>
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-red-500">
              Report Listing
            </p>
            <p className={`${dark ? "text-white/65" : "text-slate-600"} mt-2 text-sm font-semibold leading-6`}>
              Report this listing if the information looks misleading, unsafe, duplicated, suspicious, or legally unclear.
            </p>
            <button type="button" className="mt-3 rounded-full bg-red-500 px-4 py-2.5 text-xs font-black text-white shadow-sm transition active:scale-95">
              Report Listing
            </button>
          </div>
'@

if (-not $content.Contains($oldAiBlock)) {
  throw "Could not find AI Property Intelligence block. Stop before patching."
}

$content = $content.Replace($oldAiBlock, $newAiBlock)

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

Write-Host "Property Detail layout v3 patched. Build green."
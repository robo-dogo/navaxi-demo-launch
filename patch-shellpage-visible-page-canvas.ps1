$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-visible-page-canvas-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-visible-page-canvas-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

$anchor = '<main className="min-h-screen bg-[#f8fafc] text-slate-950">'

$insert = @'
<main className="min-h-screen bg-[#f8fafc] text-slate-950">
      <section className="mx-auto min-h-screen max-w-7xl px-4 pb-28 pt-24">
        <div className="rounded-[2rem] bg-white/85 p-4 shadow-xl ring-1 ring-slate-200/80 backdrop-blur md:p-6">
          <div className="flex flex-wrap items-start justify-between gap-4">
            <div>
              <p className="text-[11px] font-black uppercase tracking-[0.25em] text-emerald-600">
                Shellpage canvas
              </p>
              <h1 className="mt-2 text-3xl font-black tracking-tight text-slate-950">
                Regular website preview area
              </h1>
              <p className="mt-2 max-w-2xl text-sm font-semibold leading-6 text-slate-500">
                This is the normal page area. The floating AI shell can show AI Browse,
                AI List, and AI Detail, while this canvas can show regular page versions.
              </p>
            </div>

            <div className="rounded-full bg-slate-950 px-4 py-2 text-xs font-black text-white">
              {activeMode === "regularDetail" ? "Regular Detail active" : "AI shell mode active"}
            </div>
          </div>

          <div className="mt-6">
            {activeMode === "regularDetail" && selectedProperty ? (
              <div className="overflow-hidden rounded-[1.7rem] bg-[#f8fafc] shadow-inner ring-1 ring-slate-200">
                <img
                  src={normalizeImageSrc(selectedProperty.image)}
                  alt={safeText(selectedProperty.title) || "Property detail"}
                  className="h-64 w-full object-cover md:h-80"
                />

                <div className="grid gap-5 p-4 md:grid-cols-[1fr_20rem] md:p-6">
                  <div>
                    <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                      Regular property detail
                    </p>

                    <h2 className="mt-2 text-3xl font-black tracking-tight">
                      {safeText(selectedProperty.title) || "Selected property"}
                    </h2>

                    <p className="mt-2 text-sm font-semibold text-slate-500">
                      {safeText(selectedProperty.location) || safeText(selectedProperty.city)}
                    </p>

                    <div className="mt-4 grid grid-cols-2 gap-2 md:grid-cols-4">
                      {[
                        ["Price", safeText(selectedProperty.price) || "On request"],
                        ["Type", safeText(selectedProperty.type) || "Property"],
                        ["Beds", safeText(selectedProperty.bedrooms) || "-"],
                        ["Area", safeText(selectedProperty.area) || "-"],
                      ].map(([label, value]) => (
                        <div key={label} className="rounded-2xl bg-white p-3 ring-1 ring-slate-200">
                          <p className="text-[10px] font-black uppercase tracking-[0.14em] text-slate-400">
                            {label}
                          </p>
                          <p className="mt-1 text-sm font-black text-slate-950">{value}</p>
                        </div>
                      ))}
                    </div>

                    <p className="mt-4 text-sm font-semibold leading-6 text-slate-600">
                      {safeText(selectedProperty.description) ||
                        "This is the regular non-chatbot property detail version. It can be used when a business wants a normal website page instead of an AI-shell-first page."}
                    </p>
                  </div>

                  <aside className="rounded-[1.5rem] bg-slate-950 p-4 text-white shadow-xl">
                    <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-300">
                      Inquiry
                    </p>
                    <h3 className="mt-2 text-lg font-black">Interested?</h3>
                    <p className="mt-2 text-xs font-semibold leading-5 text-white/60">
                      Contact the owner, ask for a callback, or request human verification support.
                    </p>

                    <div className="mt-4 grid gap-2">
                      <button type="button" className="rounded-full bg-emerald-400 px-4 py-3 text-sm font-black text-slate-950">
                        Contact Owner
                      </button>
                      <button type="button" className="rounded-full bg-white/10 px-4 py-3 text-sm font-black text-white">
                        Ask AI
                      </button>
                    </div>
                  </aside>
                </div>
              </div>
            ) : (
              <div className="grid gap-3 md:grid-cols-3">
                {[
                  ["AI Browse", "Browse properties inside the floating AI shell."],
                  ["AI List", "Show the guided listing journey inside the chatbot screen."],
                  ["AI Detail", "Open a property decision page inside the AI shell."],
                ].map(([title, body]) => (
                  <div key={title} className="rounded-[1.5rem] bg-[#f8fafc] p-4 ring-1 ring-slate-200">
                    <h2 className="text-lg font-black text-slate-950">{title}</h2>
                    <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">{body}</p>
                  </div>
                ))}
              </div>
            )}
          </div>
        </div>
      </section>
'@

if (-not $content.Contains($anchor)) {
  throw "Could not find shellpage main opening tag. Stop before patching."
}

$content = $content.Replace($anchor, $insert)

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

Write-Host "Visible shellpage page canvas added. Build green."
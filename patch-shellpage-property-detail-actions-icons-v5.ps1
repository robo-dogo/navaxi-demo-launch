$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-property-detail-actions-icons-v5-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-property-detail-actions-icons-v5-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Restore media arrows to < and > instead of Prev / Next.
$content = $content.Replace(">Prev</button>", ">&lt;</button>")
$content = $content.Replace(">Next</button>", ">&gt;</button>")

# Also handle formatted multiline text nodes if present.
$content = $content.Replace(@'
            Prev
          </button>
'@, @'
            {"<"}
          </button>
'@)

$content = $content.Replace(@'
            Next
          </button>
'@, @'
            {">"}
          </button>
'@)

# 2) Make arrow buttons circular again after text labels are removed.
$content = $content.Replace(
  'className="absolute left-2 top-1/2 z-30 grid h-9 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 px-3 text-[11px] font-black uppercase tracking-[0.12em] text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/70 active:scale-95"',
  'className="absolute left-2 top-1/2 z-30 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-xl font-black text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/70 active:scale-95"'
)

$content = $content.Replace(
  'className="absolute right-2 top-1/2 z-30 grid h-9 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 px-3 text-[11px] font-black uppercase tracking-[0.12em] text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/70 active:scale-95"',
  'className="absolute right-2 top-1/2 z-30 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-xl font-black text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/70 active:scale-95"'
)

# 3) Add one more placeholder dimension so the vertical stack proves the intended pattern.
# Keep it demo-safe; real values come later from property data/admin fields.
$oldDimensions = @'
      {
        icon: "parking",
        label: "Parking",
        value: safeText((selectedProperty as Record<string, unknown>).parking) || "1",
      },
'@

$newDimensions = @'
      {
        icon: "parking",
        label: "Parking",
        value: safeText((selectedProperty as Record<string, unknown>).parking) || "1",
      },
      {
        icon: "floor",
        label: "Floor",
        value: safeText((selectedProperty as Record<string, unknown>).floor) || "1",
      },
'@

if ($content.Contains($oldDimensions) -and $content -notmatch 'icon: "floor"') {
  $content = $content.Replace($oldDimensions, $newDimensions)
}

# 4) Reduce bottom-left title block width so it never runs under the icon grid.
$content = $content.Replace(
  'className="absolute bottom-0 left-0 z-20 max-w-[72%] rounded-tr-2xl bg-slate-950/55 px-3 py-2 shadow-[0_2px_10px_rgba(0,0,0,0.45)] backdrop-blur-[1px]"',
  'className="absolute bottom-0 left-0 z-20 max-w-[58%] rounded-tr-2xl bg-slate-950/55 px-3 py-2 shadow-[0_2px_10px_rgba(0,0,0,0.45)] backdrop-blur-[1px]"'
)

# 5) Move dimension icons into a right-anchored vertical grid.
$content = $content.Replace(
  'className="absolute bottom-2 right-2 z-20 flex max-w-[46%] flex-wrap justify-end gap-2"',
  'className="absolute bottom-2 right-0 z-20 grid max-h-[11rem] grid-flow-col grid-rows-4 justify-end gap-1 pr-1"'
)

# 6) Add SVG handling for the new floor icon.
$oldSvgConditional = @'
                ) : (
                  <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                    <path d="M7 20V4h7a4 4 0 0 1 0 8H7" />
                    <path d="M7 12h7" />
                  </svg>
                )}
'@

$newSvgConditional = @'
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
'@

if ($content.Contains($oldSvgConditional)) {
  $content = $content.Replace($oldSvgConditional, $newSvgConditional)
}

# 7) Merge Like/Share/Save + Contact Owner/Use AI/View in 3D Map into ONE row.
$oldSocialAndCta = @'
          <div className="flex flex-nowrap items-center justify-start gap-2 overflow-x-auto">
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
          </div>

          <div className="mt-3 flex flex-nowrap items-center gap-2 overflow-x-auto">
            <button type="button" className="shrink-0 rounded-full bg-emerald-400 px-4 py-2.5 text-xs font-black text-slate-950 shadow-sm">
              Contact Owner
            </button>
            <button type="button" className={`${dark ? "bg-white/8 text-white ring-white/10 hover:bg-white/12" : "bg-white text-slate-950 ring-slate-200 hover:bg-slate-50"} shrink-0 rounded-full px-4 py-2.5 text-xs font-black shadow-sm ring-1 transition active:scale-95`}>
              Use AI
            </button>
            <button type="button" className={`${dark ? "bg-white/8 text-white ring-white/10 hover:bg-white/12" : "bg-white text-slate-950 ring-slate-200 hover:bg-slate-50"} shrink-0 rounded-full px-4 py-2.5 text-xs font-black shadow-sm ring-1 transition active:scale-95`}>
              View in 3D Map
            </button>
          </div>
'@

$newSocialAndCta = @'
          <div className="flex flex-nowrap items-center gap-2 overflow-x-auto">
            {[
              ["Like", "Like"],
              ["Share", "Share"],
              ["Save", "Save"],
            ].map(([icon, label]) => (
              <button
                key={label}
                type="button"
                onClick={label === "Share" ? () => copyDemoListingLink(selectedProperty) : undefined}
                className={`${dark ? "bg-white/8 text-white ring-white/10 hover:bg-white/12" : "bg-white text-slate-950 ring-slate-200 hover:bg-slate-50"} h-9 shrink-0 rounded-full px-3 text-[11px] font-black shadow-sm ring-1 transition active:scale-95`}
                title={label}
              >
                {icon}
              </button>
            ))}

            <div className="min-w-3 flex-1" />

            <button type="button" className="shrink-0 rounded-full bg-emerald-400 px-4 py-2.5 text-xs font-black text-slate-950 shadow-sm">
              Contact Owner
            </button>
            <button type="button" className={`${dark ? "bg-white/8 text-white ring-white/10 hover:bg-white/12" : "bg-white text-slate-950 ring-slate-200 hover:bg-slate-50"} shrink-0 rounded-full px-4 py-2.5 text-xs font-black shadow-sm ring-1 transition active:scale-95`}>
              Use AI
            </button>
            <button type="button" className={`${dark ? "bg-white/8 text-white ring-white/10 hover:bg-white/12" : "bg-white text-slate-950 ring-slate-200 hover:bg-slate-50"} shrink-0 rounded-full px-4 py-2.5 text-xs font-black shadow-sm ring-1 transition active:scale-95`}>
              View in 3D Map
            </button>
          </div>
'@

if (-not $content.Contains($oldSocialAndCta)) {
  throw "Could not find current social + CTA rows. Stop before patching."
}

$content = $content.Replace($oldSocialAndCta, $newSocialAndCta)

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

Write-Host "Property Detail action row and dimension icon grid patched. Build green."
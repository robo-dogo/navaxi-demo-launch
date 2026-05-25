$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-property-detail-cleanup-v4-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-property-detail-cleanup-v4-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Reduce Detail-only top gap a little more.
$content = $content.Replace(
  'pt-[3.25rem] md:pt-[3.25rem] lg:pt-[3.5rem]',
  'pt-[2.85rem] md:pt-[2.85rem] lg:pt-[3.1rem]'
)

# 2) Remove the "Verified" text pill. Keep only the green verified badge.
$verifiedPill = @'
            <span className="rounded-full bg-slate-950/60 px-2 py-1 text-[10px] font-black uppercase tracking-[0.12em] text-white shadow-md backdrop-blur">
              Verified
            </span>
'@

$content = $content.Replace($verifiedPill, "")

# 3) Replace media arrow symbols with clean text buttons.
$content = $content.Replace(
  'className="absolute left-2 top-1/2 z-30 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-xl font-black text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/70 active:scale-95"',
  'className="absolute left-2 top-1/2 z-30 grid h-9 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 px-3 text-[11px] font-black uppercase tracking-[0.12em] text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/70 active:scale-95"'
)

$content = $content.Replace(
  'className="absolute right-2 top-1/2 z-30 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-xl font-black text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/70 active:scale-95"',
  'className="absolute right-2 top-1/2 z-30 grid h-9 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 px-3 text-[11px] font-black uppercase tracking-[0.12em] text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/70 active:scale-95"'
)

$content = $content.Replace(
  @'
            ‹
'@,
  @'
            Prev
'@
)

$content = $content.Replace(
  @'
            ›
'@,
  @'
            Next
'@
)

# 4) Remove sq.ft / area from bottom-right icon cluster and replace text abbreviations with clean SVG-style icons.
$dimensionPattern = '(?s)    const dimensionItems = \[.*?\n    \];\s*\n\s*const moveMedia'

$dimensionReplacement = @'
    const dimensionItems = [
      {
        icon: "bed",
        label: "Bedrooms",
        value: safeText(selectedProperty.bedrooms) || "-",
      },
      {
        icon: "bath",
        label: "Bathrooms",
        value: safeText((selectedProperty as Record<string, unknown>).bathrooms) || "2",
      },
      {
        icon: "parking",
        label: "Parking",
        value: safeText((selectedProperty as Record<string, unknown>).parking) || "1",
      },
    ];

    const moveMedia
'@

if (-not [regex]::IsMatch($content, $dimensionPattern)) {
  throw "Could not find dimensionItems block. Stop before patching."
}

$content = [regex]::Replace($content, $dimensionPattern, $dimensionReplacement, 1)

$oldIconSpan = @'
                <span>{item.icon}</span>
'@

$newIconSpan = @'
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
                ) : (
                  <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                    <path d="M7 20V4h7a4 4 0 0 1 0 8H7" />
                    <path d="M7 12h7" />
                  </svg>
                )}
'@

if (-not $content.Contains($oldIconSpan)) {
  throw "Could not find dimension icon span. Stop before patching."
}

$content = $content.Replace($oldIconSpan, $newIconSpan)

# 5) Keep social and CTA buttons in clean one-line rows where possible.
$content = $content.Replace(
  'className="flex items-center justify-start gap-2"',
  'className="flex flex-nowrap items-center justify-start gap-2 overflow-x-auto"'
)

$content = $content.Replace(
  'className="mt-3 flex flex-wrap items-center gap-2"',
  'className="mt-3 flex flex-nowrap items-center gap-2 overflow-x-auto"'
)

# 6) Add View in 3D Map to CTA row and keep only Contact Owner + Use AI + View in 3D Map.
$oldCtaRow = @'
          <div className="mt-3 flex flex-nowrap items-center gap-2 overflow-x-auto">
            <button type="button" className="rounded-full bg-emerald-400 px-4 py-2.5 text-xs font-black text-slate-950 shadow-sm">
              Contact Owner
            </button>
            <button type="button" className={`${dark ? "bg-white/8 text-white ring-white/10 hover:bg-white/12" : "bg-white text-slate-950 ring-slate-200 hover:bg-slate-50"} rounded-full px-4 py-2.5 text-xs font-black shadow-sm ring-1 transition active:scale-95`}>
              Use AI
            </button>
          </div>
'@

$newCtaRow = @'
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

if (-not $content.Contains($oldCtaRow)) {
  throw "Could not find CTA row. Stop before patching."
}

$content = $content.Replace($oldCtaRow, $newCtaRow)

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

Write-Host "Property Detail cleanup v4 patched. Build green."
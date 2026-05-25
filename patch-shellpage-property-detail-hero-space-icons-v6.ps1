$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-property-detail-hero-space-icons-v6-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-property-detail-hero-space-icons-v6-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Reduce Detail-only page top padding further if current patched value exists.
$content = $content.Replace(
  'pt-[2.85rem] md:pt-[2.85rem] lg:pt-[3.1rem]',
  'pt-[2.35rem] md:pt-[2.35rem] lg:pt-[2.65rem]'
)

$content = $content.Replace(
  'pt-[3.25rem] md:pt-[3.25rem] lg:pt-[3.5rem]',
  'pt-[2.35rem] md:pt-[2.35rem] lg:pt-[2.65rem]'
)

$content = $content.Replace(
  'pt-[4.35rem] md:pt-[4.35rem] lg:pt-[4.7rem]',
  'pt-[2.35rem] md:pt-[2.35rem] lg:pt-[2.65rem]'
)

# 2) Make the Detail hero taller so the media arrows sit clear of the bottom-right icons.
$content = $content.Replace(
  'className="relative h-[50svh] min-h-[20rem] overflow-hidden bg-slate-950"',
  'className="relative h-[56svh] min-h-[22rem] overflow-hidden bg-slate-950"'
)

# 3) Move media arrows slightly upward from exact center to avoid the lower-right data/icon zone.
$content = $content.Replace(
  'className="absolute left-2 top-1/2 z-30 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-xl font-black text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/70 active:scale-95"',
  'className="absolute left-2 top-[44%] z-30 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-xl font-black text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/70 active:scale-95"'
)

$content = $content.Replace(
  'className="absolute right-2 top-1/2 z-30 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-xl font-black text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/70 active:scale-95"',
  'className="absolute right-2 top-[44%] z-30 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-xl font-black text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/70 active:scale-95"'
)

# 4) Ensure arrow labels are < and >.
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

# 5) Keep title/location block away from the bottom-right icon grid.
$content = $content.Replace(
  'className="absolute bottom-0 left-0 z-20 max-w-[72%] rounded-tr-2xl bg-slate-950/55 px-3 py-2 shadow-[0_2px_10px_rgba(0,0,0,0.45)] backdrop-blur-[1px]"',
  'className="absolute bottom-0 left-0 z-20 max-w-[54%] rounded-tr-2xl bg-slate-950/55 px-3 py-2 shadow-[0_2px_10px_rgba(0,0,0,0.45)] backdrop-blur-[1px]"'
)

$content = $content.Replace(
  'className="absolute bottom-0 left-0 z-20 max-w-[58%] rounded-tr-2xl bg-slate-950/55 px-3 py-2 shadow-[0_2px_10px_rgba(0,0,0,0.45)] backdrop-blur-[1px]"',
  'className="absolute bottom-0 left-0 z-20 max-w-[54%] rounded-tr-2xl bg-slate-950/55 px-3 py-2 shadow-[0_2px_10px_rgba(0,0,0,0.45)] backdrop-blur-[1px]"'
)

# 6) Move bottom-right icons into a compact lower-right grid.
# This avoids one tall vertical column clashing with the > button.
$content = $content.Replace(
  'className="absolute bottom-2 right-0 z-20 grid max-h-[11rem] grid-flow-col grid-rows-4 justify-end gap-1 pr-1"',
  'className="absolute bottom-2 right-1 z-20 grid grid-cols-2 gap-1"'
)

$content = $content.Replace(
  'className="absolute bottom-2 right-2 z-20 flex max-w-[46%] flex-wrap justify-end gap-2"',
  'className="absolute bottom-2 right-1 z-20 grid grid-cols-2 gap-1"'
)

# 7) Make each icon smaller so the compact grid stays inside the bottom-right safe zone.
$content = $content.Replace(
  'className="relative grid h-9 w-9 place-items-center rounded-2xl bg-slate-950/60 text-[10px] font-black text-white shadow-xl ring-1 ring-white/15 backdrop-blur"',
  'className="relative grid h-8 w-8 place-items-center rounded-xl bg-slate-950/60 text-[10px] font-black text-white shadow-xl ring-1 ring-white/15 backdrop-blur"'
)

$content = $content.Replace(
  'className="relative grid h-9 w-9 place-items-center rounded-2xl bg-slate-950/60 text-base text-white shadow-xl ring-1 ring-white/15 backdrop-blur"',
  'className="relative grid h-8 w-8 place-items-center rounded-xl bg-slate-950/60 text-[10px] font-black text-white shadow-xl ring-1 ring-white/15 backdrop-blur"'
)

$content = $content.Replace(
  'className="absolute -right-1 -top-1 grid h-5 min-w-5 place-items-center rounded-full bg-emerald-400 px-1 text-[10px] font-black text-slate-950 ring-2 ring-slate-950"',
  'className="absolute -right-1 -top-1 grid h-4 min-w-4 place-items-center rounded-full bg-emerald-400 px-1 text-[9px] font-black text-slate-950 ring-2 ring-slate-950"'
)

# 8) If the modern Detail uncaging conditional exists, ensure Detail is included.
$content = $content.Replace(
  'activeMode === "browse" ? "overflow-visible p-0" : "overflow-hidden p-2 md:p-3"',
  '["browse", "detail", "regularDetail"].includes(activeMode) ? "overflow-visible p-0" : "overflow-hidden p-2 md:p-3"'
)

$content = $content.Replace(
  'activeMode === "browse" ? "overflow-visible rounded-none bg-transparent p-0 ring-0" : "overflow-hidden rounded-[1.55rem] bg-white/5 p-2 ring-1 ring-white/10"',
  '["browse", "detail", "regularDetail"].includes(activeMode) ? "overflow-visible rounded-none bg-transparent p-0 ring-0" : "overflow-hidden rounded-[1.55rem] bg-white/5 p-2 ring-1 ring-white/10"'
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

Write-Host "Property Detail hero spacing and icon grid patched. Build green."
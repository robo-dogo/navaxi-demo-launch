$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-basic-view-floating-posts-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-basic-view-floating-posts-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# Basic View regular page:
# Remove the dark/navy post container background, border/ring, and heavy card shell.
# This lets each post feel like floating media/content on the regular page background.

# 1) Make regular Basic View background lighter and give vertical breathing room.
$content = $content.Replace(
  'surface === "regular" ? "min-h-screen bg-slate-200 pb-10"',
  'surface === "regular" ? "min-h-screen bg-slate-100 pb-12 pt-4"'
)

$content = $content.Replace(
  'surface === "regular" ? "min-h-screen bg-slate-200 pb-12 pt-4"',
  'surface === "regular" ? "min-h-screen bg-slate-100 pb-12 pt-4"'
)

# 2) Strengthen wrapper gap if present.
$content = $content.Replace(
  'surface === "regular" ? "grid gap-8"',
  'surface === "regular" ? "grid gap-12"'
)

$content = $content.Replace(
  'surface === "regular" ? "grid gap-10 px-0 pb-10"',
  'surface === "regular" ? "grid gap-12 px-0 pb-12"'
)

# 3) Replace regular Basic View article card styling.
# Handles multiple possible versions from previous patches.
$patterns = @(
  'surface === "regular" ? "min-h-[calc(100svh-5.25rem)] overflow-hidden rounded-[1.75rem] bg-slate-950 text-white shadow-xl ring-1 ring-slate-300/70" : "min-h-full overflow-hidden rounded-[1.35rem] bg-slate-950 text-white ring-1 ring-white/10"',
  'surface === "regular" ? "mb-10 min-h-[calc(100svh-5.25rem)] overflow-hidden rounded-[1.75rem] bg-slate-950 text-white shadow-xl ring-1 ring-slate-300/70" : "min-h-full overflow-hidden rounded-[1.35rem] bg-slate-950 text-white ring-1 ring-white/10"',
  'surface === "regular" ? "min-h-[calc(100svh-5.25rem)] rounded-[1.5rem]" : "min-h-full rounded-[1.25rem]"',
  'surface === "regular" ? "mb-10 min-h-[calc(100svh-5.25rem)] rounded-[1.5rem]" : "min-h-full rounded-[1.25rem]"'
)

$replacement = 'surface === "regular" ? "mb-12 min-h-[calc(100svh-5.25rem)] overflow-hidden bg-transparent text-slate-950 shadow-none ring-0" : "min-h-full overflow-hidden rounded-[1.35rem] bg-slate-950 text-white ring-1 ring-white/10"'

$changed = $false
foreach ($pattern in $patterns) {
  if ($content.Contains($pattern)) {
    $content = $content.Replace($pattern, $replacement)
    $changed = $true
  }
}

if (-not $changed) {
  # Regex fallback: target only the regular branch of the Basic View article class.
  $regex = 'surface === "regular" \? ".*?min-h-\[calc\(100svh-5\.25rem\)\].*?" : "min-h-full.*?bg-slate-950 text-white.*?"'
  if ([regex]::IsMatch($content, $regex)) {
    $content = [regex]::Replace($content, $regex, $replacement, 1)
    $changed = $true
  }
}

if (-not $changed) {
  throw "Could not find Basic View regular post container class. Stop before patching."
}

# 4) Remove rounded outer feel from the media block only on regular posts by keeping image full-width.
# Leave image itself dark-backed, because photos need a stable media surface.
$content = $content.Replace(
  'className="relative h-[70svh] min-h-[25rem] overflow-hidden bg-slate-900"',
  'className="relative h-[70svh] min-h-[25rem] overflow-hidden bg-slate-900 shadow-xl"'
)

# 5) Make Basic View text/actions readable on the now-light regular background.
# This affects shared renderer, but keeps chatbot readable because its post still has dark bg.
$content = $content.Replace(
  'className="px-3 py-3"',
  'className={`${surface === "regular" ? "px-3 py-3 text-slate-950" : "px-3 py-3"}`}'
)

$content = $content.Replace(
  'className="grid h-9 w-9 shrink-0 place-items-center rounded-full bg-white/8 text-white shadow-sm ring-1 ring-white/10 transition hover:bg-white/12 active:scale-95"',
  'className={`${surface === "regular" ? "bg-white text-slate-950 ring-slate-200 hover:bg-slate-50" : "bg-white/8 text-white ring-white/10 hover:bg-white/12"} grid h-9 w-9 shrink-0 place-items-center rounded-full shadow-sm ring-1 transition active:scale-95`}'
)

$content = $content.Replace(
  'className={`grid h-9 w-9 shrink-0 place-items-center rounded-full bg-white/8 text-white shadow-sm ring-1 ring-white/10 transition hover:bg-white/12 active:scale-95 ${',
  'className={`${surface === "regular" ? "bg-white text-slate-950 ring-slate-200 hover:bg-slate-50" : "bg-white/8 text-white ring-white/10 hover:bg-white/12"} grid h-9 w-9 shrink-0 place-items-center rounded-full shadow-sm ring-1 transition active:scale-95 ${'
)

$content = $content.Replace(
  'className="mt-3 line-clamp-1 text-lg font-black leading-tight"',
  'className={`${surface === "regular" ? "text-slate-950" : "text-white"} mt-3 line-clamp-1 text-lg font-black leading-tight`}'
)

$content = $content.Replace(
  'className="mt-3 flex w-full items-center justify-between rounded-[1.25rem] bg-white/6 px-4 py-3 text-left ring-1 ring-white/10 transition hover:bg-white/10 active:scale-[0.99]"',
  'className={`${surface === "regular" ? "bg-white text-slate-950 ring-slate-200 hover:bg-slate-50" : "bg-white/6 text-white ring-white/10 hover:bg-white/10"} mt-3 flex w-full items-center justify-between rounded-[1.25rem] px-4 py-3 text-left ring-1 transition active:scale-[0.99]`}'
)

$content = $content.Replace(
  'className="mt-1 block text-xs font-semibold text-white/50"',
  'className={`${surface === "regular" ? "text-slate-500" : "text-white/50"} mt-1 block text-xs font-semibold`}'
)

$content = $content.Replace(
  'className="grid h-7 w-7 place-items-center rounded-full bg-white/10 text-sm font-black text-white"',
  'className={`${surface === "regular" ? "bg-slate-950 text-white" : "bg-white/10 text-white"} grid h-7 w-7 place-items-center rounded-full text-sm font-black`}'
)

Set-Content -LiteralPath $file -Value $content -Encoding UTF8

cmd /c "npm run build > `"$buildOut`" 2>&1"
$code = $LASTEXITCODE

Write-Host ""
Write-Host "Backup:"
Write-Host $backup
Write-Host ""
Write-Host "Build output:"
Write-Host $buildOut
Write-Host ""

if ($code -ne 0) {
  Write-Host "Build failed. Open/send the build output file:"
  Write-Host $buildOut
  exit $code
}

Write-Host "Basic View regular posts made floating. Build green."
$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-browse-grid-uncage-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-browse-grid-uncage-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Uncage the chatbot screen payload wrapper only for Browse.
# Old wrapper keeps padding for every mode.
$oldPayloadOuter = 'className="min-h-0 overflow-hidden p-2 md:p-3"'
$newPayloadOuter = 'className={`min-h-0 ${activeMode === "browse" ? "overflow-visible p-0" : "overflow-hidden p-2 md:p-3"}`}'

if (-not $content.Contains($oldPayloadOuter) -and -not $content.Contains('activeMode === "browse" ? "overflow-visible p-0"')) {
  throw "Could not find chatbot payload outer wrapper. Stop before patching."
}

$content = $content.Replace($oldPayloadOuter, $newPayloadOuter)

# 2) Uncage the inner chatbot payload card only for Browse.
# Browse needs no internal rounded/padded cage because the photo grid itself is the surface.
$oldPayloadInner = 'className="h-full min-h-0 overflow-hidden rounded-[1.55rem] bg-white/5 p-2 ring-1 ring-white/10"'
$newPayloadInner = 'className={`h-full min-h-0 ${activeMode === "browse" ? "overflow-visible rounded-none bg-transparent p-0 ring-0" : "overflow-hidden rounded-[1.55rem] bg-white/5 p-2 ring-1 ring-white/10"}`}'

if (-not $content.Contains($oldPayloadInner) -and -not $content.Contains('activeMode === "browse" ? "overflow-visible rounded-none')) {
  throw "Could not find chatbot payload inner wrapper. Stop before patching."
}

$content = $content.Replace($oldPayloadInner, $newPayloadInner)

# 3) Uncage the regular page canvas section only for Browse.
# This removes page-canvas side padding on mobile/tablet Browse while preserving other modes.
$oldCanvasSection = 'className="mx-auto min-h-screen max-w-7xl px-4 pb-28 pt-24"'
$newCanvasSection = 'className={`mx-auto min-h-screen max-w-7xl pb-28 pt-24 ${activeMode === "browse" ? "px-0 lg:px-4" : "px-4"}`}'

if (-not $content.Contains($oldCanvasSection) -and -not $content.Contains('activeMode === "browse" ? "px-0 lg:px-4"')) {
  throw "Could not find regular page canvas section wrapper. Stop before patching."
}

$content = $content.Replace($oldCanvasSection, $newCanvasSection)

# 4) Uncage the regular page canvas card only for Browse.
# Other modes keep the white rounded card.
$oldCanvasCard = 'className="rounded-[2rem] bg-white/85 p-4 shadow-xl ring-1 ring-slate-200/80 backdrop-blur md:p-6"'
$newCanvasCard = 'className={`${activeMode === "browse" ? "rounded-none bg-transparent p-0 shadow-none ring-0 md:p-0" : "rounded-[2rem] bg-white/85 p-4 shadow-xl ring-1 ring-slate-200/80 backdrop-blur md:p-6"}`}'

if (-not $content.Contains($oldCanvasCard) -and -not $content.Contains('activeMode === "browse" ? "rounded-none bg-transparent')) {
  throw "Could not find regular page canvas card wrapper. Stop before patching."
}

$content = $content.Replace($oldCanvasCard, $newCanvasCard)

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

Write-Host "Browse photo grid uncaged for mobile/tablet edge-to-edge behavior. Build green."
$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-decouple-v6-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-decouple-v6-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

$oldOuter = @'
<section
        className={`fixed inset-x-0 top-[4.25rem] bottom-[3.35rem] z-40 mx-auto flex w-full flex-col gap-2 px-3 md:top-[4.45rem] md:bottom-[3.45rem] lg:top-[4.55rem] lg:bottom-4 lg:px-6 ${
          isOpen ? "justify-start" : "justify-start lg:justify-end"
        }`}
      >
'@

$newOuter = @'
<section className="fixed inset-x-0 bottom-[3.35rem] top-[7.85rem] z-40 mx-auto flex w-full flex-col gap-2 px-3 md:bottom-[3.45rem] md:top-[8.05rem] lg:bottom-[5.6rem] lg:top-[4.2rem] lg:px-6">
'@

if (-not $content.Contains($oldOuter)) {
  throw "Could not find coupled outer shell section. Stop."
}

$content = $content.Replace($oldOuter, $newOuter)

$oldComposer = @'
<div className="order-1 mx-auto w-full max-w-6xl lg:order-2">
          {composer}
        </div>
'@

$newComposer = @'
<div className="fixed inset-x-0 top-[4.25rem] z-50 mx-auto w-full max-w-6xl px-3 md:top-[4.45rem] lg:top-auto lg:bottom-4 lg:px-6">
          {composer}
        </div>
'@

if (-not $content.Contains($oldComposer)) {
  throw "Could not find composer wrapper. Stop."
}

$content = $content.Replace($oldComposer, $newComposer)

$oldPanel = @'
<div className="order-2 mx-auto min-h-0 w-full max-w-6xl flex-1 lg:order-1">
'@

$newPanel = @'
<div className="mx-auto h-full min-h-0 w-full max-w-6xl">
'@

if (-not $content.Contains($oldPanel)) {
  throw "Could not find panel wrapper. Stop."
}

$content = $content.Replace($oldPanel, $newPanel)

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

Write-Host "Shellpage v6 decoupled: promptbar is independent fixed layer; panel is separate fixed container."
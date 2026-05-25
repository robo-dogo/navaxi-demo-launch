$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-devtools-promptbar-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-devtools-promptbar-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

$content = $content.Replace(
  'className="min-h-screen bg-slate-950 text-white"',
  'className="min-h-screen bg-[#f8fafc] text-slate-950"'
)

$content = $content.Replace(
  'className="fixed inset-x-0 top-[4.25rem] z-50 mx-auto w-full max-w-6xl px-3 md:top-[4.45rem] lg:top-auto lg:bottom-4 lg:px-6"',
  'className="fixed inset-x-0 top-[55px] z-50 mx-auto w-full max-w-6xl px-3 md:top-[55px] lg:top-auto lg:bottom-4 lg:px-6"'
)

$content = $content.Replace(
  'className="flex min-h-[3.15rem] w-full items-center gap-1.5 rounded-[1.45rem] bg-slate-950 px-1.5 py-1.5 text-white shadow-2xl md:gap-2 md:px-2"',
  'className="flex min-h-[3.15rem] w-full items-center gap-1.5 rounded-[1.45rem] bg-slate-950 p-0 text-white shadow-2xl md:gap-2"'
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

Write-Host "Surgical DevTools values applied. Build green."
$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-chatbot-screen-top-104-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-chatbot-screen-top-104-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# Chatbot screen fixed panel: set mobile/tablet top to 104px.
# This targets the z-40 chatbot screen layer, not the z-50 promptbar.
$content = [regex]::Replace(
  $content,
  '(className="fixed inset-x-0 )top-\[[^\]]+\]( bottom-\[[^\]]+\] z-40[^"]*md:)top-\[[^\]]+\]',
  '${1}top-[104px]${2}top-[104px]',
  1
)

# Chatbot screen inner container: remove top border width visually.
# This targets the inner dark chatbot screen, not the promptbar.
$content = $content.Replace(
  'grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] overflow-hidden rounded-[1.84rem] bg-slate-950',
  'grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] overflow-hidden rounded-[1.84rem] border-t-0 bg-slate-950'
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

Write-Host "Chatbot screen patched: top 104px on mobile/tablet, border-top removed. Build green."
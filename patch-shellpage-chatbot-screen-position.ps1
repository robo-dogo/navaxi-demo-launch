$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-chatbot-screen-position-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-chatbot-screen-position-build-$stamp.txt"

if (-not (Test-Path $file)) {
  throw "Run this from project root: C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
}

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) White website background again.
$content = $content.Replace(
  'className="min-h-screen bg-slate-950 text-white"',
  'className="min-h-screen bg-[#f8fafc] text-slate-950"'
)

# 2) Promptbar: mobile/tablet fixed at 55px, desktop fixed bottom.
# Handles both <section> and <div> wrappers.
$content = [regex]::Replace(
  $content,
  'className="fixed inset-x-0 top-\[[^\]]+\] z-50 mx-auto w-full max-w-6xl px-3 md:top-\[[^\]]+\] lg:top-auto lg:bottom-4 lg:px-6"',
  'className="fixed inset-x-0 top-[55px] z-50 mx-auto w-full max-w-6xl px-3 md:top-[55px] lg:top-auto lg:bottom-4 lg:px-6"',
  1
)

# 3) Chatbot screen container:
# Mobile/tablet: starts below promptbar, ends above business icons.
# Desktop: starts below navbar, ends above bottom promptbar.
$panelClassA = 'className="fixed inset-x-0 bottom-[3.35rem] top-[7.85rem] z-40 mx-auto flex w-full flex-col gap-2 px-3 md:bottom-[3.45rem] md:top-[8.05rem] lg:bottom-[5.6rem] lg:top-[4.2rem] lg:px-6"'
$panelClassB = 'className="fixed inset-x-0 bottom-[3.35rem] top-[7.85rem] z-40 mx-auto w-full px-3 md:bottom-[3.45rem] md:top-[8.05rem] lg:bottom-[5.6rem] lg:top-[4.2rem] lg:px-6"'
$panelClassC = 'className="fixed inset-x-0 top-[4.25rem] bottom-[3.35rem] z-40 mx-auto flex w-full flex-col gap-2 px-3 md:top-[4.45rem] md:bottom-[3.45rem] lg:top-[4.55rem] lg:bottom-4 lg:px-6"'

$newPanelClass = 'className="fixed inset-x-0 top-[125px] bottom-[3.45rem] z-40 mx-auto w-full px-3 md:top-[125px] md:bottom-[3.65rem] lg:top-[4.15rem] lg:bottom-[5.55rem] lg:px-6"'

if ($content.Contains($panelClassA)) {
  $content = $content.Replace($panelClassA, $newPanelClass)
} elseif ($content.Contains($panelClassB)) {
  $content = $content.Replace($panelClassB, $newPanelClass)
} elseif ($content.Contains($panelClassC)) {
  $content = $content.Replace($panelClassC, $newPanelClass)
} else {
  $content = [regex]::Replace(
    $content,
    'className="fixed inset-x-0 (?:bottom-\[[^\]]+\] top-\[[^\]]+\]|top-\[[^\]]+\] bottom-\[[^\]]+\]) z-40 mx-auto[^"]*lg:px-6"',
    $newPanelClass,
    1
  )
}

# 4) If the chatbot screen wrapper still has flex-1 coupling, make it full height.
$content = $content.Replace(
  'className="order-2 mx-auto min-h-0 w-full max-w-6xl flex-1 lg:order-1"',
  'className="mx-auto h-full min-h-0 w-full max-w-6xl"'
)

$content = $content.Replace(
  'className="mx-auto min-h-0 w-full max-w-6xl flex-1 lg:order-1"',
  'className="mx-auto h-full min-h-0 w-full max-w-6xl"'
)

# 5) Optional desktop spacing discovered in DevTools:
# reserve bottom room inside chatbot screen so it visually clears the promptbar zone.
$content = $content.Replace(
  'className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] overflow-hidden rounded-[1.84rem] bg-slate-950"',
  'className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] overflow-hidden rounded-[1.84rem] bg-slate-950 lg:border-b-[74px] lg:border-slate-950"'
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

Write-Host "Shellpage chatbot screen positioning patch applied. Build green."
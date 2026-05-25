$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-basic-view-state-safe-fix-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-basic-view-state-safe-fix-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# Safely add Basic View expanded/details state if missing.
$detailLikedLine = '  const [propertyDetailLiked, setPropertyDetailLiked] = useState(false);'
$expandedLine = '  const [expandedBasicPropertyId, setExpandedBasicPropertyId] = useState<string | null>(null);'
$likedIdsLine = '  const [likedBasicPropertyIds, setLikedBasicPropertyIds] = useState<string[]>([]);'

if ($content -notmatch "expandedBasicPropertyId") {
  if (-not $content.Contains($detailLikedLine)) {
    throw "Could not find propertyDetailLiked state anchor."
  }

  $content = $content.Replace($detailLikedLine, $detailLikedLine + "`r`n" + $expandedLine)
}

if ($content -notmatch "likedBasicPropertyIds") {
  if ($content.Contains($expandedLine)) {
    $content = $content.Replace($expandedLine, $expandedLine + "`r`n" + $likedIdsLine)
  } elseif ($content.Contains($detailLikedLine)) {
    $content = $content.Replace($detailLikedLine, $detailLikedLine + "`r`n" + $likedIdsLine)
  } else {
    throw "Could not find a safe state anchor for likedBasicPropertyIds."
  }
}

# Make the existing Basic View gap visible by changing the regular surface background.
$content = $content.Replace(
  'surface === "regular" ? "min-h-screen" : "h-full min-h-0 overflow-y-auto overscroll-contain"',
  'surface === "regular" ? "min-h-screen bg-slate-200 pb-10" : "h-full min-h-0 overflow-y-auto overscroll-contain"'
)

# If the current outer container still appends bg-slate-950 after the conditional,
# replace that exact older form with a cleaner conditional form.
$content = $content.Replace(
  'className={`${surface === "regular" ? "min-h-screen bg-slate-200 pb-10" : "h-full min-h-0 overflow-y-auto overscroll-contain"} bg-slate-950`}',
  'className={`${surface === "regular" ? "min-h-screen bg-slate-200 pb-10" : "h-full min-h-0 overflow-y-auto overscroll-contain bg-slate-900 pb-4"}`}'
)

# Add/strengthen post spacing if the inner wrapper exists.
$content = $content.Replace(
  'className={`${surface === "regular" ? "grid gap-8 pb-8" : "grid gap-4 pb-4"}`}',
  'className={`${surface === "regular" ? "grid gap-10 px-0 pb-10" : "grid gap-4 pb-4"}`}'
)

$content = $content.Replace(
  'className={`${surface === "regular" ? "grid gap-8" : "grid gap-4"}`}',
  'className={`${surface === "regular" ? "grid gap-10 px-0 pb-10" : "grid gap-4 pb-4"}`}'
)

# Make regular post cards visibly separated from the feed background.
$content = $content.Replace(
  'surface === "regular" ? "min-h-[calc(100svh-5.25rem)]" : "min-h-full"',
  'surface === "regular" ? "min-h-[calc(100svh-5.25rem)] overflow-hidden rounded-[1.75rem] bg-slate-950 text-white shadow-xl ring-1 ring-slate-300/70" : "min-h-full"'
)

# Fix accidental duplicate class tail if it appears after the replacement above.
$content = $content.Replace(
  'bg-slate-950 text-white`} bg-slate-950 text-white',
  'bg-slate-950 text-white`}'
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

Write-Host "Basic View safe state/spacing patch applied. Build green."
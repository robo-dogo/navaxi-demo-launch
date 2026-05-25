$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-active-mode-narrowing-fix-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-active-mode-narrowing-fix-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# Add safe boolean helpers near state declarations if missing.
$stateAnchor = '  const [propertyDetailLiked, setPropertyDetailLiked] = useState(false);'

$helperBlock = @'
  const isBrowseBasicMode = activeMode === "browse" && viewMode === "basic";
  const isCanvasImmersive =
    ["detail", "regularDetail"].includes(activeMode) || isBrowseBasicMode;
'@

if ($content.Contains($stateAnchor) -and $content -notmatch "const isBrowseBasicMode") {
  $content = $content.Replace(
    $stateAnchor,
    $stateAnchor + "`r`n" + $helperBlock
  )
}

# Replace inline comparisons that cause TS narrowing errors inside branches like maindesk.
$content = $content.Replace(
  '["detail", "regularDetail"].includes(activeMode) || (activeMode === "browse" && viewMode === "basic") ? "hidden" : "flex flex-wrap items-start justify-between gap-4"',
  'isCanvasImmersive ? "hidden" : "flex flex-wrap items-start justify-between gap-4"'
)

$content = $content.Replace(
  '["detail", "regularDetail"].includes(activeMode) || (activeMode === "browse" && viewMode === "basic") ? "mt-0" : "mt-6"',
  'isCanvasImmersive ? "mt-0" : "mt-6"'
)

$content = $content.Replace(
  'activeMode === "browse" && viewMode === "basic" ? "pt-[4.35rem] md:pt-[4.35rem] lg:pt-[4.7rem]" : ["detail", "regularDetail"].includes(activeMode) ? "pt-[2.35rem] md:pt-[2.35rem] lg:pt-[2.65rem]" : "pt-24"',
  'isBrowseBasicMode ? "pt-[4.35rem] md:pt-[4.35rem] lg:pt-[4.7rem]" : ["detail", "regularDetail"].includes(activeMode) ? "pt-[2.35rem] md:pt-[2.35rem] lg:pt-[2.65rem]" : "pt-24"'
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

Write-Host "Active mode narrowing fixed. Build green."
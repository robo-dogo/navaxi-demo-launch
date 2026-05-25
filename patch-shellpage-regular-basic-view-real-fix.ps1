$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-regular-basic-view-real-fix-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-regular-basic-view-real-fix-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# FIX SUMMARY:
# The chatbot Basic View works.
# The regular website page was failing because:
# 1) View button only toggled viewMode and did not force activeMode back to "browse".
# 2) Regular Basic View used its own inner fixed scrollbox, so it looked trapped/cropped.
# 3) Regular canvas header/margin still appeared for Browse Basic.
#
# This patch:
# - makes View button force Browse mode before toggling
# - lets regular Basic View scroll with the page instead of an inner scrollbox
# - hides the regular canvas intro only for Browse Basic
# - removes the mt-6 gap only for Browse Basic

# 1) View button must force activeMode back to Browse before toggling viewMode.
$oldViewClick = 'onClick={() => setViewMode((current) => (current === "photo" ? "basic" : "photo"))}'
$newViewClick = @'
onClick={() => {
            setActiveMode("browse");
            setViewMode((current) => (current === "photo" ? "basic" : "photo"));
          }}
'@

if (-not $content.Contains($oldViewClick) -and -not $content.Contains('setActiveMode("browse");')) {
  throw "Could not find View button onClick. Stop before patching."
}

$content = $content.Replace($oldViewClick, $newViewClick)

# 2) For regular Basic View, remove the inner fixed scrollbox.
# Chatbot still needs h-full + overflow-y-auto. Regular page should use normal page scroll.
$oldBasicOuter = 'className={`${surface === "regular" ? "h-[calc(100svh-7rem)] min-h-[34rem]" : "h-full min-h-0"} overflow-y-auto overscroll-contain bg-slate-950`}'
$newBasicOuter = 'className={`${surface === "regular" ? "min-h-screen" : "h-full min-h-0 overflow-y-auto overscroll-contain"} bg-slate-950`}'

if (-not $content.Contains($oldBasicOuter) -and -not $content.Contains('surface === "regular" ? "min-h-screen"')) {
  throw "Could not find Basic View outer scroll container. Stop before patching."
}

$content = $content.Replace($oldBasicOuter, $newBasicOuter)

# 3) Make each regular Basic post occupy the visible page area, but allow details to continue below.
$oldBasicArticle = 'className={`${surface === "regular" ? "min-h-[calc(100svh-7rem)]" : "min-h-full"} bg-slate-950 text-white`}'
$newBasicArticle = 'className={`${surface === "regular" ? "min-h-[calc(100svh-5.25rem)]" : "min-h-full"} bg-slate-950 text-white`}'

if ($content.Contains($oldBasicArticle)) {
  $content = $content.Replace($oldBasicArticle, $newBasicArticle)
}

# 4) Treat Browse Basic as an immersive regular-canvas state.
# Reduce top padding for Browse Basic. Detail rules stay as-is.
$oldSection = '<section className={`mx-auto min-h-screen max-w-7xl pb-28 ${["detail", "regularDetail"].includes(activeMode) ? "pt-[2.35rem] md:pt-[2.35rem] lg:pt-[2.65rem]" : "pt-24"} ${["browse", "detail", "regularDetail"].includes(activeMode) ? "px-0 lg:px-4" : "px-4"}`}>'

$newSection = '<section className={`mx-auto min-h-screen max-w-7xl pb-28 ${activeMode === "browse" && viewMode === "basic" ? "pt-[4.35rem] md:pt-[4.35rem] lg:pt-[4.7rem]" : ["detail", "regularDetail"].includes(activeMode) ? "pt-[2.35rem] md:pt-[2.35rem] lg:pt-[2.65rem]" : "pt-24"} ${["browse", "detail", "regularDetail"].includes(activeMode) ? "px-0 lg:px-4" : "px-4"}`}>'

if (-not $content.Contains($oldSection) -and -not $content.Contains('activeMode === "browse" && viewMode === "basic" ? "pt-[4.35rem]')) {
  throw "Could not find regular canvas section wrapper. Stop before patching."
}

$content = $content.Replace($oldSection, $newSection)

# 5) Hide the Shellpage canvas intro for Browse Basic as well.
$oldHeader = '<div className={`${["detail", "regularDetail"].includes(activeMode) ? "hidden" : "flex flex-wrap items-start justify-between gap-4"}`}>'
$newHeader = '<div className={`${["detail", "regularDetail"].includes(activeMode) || (activeMode === "browse" && viewMode === "basic") ? "hidden" : "flex flex-wrap items-start justify-between gap-4"}`}>'

if (-not $content.Contains($oldHeader) -and -not $content.Contains('(activeMode === "browse" && viewMode === "basic") ? "hidden"')) {
  throw "Could not find regular canvas intro header. Stop before patching."
}

$content = $content.Replace($oldHeader, $newHeader)

# 6) Remove mt-6 gap above renderPageCanvas for Browse Basic too.
$oldCanvasGap = '<div className={`${["detail", "regularDetail"].includes(activeMode) ? "mt-0" : "mt-6"}`}>'
$newCanvasGap = '<div className={`${["detail", "regularDetail"].includes(activeMode) || (activeMode === "browse" && viewMode === "basic") ? "mt-0" : "mt-6"}`}>'

if (-not $content.Contains($oldCanvasGap) -and -not $content.Contains('(activeMode === "browse" && viewMode === "basic") ? "mt-0"')) {
  throw "Could not find regular canvas gap wrapper. Stop before patching."
}

$content = $content.Replace($oldCanvasGap, $newCanvasGap)

# 7) Ensure renderPageCanvas Browse branch directly returns regular Basic View.
$regularBrowseBranch = @'
    if (activeMode === "browse") {
      if (viewMode === "basic") {
        return renderBrowseBasicView("regular");
      }
'@

if (-not $content.Contains($regularBrowseBranch)) {
  throw "Regular Browse branch does not directly return renderBrowseBasicView(""regular""). Stop before patching."
}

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

Write-Host "Regular Basic View real fix patched. Build green."
$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-regular-basic-scroll-fix-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-regular-basic-scroll-fix-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Upgrade renderBrowseBasicView so it can render correctly in:
# - chatbot shell: h-full
# - regular page canvas: fixed viewport height with its own scroll
$content = $content.Replace(
  'function renderBrowseBasicView() {',
  'function renderBrowseBasicView(surface: "chatbot" | "regular" = "chatbot") {'
)

$content = $content.Replace(
  'className="h-full min-h-0 overflow-y-auto overscroll-contain snap-y snap-mandatory bg-slate-950"',
  'className={`${surface === "regular" ? "h-[calc(100svh-7rem)] min-h-[34rem]" : "h-full min-h-0"} overflow-y-auto overscroll-contain snap-y snap-mandatory bg-slate-950`}'
)

$content = $content.Replace(
  'className="relative flex min-h-full snap-start flex-col bg-slate-950 text-white"',
  'className={`${surface === "regular" ? "min-h-[calc(100svh-7rem)]" : "min-h-full"} relative flex snap-start flex-col bg-slate-950 text-white`}'
)

# 2) Make sure chatbot Browse still calls default chatbot version.
$content = $content.Replace(
  'if (viewMode === "basic") return renderBrowseBasicView();',
  'if (viewMode === "basic") return renderBrowseBasicView("chatbot");'
)

# 3) Force the regular page Browse branch to use the regular version directly.
# This replaces any old/wrong basic wrapper that was clipping the feed.
$regularBasicPattern = '(?s)    if \(activeMode === "browse"\) \{\s*if \(viewMode === "basic"\) \{\s*return \(\s*<div className="h-\[calc\(100svh-7rem\)\][^>]*>\s*\{renderBrowseBasicView\(\)\}\s*</div>\s*\);\s*\}\s*return \('

$regularBasicReplacement = @'
    if (activeMode === "browse") {
      if (viewMode === "basic") {
        return renderBrowseBasicView("regular");
      }

      return (
'@

if ([regex]::IsMatch($content, $regularBasicPattern)) {
  $content = [regex]::Replace($content, $regularBasicPattern, $regularBasicReplacement, 1)
} else {
  # Fallback: if regular branch has no basic condition yet, insert it after the regular browse if.
  $regularBrowseStart = '    if (activeMode === "browse") {
      return ('

  if (-not $content.Contains($regularBrowseStart)) {
    throw "Could not find regular Browse branch. Stop before patching."
  }

  $content = $content.Replace(
    $regularBrowseStart,
    '    if (activeMode === "browse") {
      if (viewMode === "basic") {
        return renderBrowseBasicView("regular");
      }

      return ('
  )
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

Write-Host "Regular website Basic View scroll fixed. Build green."
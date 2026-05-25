$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-regular-basic-view-match-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-regular-basic-view-match-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# This patch targets the REGULAR WEBSITE Browse branch inside renderPageCanvas.
# Goal:
# /shellpage → Browse → Basic
# chatbot screen and regular website/page canvas both show the same social-feed Basic View.

$browseBranchPattern = '(?s)    if \(activeMode === "browse"\) \{\s*(?:if \(viewMode === "basic"\) \{.*?\}\s*)?return \('

$replacement = @'
    if (activeMode === "browse") {
      if (viewMode === "basic") {
        return (
          <div className="h-[calc(100svh-7rem)] min-h-[34rem] overflow-hidden bg-slate-950">
            {renderBrowseBasicView()}
          </div>
        );
      }

      return (
'@

$matches = [regex]::Matches($content, $browseBranchPattern)

if ($matches.Count -lt 1) {
  throw "Could not find regular Browse branch. Stop before patching."
}

# Replace the LAST browse branch, because the first Browse function is the chatbot payload renderer.
$content = [regex]::Replace(
  $content,
  $browseBranchPattern,
  {
    param($m)

    # Only replace the last occurrence.
    if ($script:seenCount -eq $null) { $script:seenCount = 0 }
    $script:seenCount++

    if ($script:seenCount -eq $matches.Count) {
      return $replacement
    }

    return $m.Value
  }
)

Set-Content -LiteralPath $file -Value $content -Encoding UTF8

npm run build *> $buildOut
$code = $LASTEXITCODE

Write-Host ""
Write-Host "Browse branch matches found:"
Write-Host $matches.Count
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

Write-Host "Regular website Browse now mirrors chatbot Basic View. Build green."
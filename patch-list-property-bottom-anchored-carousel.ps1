$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\mobile-frame"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "bottom-anchored-carousel-patch-$stamp.txt"
$backup = Join-Path $outDir "page.before-bottom-anchored-carousel-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-bottom-anchored-carousel-$stamp.txt"

"=== BOTTOM ANCHORED CAROUSEL PATCH ===" | Out-File $report
"Date: $(Get-Date)" | Out-File $report -Append
"File: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  "ERROR: app\list-property\page.tsx not found." | Out-File $report -Append
  notepad $report
  exit
}

Copy-Item $file $backup -Force
"Backup created: $backup" | Out-File $report -Append
"" | Out-File $report -Append

$content = Get-Content $file -Raw

# ------------------------------------------------------------
# 1. Remove fragile AI-shell dynamic state if previous patch inserted it.
# ------------------------------------------------------------
$stateLine = '  const [isPublicAiShellOpen, setIsPublicAiShellOpen] = useState(false);' + "`r`n"
if ($content.Contains($stateLine)) {
  $content = $content.Replace($stateLine, "")
  "Removed unused isPublicAiShellOpen state." | Out-File $report -Append
} else {
  "No isPublicAiShellOpen state found, or already removed." | Out-File $report -Append
}

# ------------------------------------------------------------
# 2. Replace PublicAIShell + dynamic main frame with static shell-safe frame.
#    The carousel will bottom-anchor inside this frame.
# ------------------------------------------------------------
$mainPattern = '(?s)<PublicAIShell\s+placeholder="Ask for listing help, legal guidance, media standards, or HumanAgent support\.\.\."\s+compactLabel="SF"\s*/>\s*<main\s+className=\{`.*?`\}\s*>'

$newMain = [string]::Join("`r`n", @(
  '      <PublicAIShell',
  '        placeholder="Ask for listing help, legal guidance, media standards, or HumanAgent support..."',
  '        compactLabel="SF"',
  '      />',
  '      <main className="min-h-screen bg-[#f8fafc] px-2 pb-[4.85rem] pt-[8.15rem] text-slate-950 dark:bg-slate-950 dark:text-white sm:px-3 sm:pt-[8.65rem] md:px-4 md:pb-[5.25rem] md:pt-[9.1rem] lg:px-6 lg:pb-44 lg:pt-24">'
))

$mainRegex = New-Object System.Text.RegularExpressions.Regex($mainPattern)
$mainCount = $mainRegex.Matches($content).Count

if ($mainCount -gt 0) {
  $content = $mainRegex.Replace($content, $newMain, 1)
  "Replaced dynamic main frame with static shell-safe main frame." | Out-File $report -Append
} else {
  "WARNING: Dynamic main pattern not found. Trying old compact main pattern." | Out-File $report -Append

  $oldCompactMain = '<PublicAIShell
        placeholder="Ask for listing help, legal guidance, media standards, or HumanAgent support..."
        compactLabel="SF"
      /><main className="min-h-screen bg-[#f8fafc] px-3 pb-24 pt-[12.25rem] text-slate-950 dark:bg-slate-950 dark:text-white sm:px-4 sm:pt-[12.7rem] md:px-6 md:pt-[13.25rem] lg:pb-44 lg:pt-24">'

  if ($content.Contains($oldCompactMain)) {
    $content = $content.Replace($oldCompactMain, $newMain)
    "Replaced old compact PublicAIShell/main frame." | Out-File $report -Append
  } else {
    "WARNING: Could not replace main frame automatically." | Out-File $report -Append
  }
}

# ------------------------------------------------------------
# 3. Bottom-anchor the page's content window.
# ------------------------------------------------------------
$sectionPatterns = @(
  '<section className="mx-auto flex min-h-[calc(100svh-13rem)] max-w-7xl flex-col justify-center gap-3 md:min-h-[calc(100svh-13.5rem)] lg:min-h-[calc(100vh-13rem)]">',
  '<section className="mx-auto flex min-h-[calc(100svh-16.5rem)] max-w-7xl flex-col gap-3 md:min-h-[calc(100svh-17rem)] lg:min-h-[calc(100vh-13rem)]">'
)

$newOuterSection = '<section className="mx-auto flex min-h-[calc(100svh-13rem)] max-w-7xl flex-col justify-end gap-3 pb-2 md:min-h-[calc(100svh-13.75rem)] md:pb-3 lg:min-h-[calc(100vh-13rem)] lg:justify-center lg:pb-0">'

$sectionPatched = $false
foreach ($oldSection in $sectionPatterns) {
  if ($content.Contains($oldSection)) {
    $content = $content.Replace($oldSection, $newOuterSection)
    $sectionPatched = $true
    "Outer page section bottom-anchored." | Out-File $report -Append
    break
  }
}

if (-not $sectionPatched) {
  "WARNING: Outer section exact pattern not found." | Out-File $report -Append
}

# ------------------------------------------------------------
# 4. Keep carousel stage as the bottom object with a little safe breathing.
# ------------------------------------------------------------
$carouselSectionPatterns = @(
  '<section className="order-1 relative w-full overflow-visible pb-6">',
  '<section className="order-1 relative w-full overflow-visible pb-2">',
  '<section className="order-1 relative w-full overflow-visible pb-8">'
)

foreach ($oldCarouselSection in $carouselSectionPatterns) {
  if ($content.Contains($oldCarouselSection)) {
    $content = $content.Replace(
      $oldCarouselSection,
      '<section className="order-1 relative w-full overflow-visible pb-1 md:pb-2 lg:pb-6">'
    )
    "Carousel stage bottom spacing tightened." | Out-File $report -Append
    break
  }
}

# ------------------------------------------------------------
# 5. Adjust carousel height so it fits better in mobile/tablet shell window.
# ------------------------------------------------------------
$oldFrameHeights = @(
  'const frameHeight = "clamp(31rem, calc(100svh - 14.5rem), 45rem)";',
  'const frameHeight = "clamp(31rem, calc(100svh - 14.5rem), 45rem)";'
)

$newFrameHeight = 'const frameHeight = "clamp(27.5rem, calc(100svh - 14.25rem), 42rem)";'

$heightPatched = $false
foreach ($oldHeight in $oldFrameHeights) {
  if ($content.Contains($oldHeight)) {
    $content = $content.Replace($oldHeight, $newFrameHeight)
    $heightPatched = $true
    "CrystalSlab frame height made mobile/tablet friendlier." | Out-File $report -Append
    break
  }
}

if (-not $heightPatched) {
  "Frame height exact pattern not found. Trying regex fallback." | Out-File $report -Append

  $heightRegex = New-Object System.Text.RegularExpressions.Regex('const frameHeight = "clamp\([^"]+\)";')
  if ($heightRegex.Matches($content).Count -gt 0) {
    $content = $heightRegex.Replace($content, $newFrameHeight, 1)
    "CrystalSlab frame height patched by regex fallback." | Out-File $report -Append
  } else {
    "WARNING: Could not find frameHeight line." | Out-File $report -Append
  }
}

# ------------------------------------------------------------
# 6. Slightly reduce inner padding on mobile only.
# ------------------------------------------------------------
$content = $content.Replace(
  'className="relative h-full overflow-y-auto p-2 sm:p-3 md:p-5"',
  'className="relative h-full overflow-y-auto p-1.5 sm:p-3 md:p-5"'
)

$content = $content.Replace(
  'className="min-h-full rounded-[2.35rem] p-3 sm:p-4 md:p-6"',
  'className="min-h-full rounded-[2.35rem] p-2.5 sm:p-4 md:p-6"'
)

"Mobile inner padding slightly tightened." | Out-File $report -Append

# ------------------------------------------------------------
# 7. Save and build.
# ------------------------------------------------------------
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $content, $utf8NoBom)

"" | Out-File $report -Append
"=== BUILD CHECK ===" | Out-File $report -Append

$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = "cmd.exe"
$psi.Arguments = "/c npm run build"
$psi.WorkingDirectory = $root
$psi.RedirectStandardOutput = $true
$psi.RedirectStandardError = $true
$psi.UseShellExecute = $false
$psi.CreateNoWindow = $true

$process = New-Object System.Diagnostics.Process
$process.StartInfo = $psi
$process.Start() | Out-Null

$stdout = $process.StandardOutput.ReadToEnd()
$stderr = $process.StandardError.ReadToEnd()

$process.WaitForExit()

$stdout | Out-File $buildOut
$stderr | Out-File $buildOut -Append

"Build exit code: $($process.ExitCode)" | Out-File $report -Append
"Build output file: $buildOut" | Out-File $report -Append
"" | Out-File $report -Append

Get-Content $buildOut | Out-File $report -Append

"" | Out-File $report -Append
"=== END REPORT ===" | Out-File $report -Append

Write-Host ""
Write-Host "Done. Upload this report:"
Write-Host $report
Write-Host ""

notepad $report
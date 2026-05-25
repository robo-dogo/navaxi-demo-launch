$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\carousel-card"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "carousel-layout-focus-patch-$stamp.txt"
$backup = Join-Path $outDir "page.before-carousel-layout-focus-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-carousel-layout-focus-$stamp.txt"

"=== CAROUSEL LAYOUT FOCUS PATCH ===" | Out-File $report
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
# 1. Remove bulky “Verified listing journey” section.
# ------------------------------------------------------------
$journeyNeedle = "Verified listing journey"
$journeyIndex = $content.IndexOf($journeyNeedle)

if ($journeyIndex -ge 0) {
  $sectionStart = $content.LastIndexOf("<section", $journeyIndex)
  $sectionEnd = $content.IndexOf("</section>", $journeyIndex)

  if ($sectionStart -ge 0 -and $sectionEnd -ge 0) {
    $sectionEnd = $sectionEnd + "</section>".Length
    $content = $content.Remove($sectionStart, $sectionEnd - $sectionStart)
    "Removed bulky Verified listing journey section." | Out-File $report -Append
  } else {
    "WARNING: Found journey text but could not locate full section." | Out-File $report -Append
  }
} else {
  "Verified listing journey text not found. No removal needed." | Out-File $report -Append
}

# ------------------------------------------------------------
# 2. Add fixed floating progress HUD before <main>.
# ------------------------------------------------------------
if ($content -notmatch "LIST_PROPERTY_FLOATING_PROGRESS_START") {
  $floatingProgress = @'
      {/* LIST_PROPERTY_FLOATING_PROGRESS_START */}
      <div className="fixed right-3 top-[12.15rem] z-40 w-[min(15rem,calc(100vw-1.5rem))] rounded-2xl border border-emerald-200/80 bg-white/92 p-3 shadow-[0_18px_50px_rgba(15,23,42,0.18)] ring-1 ring-emerald-100/90 backdrop-blur-xl dark:border-emerald-400/20 dark:bg-slate-950/88 dark:ring-white/10 sm:right-4 md:top-[12.85rem] lg:right-5 lg:top-24">
        <div className="flex items-center justify-between gap-3">
          <span className="text-[10px] font-black uppercase tracking-[0.18em] text-emerald-700 dark:text-emerald-300">
            Progress
          </span>
          <span className="rounded-full bg-emerald-600 px-2 py-1 text-[10px] font-black text-white shadow-sm">
            {progressPercent}%
          </span>
        </div>

        <div className="mt-2 h-1.5 overflow-hidden rounded-full bg-emerald-100 dark:bg-white/10">
          <div
            className="h-full rounded-full bg-emerald-600 transition-all duration-500"
            style={{ width: `${progressPercent}%` }}
          />
        </div>

        <p className="mt-2 truncate text-xs font-black text-slate-700 dark:text-slate-200">
          {activeStep + 1}/{slabSteps.length} · {slabSteps[activeStep]?.short}
        </p>
      </div>
      {/* LIST_PROPERTY_FLOATING_PROGRESS_END */}

'@

  $mainNeedle = "      <main className="
  $mainIndex = $content.IndexOf($mainNeedle)

  if ($mainIndex -ge 0) {
    $content = $content.Insert($mainIndex, $floatingProgress)
    "Inserted fixed floating progress HUD." | Out-File $report -Append
  } else {
    "WARNING: Could not find main tag insertion point." | Out-File $report -Append
  }
} else {
  "Floating progress HUD already exists. No duplicate inserted." | Out-File $report -Append
}

# ------------------------------------------------------------
# 3. Make 12-stage selector visually secondary and ordered below carousel.
# ------------------------------------------------------------
$firstMap = $content.IndexOf("{slabSteps.map((step, index) => (")
if ($firstMap -ge 0) {
  $stageSectionStart = $content.LastIndexOf("<section", $firstMap)
  $stageSectionClassStart = $content.IndexOf("className=", $stageSectionStart)
  $stageSectionClassEnd = $content.IndexOf(">", $stageSectionClassStart)

  if ($stageSectionStart -ge 0 -and $stageSectionClassStart -ge 0 -and $stageSectionClassEnd -ge 0) {
    $oldOpen = $content.Substring($stageSectionStart, $stageSectionClassEnd - $stageSectionStart + 1)
    $newOpen = '<section className="order-2 rounded-[1.25rem] border border-emerald-200/70 bg-white/82 p-2 shadow-sm ring-1 ring-emerald-100/80 backdrop-blur-md dark:border-white/10 dark:bg-white/5 dark:ring-white/10">'
    $content = $content.Replace($oldOpen, $newOpen)
    "Stage pill selector restyled and ordered below carousel." | Out-File $report -Append
  } else {
    "WARNING: Could not patch stage selector section." | Out-File $report -Append
  }
} else {
  "WARNING: slabSteps stage selector map not found." | Out-File $report -Append
}

# ------------------------------------------------------------
# 4. Make carousel stage primary and visually centered.
#    This targets the second slabSteps map, used by CrystalSlab.
# ------------------------------------------------------------
$firstMapAfter = $content.IndexOf("{slabSteps.map((step, index) => (")
$secondMap = -1

if ($firstMapAfter -ge 0) {
  $secondMap = $content.IndexOf("{slabSteps.map((step, index) => (", $firstMapAfter + 1)
}

if ($secondMap -ge 0) {
  $carouselSectionStart = $content.LastIndexOf("<section", $secondMap)
  $carouselClassStart = $content.IndexOf("className=", $carouselSectionStart)
  $carouselClassEnd = $content.IndexOf(">", $carouselClassStart)

  if ($carouselSectionStart -ge 0 -and $carouselClassStart -ge 0 -and $carouselClassEnd -ge 0) {
    $oldCarouselOpen = $content.Substring($carouselSectionStart, $carouselClassEnd - $carouselSectionStart + 1)
    $newCarouselOpen = '<section className="order-1 relative w-full overflow-visible pb-2">'
    $content = $content.Replace($oldCarouselOpen, $newCarouselOpen)
    "Carousel stage ordered first and centered as primary content." | Out-File $report -Append
  } else {
    "WARNING: Could not patch carousel stage section." | Out-File $report -Append
  }
} else {
  "WARNING: second slabSteps carousel map not found." | Out-File $report -Append
}

# ------------------------------------------------------------
# 5. Tighten parent spacing now that the big journey box is gone.
# ------------------------------------------------------------
$content = $content.Replace(
  'className="mx-auto flex min-h-[calc(100svh-16.5rem)] max-w-7xl flex-col gap-3 md:min-h-[calc(100svh-17rem)] lg:min-h-[calc(100vh-13rem)]"',
  'className="mx-auto flex min-h-[calc(100svh-16.5rem)] max-w-7xl flex-col gap-3 md:min-h-[calc(100svh-17rem)] lg:min-h-[calc(100vh-13rem)]"'
)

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
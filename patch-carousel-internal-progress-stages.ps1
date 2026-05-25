$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\carousel-card"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "carousel-internal-progress-stages-$stamp.txt"
$backup = Join-Path $outDir "page.before-carousel-internal-progress-stages-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-carousel-internal-progress-stages-$stamp.txt"

"=== CAROUSEL INTERNAL PROGRESS + STAGES PATCH ===" | Out-File $report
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
# 1. Remove old floating progress HUD if it exists.
# ------------------------------------------------------------
$floatingPattern = '(?s)\s*\{/\* LIST_PROPERTY_FLOATING_PROGRESS_START \*/\}.*?\{/\* LIST_PROPERTY_FLOATING_PROGRESS_END \*/\}\s*'
$floatingRegex = New-Object System.Text.RegularExpressions.Regex($floatingPattern)
$floatingCount = $floatingRegex.Matches($content).Count
$content = $floatingRegex.Replace($content, "", 1)
"Floating progress HUD removed: $floatingCount match(es)." | Out-File $report -Append

# ------------------------------------------------------------
# 2. Remove bulky Verified listing journey section if it exists.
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
    "WARNING: Found journey text but could not remove full section." | Out-File $report -Append
  }
} else {
  "Verified listing journey section not found. No removal needed." | Out-File $report -Append
}

# ------------------------------------------------------------
# 3. Remove external 12-stage pill strip if it exists.
#    We only remove the strip section that maps slabSteps WITHOUT CrystalSlab.
# ------------------------------------------------------------
$externalStagePattern = '(?s)\s*<section className="[^"]*">\s*<div className="flex gap-2 overflow-x-auto pb-1">\s*\{slabSteps\.map\(\(step, index\) => \(\s*<button[\s\S]*?</section>\s*'
$externalStageRegex = New-Object System.Text.RegularExpressions.Regex($externalStagePattern)
$externalStageMatches = $externalStageRegex.Matches($content)

if ($externalStageMatches.Count -gt 0) {
  $content = $externalStageRegex.Replace($content, "`r`n", 1)
  "Removed external 12-stage pill strip." | Out-File $report -Append
} else {
  "External 12-stage pill strip not found. It may already be removed." | Out-File $report -Append
}

# ------------------------------------------------------------
# 4. Replace the top header inside each carousel card.
#    Old header: small stage label + card title + Previous/Next.
#    New header: progress line + full-width stage pills + title/actions.
# ------------------------------------------------------------
$newHeader = @'
                <div className="relative mb-5 overflow-hidden rounded-[1.35rem] border border-emerald-200/80 bg-white/72 p-3 pr-5 shadow-sm ring-1 ring-white/70 backdrop-blur-md dark:border-emerald-400/20 dark:bg-white/5 dark:ring-white/10 md:p-4 md:pr-6">
                  <div className="absolute bottom-3 right-2 top-3 w-1 overflow-hidden rounded-full bg-emerald-100 dark:bg-white/10">
                    <div
                      className="absolute bottom-0 left-0 w-full rounded-full bg-emerald-600 transition-all duration-500"
                      style={{ height: `${progressPercent}%` }}
                    />
                  </div>

                  <div className="pr-3">
                    <div className="flex items-center justify-between gap-3">
                      <p className="text-[10px] font-black uppercase tracking-[0.18em] text-emerald-700 dark:text-emerald-300">
                        Listing intake progress
                      </p>
                      <span className="rounded-full bg-emerald-600 px-2.5 py-1 text-[10px] font-black text-white shadow-sm">
                        {progressPercent}%
                      </span>
                    </div>

                    <div className="mt-2 h-1.5 overflow-hidden rounded-full bg-emerald-100 dark:bg-white/10">
                      <div
                        className="h-full rounded-full bg-emerald-600 transition-all duration-500"
                        style={{ width: `${progressPercent}%` }}
                      />
                    </div>

                    <div className="mt-3 w-full overflow-x-auto pb-1">
                      <div className="flex min-w-max gap-1.5 md:min-w-0 md:grid md:grid-cols-12">
                        {slabSteps.map((navStep, navIndex) => (
                          <button
                            key={navStep.short}
                            type="button"
                            onClick={() => goToStep(navIndex)}
                            className={`rounded-full px-2.5 py-2 text-[10px] font-black transition md:px-2 ${
                              activeStep === navIndex
                                ? "bg-slate-950 text-white shadow-md dark:bg-white dark:text-slate-950"
                                : "bg-white/78 text-slate-600 hover:bg-white dark:bg-white/10 dark:text-slate-300 dark:hover:bg-white/15"
                            }`}
                            title={navStep.title}
                          >
                            {navIndex + 1}. {navStep.short}
                          </button>
                        ))}
                      </div>
                    </div>

                    <div className="mt-4 flex flex-col gap-3 md:flex-row md:items-center md:justify-between">
                      <div>
                        <h2 className="text-2xl font-black tracking-tight md:text-3xl">
                          {step.title}
                        </h2>
                        <p className="mt-1 text-xs font-semibold text-slate-500 dark:text-slate-400">
                          Stage {activeStep + 1} of {slabSteps.length}
                        </p>
                      </div>

                      <div className="flex gap-2">
                        <button
                          type="button"
                          onClick={() => goToStep(activeStep - 1)}
                          disabled={activeStep === 0}
                          className="rounded-full border border-white/70 bg-white/80 px-4 py-2 text-xs font-black text-slate-700 transition hover:bg-white disabled:cursor-not-allowed disabled:opacity-40 dark:border-white/10 dark:bg-white/5 dark:text-white"
                        >
                          Previous
                        </button>
                        <button
                          type="button"
                          onClick={() => goToStep(activeStep + 1)}
                          disabled={activeStep === slabSteps.length - 1}
                          className="rounded-full bg-slate-950 px-4 py-2 text-xs font-black text-white transition hover:bg-slate-800 disabled:cursor-not-allowed disabled:opacity-40 dark:bg-white dark:text-slate-950"
                        >
                          Next
                        </button>
                      </div>
                    </div>
                  </div>
                </div>

'@

$headerPattern = '(?s)\s*<div className="mb-4 flex flex-col gap-3 md:flex-row md:items-start md:justify-between">.*?<button\s+type="button"\s+onClick=\{\(\) => goToStep\(activeStep \+ 1\)\}.*?>\s*Next\s*</button>\s*</div>\s*</div>\s*\r?\n\s*\{index === 0 &&'
$headerRegex = New-Object System.Text.RegularExpressions.Regex($headerPattern)
$headerMatch = $headerRegex.Match($content)

if ($headerMatch.Success) {
  $replacement = $newHeader + "                {index === 0 &&"
  $content = $content.Remove($headerMatch.Index, $headerMatch.Length).Insert($headerMatch.Index, $replacement)
  "Replaced carousel card header with internal progress + stage selector." | Out-File $report -Append
} else {
  "ERROR: Could not find old carousel card header block. No header patch applied." | Out-File $report -Append
  [System.IO.File]::WriteAllText($file, $content, (New-Object System.Text.UTF8Encoding($false)))
  notepad $report
  exit
}

# ------------------------------------------------------------
# 5. Keep carousel stage as the main visible container.
# ------------------------------------------------------------
$content = $content.Replace(
  '<section className="relative flex-1 overflow-hidden">',
  '<section className="relative w-full overflow-visible pb-8">'
)

$content = $content.Replace(
  '<section className="relative min-h-[720px] flex-1 overflow-visible md:min-h-[680px]">',
  '<section className="relative w-full overflow-visible pb-8">'
)

$content = $content.Replace(
  '<section className="relative w-full overflow-visible pb-2">',
  '<section className="relative w-full overflow-visible pb-8">'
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
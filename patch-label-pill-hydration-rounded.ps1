$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\carousel-card"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "label-pill-hydration-rounded-$stamp.txt"
$backup = Join-Path $outDir "page.before-label-pill-hydration-rounded-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-label-pill-hydration-rounded-$stamp.txt"

"=== LABEL PILL HYDRATION + ROUNDED PATCH ===" | Out-File $report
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
# 1. Add hydration-safe mounted state.
# ------------------------------------------------------------
$activeNeedle = '  const [activeStep, setActiveStep] = useState(0);'

if ($content.Contains($activeNeedle) -and $content -notmatch "const \[isMounted, setIsMounted\]") {
  $content = $content.Replace(
    $activeNeedle,
    '  const [activeStep, setActiveStep] = useState(0);' + "`r`n" +
    '  const [isMounted, setIsMounted] = useState(false);'
  )
  "Inserted isMounted state." | Out-File $report -Append
} else {
  "isMounted state already exists or activeStep line not found." | Out-File $report -Append
}

if ($content -notmatch "setIsMounted\(true\)") {
  $effectInsert = @'
  useEffect(() => {
    setIsMounted(true);
  }, []);

'@

  $scrollEffectIndex = $content.IndexOf("  useEffect(() => {")
  if ($scrollEffectIndex -ge 0) {
    $content = $content.Insert($scrollEffectIndex, $effectInsert)
    "Inserted mount effect before existing effects." | Out-File $report -Append
  } else {
    $goToStepIndex = $content.IndexOf("  function goToStep")
    if ($goToStepIndex -ge 0) {
      $content = $content.Insert($goToStepIndex, $effectInsert)
      "Inserted mount effect before goToStep." | Out-File $report -Append
    } else {
      "WARNING: Could not insert mount effect." | Out-File $report -Append
    }
  }
} else {
  "Mount effect already exists." | Out-File $report -Append
}

# Make agreement-disabled inputs/selects hydration-safe.
$disabledCount = ([regex]::Matches($content, [regex]::Escape('disabled={!agreementAccepted}'))).Count
$content = $content.Replace('disabled={!agreementAccepted}', 'disabled={!isMounted || !agreementAccepted}')
"Agreement disabled props made hydration-safe: $disabledCount replacement(s)." | Out-File $report -Append

# ------------------------------------------------------------
# 2. Replace Label Pill block with softer rounded version.
# ------------------------------------------------------------
$newHeader = @'
                <div className="relative mb-4 overflow-hidden rounded-[1.9rem] border border-emerald-200/85 bg-white/82 px-3 py-2.5 shadow-sm ring-1 ring-white/75 backdrop-blur-md dark:border-emerald-400/20 dark:bg-white/5 dark:ring-white/10 md:px-4 md:py-3">
                  <div className="flex flex-col gap-2.5">
                    <div className="flex flex-col gap-2.5 md:flex-row md:items-center md:justify-between">
                      <div className="min-w-0">
                        <h2 className="truncate text-[1.65rem] font-black tracking-tight text-emerald-700 dark:text-emerald-300 md:text-[2.1rem]">
                          {step.title}
                        </h2>
                        <p className="mt-0.5 text-xs font-semibold text-slate-500 dark:text-slate-400">
                          Stage {activeStep + 1} of {slabSteps.length}
                        </p>
                      </div>

                      <div className="flex shrink-0 flex-wrap items-center gap-2">
                        <div
                          role="button"
                          tabIndex={activeStep === 0 ? -1 : 0}
                          onClick={() => activeStep > 0 && goToStep(activeStep - 1)}
                          onKeyDown={(event) => {
                            if ((event.key === "Enter" || event.key === " ") && activeStep > 0) {
                              goToStep(activeStep - 1);
                            }
                          }}
                          className={`rounded-full border border-emerald-200/80 bg-white/85 px-4 py-2 text-xs font-black text-slate-700 transition hover:bg-emerald-50 dark:border-white/10 dark:bg-white/5 dark:text-white dark:hover:bg-white/10 ${
                            activeStep === 0 ? "cursor-not-allowed opacity-40" : "cursor-pointer"
                          }`}
                        >
                          Previous
                        </div>

                        <div
                          role="button"
                          tabIndex={activeStep === slabSteps.length - 1 ? -1 : 0}
                          onClick={() => activeStep < slabSteps.length - 1 && goToStep(activeStep + 1)}
                          onKeyDown={(event) => {
                            if ((event.key === "Enter" || event.key === " ") && activeStep < slabSteps.length - 1) {
                              goToStep(activeStep + 1);
                            }
                          }}
                          className={`rounded-full bg-emerald-600 px-4 py-2 text-xs font-black text-white shadow-sm transition hover:bg-emerald-700 ${
                            activeStep === slabSteps.length - 1 ? "cursor-not-allowed opacity-40" : "cursor-pointer"
                          }`}
                        >
                          Next
                        </div>

                        <span className="px-1 text-base font-black text-emerald-700 dark:text-emerald-300 md:text-lg">
                          {progressPercent}%
                        </span>
                      </div>
                    </div>

                    <div className="h-1.5 overflow-hidden rounded-full bg-emerald-100 dark:bg-white/10">
                      <div
                        className="h-full rounded-full bg-emerald-600 transition-all duration-500"
                        style={{ width: `${progressPercent}%` }}
                      />
                    </div>

                    <div className="w-full overflow-x-auto pb-1">
                      <div className="flex min-w-max gap-1.5 pr-2">
                        {slabSteps.map((navStep, navIndex) => (
                          <span
                            key={navStep.short}
                            ref={(node) => {
                              stagePillRefs.current[navIndex] = node;
                            }}
                            role="button"
                            tabIndex={0}
                            onClick={() => goToStep(navIndex)}
                            onKeyDown={(event) => {
                              if (event.key === "Enter" || event.key === " ") {
                                goToStep(navIndex);
                              }
                            }}
                            className={`inline-flex h-9 w-[5.8rem] shrink-0 cursor-pointer items-center justify-center whitespace-nowrap rounded-full px-2 text-[10px] font-black transition ${
                              activeStep === navIndex
                                ? "text-emerald-700 dark:text-emerald-300"
                                : "text-slate-500 hover:text-emerald-600 dark:text-slate-300 dark:hover:text-emerald-300"
                            }`}
                            title={navStep.title}
                          >
                            {navIndex + 1}. {navStep.short}
                          </span>
                        ))}
                      </div>
                    </div>
                  </div>
                </div>

'@

$labelIndex = $content.IndexOf("Stage {activeStep + 1} of {slabSteps.length}")

if ($labelIndex -lt 0) {
  "ERROR: Could not find Label Pill block. No label patch applied." | Out-File $report -Append
} else {
  $headerStart = $content.LastIndexOf('                <div className="relative mb-4', $labelIndex)
  $nextBlockNeedle = '                {index === 0 &&'
  $headerEnd = $content.IndexOf($nextBlockNeedle, $labelIndex)

  if ($headerStart -ge 0 -and $headerEnd -ge 0) {
    $content = $content.Remove($headerStart, $headerEnd - $headerStart)
    $content = $content.Insert($headerStart, $newHeader)
    "Label Pill replaced with softer rounded text-only stage version." | Out-File $report -Append
  } else {
    "ERROR: Could not locate full Label Pill block." | Out-File $report -Append
  }
}

# ------------------------------------------------------------
# 3. Soften the main carousel/form pill edges a bit too.
# ------------------------------------------------------------
$content = $content.Replace('rounded-[2.15rem]', 'rounded-[2.4rem]')
$content = $content.Replace('rounded-[1.55rem]', 'rounded-[1.9rem]')
$content = $content.Replace('rounded-[1.45rem]', 'rounded-[1.8rem]')

"Main carousel/form rounded corners softened where matching classes existed." | Out-File $report -Append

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
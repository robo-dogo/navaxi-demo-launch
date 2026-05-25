$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\mobile-frame"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "form-journey-shell-v1-$stamp.txt"
$backup = Join-Path $outDir "page.before-form-journey-shell-v1-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-form-journey-shell-v1-$stamp.txt"

"=== FORM JOURNEY SHELL V1 PATCH ===" | Out-File $report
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
# 1. Slightly increase mobile/tablet top breathing room.
#    Desktop lg values remain unchanged.
# ------------------------------------------------------------
$content = $content.Replace(
  'px-2 pb-[3.35rem] pt-[8.15rem] text-slate-950 dark:bg-slate-950 dark:text-white sm:px-3 sm:pt-[8.65rem] md:px-4 md:pb-[3.55rem] md:pt-[9.1rem] lg:px-6 lg:pb-44 lg:pt-24',
  'px-2 pb-[3.35rem] pt-[8.85rem] text-slate-950 dark:bg-slate-950 dark:text-white sm:px-3 sm:pt-[9.25rem] md:px-4 md:pb-[3.55rem] md:pt-[9.85rem] lg:px-6 lg:pb-44 lg:pt-24'
)

"Mobile/tablet top breathing room increased. Desktop unchanged." | Out-File $report -Append

# ------------------------------------------------------------
# 2. Replace CrystalSlab with stable FormJourneyShell-style container.
#    Keep same function name so existing JSX does not break.
# ------------------------------------------------------------
$start = $content.IndexOf("function CrystalSlab")
$end = $content.IndexOf("function OptionButton", $start)

if ($start -lt 0 -or $end -lt 0) {
  "ERROR: Could not locate CrystalSlab block. No shell patch applied." | Out-File $report -Append
  [System.IO.File]::WriteAllText($file, $content, (New-Object System.Text.UTF8Encoding($false)))
  notepad $report
  exit
}

$before = $content.Substring(0, $start)
$after = $content.Substring($end)

$newCrystalSlab = @'
function CrystalSlab({
  active,
  side,
  children,
}: {
  active: boolean;
  side: "left" | "right" | "center";
  children: React.ReactNode;
}) {
  const positionClass = active
    ? "relative z-20 translate-x-0 opacity-100 scale-100"
    : side === "left"
      ? "pointer-events-none absolute inset-0 -translate-x-[112%] opacity-0 scale-[0.94] z-0"
      : "pointer-events-none absolute inset-0 translate-x-[112%] opacity-0 scale-[0.94] z-0";

  // FORM JOURNEY SHELL V1:
  // Stable app-window height, like chatbot shell behavior, but for form journey.
  const frameHeight = "clamp(28.5rem, calc(100svh - 13.75rem), 42rem)";

  return (
    <section
      className={`transition-all duration-500 ease-out ${positionClass}`}
      aria-hidden={!active}
      style={active ? { height: frameHeight } : undefined}
    >
      <div className="relative flex h-full w-full items-end justify-center overflow-visible px-0 py-1 sm:px-2 md:px-6 lg:px-10 lg:py-2">
        {active && (
          <>
            <div
              className="pointer-events-none absolute left-2 top-[13%] hidden h-[74%] w-[22%] -rotate-3 rounded-[2.35rem] opacity-80 md:block"
              style={{
                background: "linear-gradient(135deg, rgba(16,185,129,0.30), rgba(14,165,233,0.17))",
                border: "1px solid rgba(16,185,129,0.36)",
                boxShadow: "0 20px 55px rgba(15,23,42,0.14)",
              }}
            />
            <div
              className="pointer-events-none absolute right-2 top-[13%] hidden h-[74%] w-[22%] rotate-3 rounded-[2.35rem] opacity-80 md:block"
              style={{
                background: "linear-gradient(135deg, rgba(14,165,233,0.26), rgba(168,85,247,0.20))",
                border: "1px solid rgba(14,165,233,0.34)",
                boxShadow: "0 20px 55px rgba(15,23,42,0.14)",
              }}
            />
          </>
        )}

        <div
          className="relative z-10 mx-auto flex h-full w-full max-w-5xl flex-col overflow-hidden rounded-[2.35rem]"
          style={{
            background: "linear-gradient(135deg, rgba(16,185,129,0.38), rgba(14,165,233,0.30) 48%, rgba(168,85,247,0.24))",
            border: "2px solid rgba(16,185,129,0.52)",
            borderRadius: "2.35rem",
            boxShadow: "0 30px 95px rgba(15,23,42,0.24), inset 0 1px 0 rgba(255,255,255,0.68)",
          }}
        >
          <div
            className="pointer-events-none absolute -left-20 -top-20 h-72 w-72 rounded-full"
            style={{ background: "rgba(16,185,129,0.40)", filter: "blur(44px)" }}
          />
          <div
            className="pointer-events-none absolute -right-24 top-20 h-72 w-72 rounded-full"
            style={{ background: "rgba(14,165,233,0.36)", filter: "blur(46px)" }}
          />
          <div
            className="pointer-events-none absolute bottom-[-6rem] left-1/3 h-72 w-72 rounded-full"
            style={{ background: "rgba(168,85,247,0.30)", filter: "blur(52px)" }}
          />

          <div className="relative h-full overflow-y-auto p-1.5 sm:p-2.5 md:p-4 lg:p-5">
            <div
              className="min-h-full rounded-[2.35rem] p-2 sm:p-3 md:p-5 lg:p-6"
              style={{
                background: "rgba(255,255,255,0.88)",
                border: "1px solid rgba(255,255,255,0.92)",
                borderRadius: "2.35rem",
                boxShadow: "0 18px 55px rgba(15,23,42,0.14), inset 0 1px 0 rgba(255,255,255,0.96)",
              }}
            >
              {children}
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}

'@

$content = $before + $newCrystalSlab + $after

"CrystalSlab replaced with FormJourneyShell-style stable app-window." | Out-File $report -Append

# ------------------------------------------------------------
# 3. Keep outer frame bottom-oriented, not footer-fixed.
# ------------------------------------------------------------
$content = $content.Replace(
  '<section className="mx-auto flex min-h-[calc(100svh-13rem)] max-w-7xl flex-col justify-end gap-3 pb-0 md:min-h-[calc(100svh-13.75rem)] md:pb-0 lg:min-h-[calc(100vh-13rem)] lg:justify-center lg:pb-0">',
  '<section className="mx-auto flex min-h-[calc(100svh-13rem)] max-w-7xl flex-col justify-end gap-3 pb-0 md:min-h-[calc(100svh-13.75rem)] md:pb-0 lg:min-h-[calc(100vh-13rem)] lg:justify-center lg:pb-0">'
)

$content = $content.Replace(
  '<section className="order-1 relative w-full overflow-visible pb-0 md:pb-0 lg:pb-6">',
  '<section className="order-1 relative w-full overflow-visible pb-0 md:pb-0 lg:pb-6">'
)

"Outer frame preserved as bottom-oriented but not fixed to footer." | Out-File $report -Append

# ------------------------------------------------------------
# 4. Save and build.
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
$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\carousel-card"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "actual-carousel-stage-patch-$stamp.txt"
$backup = Join-Path $outDir "page.before-actual-carousel-stage-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-actual-carousel-stage-$stamp.txt"

"=== ACTUAL CAROUSEL STAGE PATCH ===" | Out-File $report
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

$start = $content.IndexOf("function CrystalSlab")
$end = $content.IndexOf("function OptionButton", $start)

if ($start -lt 0) {
  "ERROR: function CrystalSlab not found." | Out-File $report -Append
  notepad $report
  exit
}

if ($end -lt 0) {
  "ERROR: function OptionButton not found after CrystalSlab." | Out-File $report -Append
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
    ? "translate-x-0 opacity-100 scale-100 z-20"
    : side === "left"
      ? "-translate-x-[115%] opacity-0 scale-[0.94] z-0"
      : "translate-x-[115%] opacity-0 scale-[0.94] z-0";

  return (
    <section
      className={`absolute inset-0 transition-all duration-500 ease-out ${positionClass}`}
      aria-hidden={!active}
    >
      <div className="relative flex h-full items-stretch justify-center px-1 py-2 sm:px-4 md:px-10">
        {active && (
          <>
            <div
              className="pointer-events-none absolute left-0 top-12 hidden h-[78%] w-[22%] -rotate-2 rounded-[2rem] md:block"
              style={{
                background:
                  "linear-gradient(135deg, rgba(16,185,129,0.28), rgba(14,165,233,0.18))",
                border: "1px solid rgba(16,185,129,0.34)",
                boxShadow: "0 22px 60px rgba(15,23,42,0.14)",
                filter: "blur(0.2px)",
              }}
            />
            <div
              className="pointer-events-none absolute right-0 top-12 hidden h-[78%] w-[22%] rotate-2 rounded-[2rem] md:block"
              style={{
                background:
                  "linear-gradient(135deg, rgba(14,165,233,0.24), rgba(168,85,247,0.20))",
                border: "1px solid rgba(14,165,233,0.32)",
                boxShadow: "0 22px 60px rgba(15,23,42,0.14)",
                filter: "blur(0.2px)",
              }}
            />
          </>
        )}

        <div
          className="relative h-full w-full max-w-5xl overflow-hidden rounded-[2rem]"
          style={{
            background:
              "linear-gradient(135deg, rgba(16,185,129,0.34), rgba(14,165,233,0.26) 48%, rgba(168,85,247,0.22))",
            border: "2px solid rgba(16,185,129,0.48)",
            boxShadow:
              "0 28px 90px rgba(15,23,42,0.24), inset 0 1px 0 rgba(255,255,255,0.62)",
          }}
        >
          <div
            className="pointer-events-none absolute left-[-4rem] top-[-4rem] h-72 w-72 rounded-full"
            style={{
              background: "rgba(16,185,129,0.38)",
              filter: "blur(42px)",
            }}
          />
          <div
            className="pointer-events-none absolute right-[-5rem] top-16 h-72 w-72 rounded-full"
            style={{
              background: "rgba(14,165,233,0.35)",
              filter: "blur(46px)",
            }}
          />
          <div
            className="pointer-events-none absolute bottom-[-6rem] left-1/3 h-72 w-72 rounded-full"
            style={{
              background: "rgba(168,85,247,0.30)",
              filter: "blur(52px)",
            }}
          />

          <div className="relative h-full overflow-y-auto p-3 md:p-5">
            <div
              className="min-h-full rounded-[1.45rem] p-4 md:p-6"
              style={{
                background: "rgba(255,255,255,0.84)",
                border: "1px solid rgba(255,255,255,0.86)",
                boxShadow:
                  "0 16px 50px rgba(15,23,42,0.13), inset 0 1px 0 rgba(255,255,255,0.92)",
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

$newContent = $before + $newCrystalSlab + $after

# Make the carousel stage taller and allow side preview cards to be seen.
$newContent = $newContent.Replace(
  '<section className="relative flex-1 overflow-hidden">',
  '<section className="relative min-h-[720px] flex-1 overflow-visible md:min-h-[680px]">'
)

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $newContent, $utf8NoBom)

"CrystalSlab replaced with actual visible carousel stage." | Out-File $report -Append
"Carousel section min-height/overflow adjusted." | Out-File $report -Append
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
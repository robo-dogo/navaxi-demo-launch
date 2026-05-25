$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\carousel-card"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "carousel-stage-no-collapse-patch-$stamp.txt"
$backup = Join-Path $outDir "page.before-carousel-stage-no-collapse-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-carousel-stage-no-collapse-$stamp.txt"

"=== CAROUSEL STAGE NO-COLLAPSE PATCH ===" | Out-File $report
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
    ? "relative z-20 translate-x-0 opacity-100 scale-100"
    : side === "left"
      ? "pointer-events-none absolute inset-0 -translate-x-[112%] opacity-0 scale-[0.94] z-0"
      : "pointer-events-none absolute inset-0 translate-x-[112%] opacity-0 scale-[0.94] z-0";

  return (
    <section
      className={`transition-all duration-500 ease-out ${positionClass}`}
      aria-hidden={!active}
      style={active ? { minHeight: "720px" } : undefined}
    >
      <div className="relative min-h-[720px] w-full overflow-visible px-1 py-3 sm:px-3 md:px-10">
        {active && (
          <>
            <div
              className="pointer-events-none absolute left-2 top-16 hidden h-[78%] w-[22%] -rotate-3 rounded-[2rem] opacity-85 md:block"
              style={{
                background: "linear-gradient(135deg, rgba(16,185,129,0.32), rgba(14,165,233,0.18))",
                border: "1px solid rgba(16,185,129,0.40)",
                boxShadow: "0 22px 60px rgba(15,23,42,0.16)",
              }}
            />
            <div
              className="pointer-events-none absolute right-2 top-16 hidden h-[78%] w-[22%] rotate-3 rounded-[2rem] opacity-85 md:block"
              style={{
                background: "linear-gradient(135deg, rgba(14,165,233,0.28), rgba(168,85,247,0.22))",
                border: "1px solid rgba(14,165,233,0.38)",
                boxShadow: "0 22px 60px rgba(15,23,42,0.16)",
              }}
            />
          </>
        )}

        <div
          className="relative z-10 mx-auto min-h-[690px] w-full max-w-5xl overflow-hidden rounded-[2.15rem]"
          style={{
            background: "linear-gradient(135deg, rgba(16,185,129,0.38), rgba(14,165,233,0.30) 48%, rgba(168,85,247,0.24))",
            border: "2px solid rgba(16,185,129,0.52)",
            boxShadow: "0 30px 95px rgba(15,23,42,0.26), inset 0 1px 0 rgba(255,255,255,0.68)",
          }}
        >
          <div
            className="pointer-events-none absolute -left-20 -top-20 h-80 w-80 rounded-full"
            style={{ background: "rgba(16,185,129,0.42)", filter: "blur(46px)" }}
          />
          <div
            className="pointer-events-none absolute -right-24 top-20 h-80 w-80 rounded-full"
            style={{ background: "rgba(14,165,233,0.38)", filter: "blur(48px)" }}
          />
          <div
            className="pointer-events-none absolute bottom-[-7rem] left-1/3 h-80 w-80 rounded-full"
            style={{ background: "rgba(168,85,247,0.32)", filter: "blur(54px)" }}
          />

          <div className="relative min-h-[690px] overflow-y-auto p-3 md:p-5">
            <div
              className="min-h-[650px] rounded-[1.55rem] p-4 md:p-6"
              style={{
                background: "rgba(255,255,255,0.88)",
                border: "1px solid rgba(255,255,255,0.92)",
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

$newContent = $before + $newCrystalSlab + $after

# Force the slab stage container to allow visible height and side cards.
$pattern = '<section className="relative[^"]*">\s*\r?\n\s*\{slabSteps\.map\(\(step, index\) => \('
$replacement = '<section className="relative w-full overflow-visible pb-8">' + "`r`n" + '            {slabSteps.map((step, index) => ('

$regex = New-Object System.Text.RegularExpressions.Regex($pattern, [System.Text.RegularExpressions.RegexOptions]::Singleline)
$matches = $regex.Matches($newContent)

if ($matches.Count -gt 0) {
  $newContent = $regex.Replace($newContent, $replacement, 1)
  "Stage section patched to non-collapsing visible container." | Out-File $report -Append
} else {
  "WARNING: Stage section pattern not found. CrystalSlab still patched." | Out-File $report -Append
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $newContent, $utf8NoBom)

"CrystalSlab replaced with non-collapsing carousel card." | Out-File $report -Append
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
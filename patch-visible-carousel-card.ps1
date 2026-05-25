$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\carousel-card"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "visible-carousel-card-patch-$stamp.txt"
$backup = Join-Path $outDir "page.before-visible-carousel-card-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-visible-carousel-card-$stamp.txt"

"=== VISIBLE CAROUSEL CARD PATCH ===" | Out-File $report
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
    ? "translate-x-0 opacity-100 scale-100"
    : side === "left"
      ? "-translate-x-[108%] opacity-0 scale-[0.96]"
      : "translate-x-[108%] opacity-0 scale-[0.96]";

  return (
    <section
      className={`absolute inset-0 transition-all duration-500 ease-out ${positionClass}`}
      aria-hidden={!active}
    >
      <div
        className="relative h-full overflow-hidden rounded-[2rem]"
        style={{
          background:
            "linear-gradient(135deg, rgba(16,185,129,0.24), rgba(14,165,233,0.22) 48%, rgba(168,85,247,0.18))",
          border: "2px solid rgba(16,185,129,0.38)",
          boxShadow:
            "0 26px 90px rgba(15,23,42,0.22), inset 0 1px 0 rgba(255,255,255,0.55)",
          backdropFilter: "blur(18px)",
          WebkitBackdropFilter: "blur(18px)",
        }}
      >
        <div
          className="pointer-events-none absolute -left-24 -top-24 h-72 w-72 rounded-full"
          style={{
            background: "rgba(16,185,129,0.32)",
            filter: "blur(42px)",
          }}
        />
        <div
          className="pointer-events-none absolute -right-24 top-16 h-72 w-72 rounded-full"
          style={{
            background: "rgba(14,165,233,0.30)",
            filter: "blur(46px)",
          }}
        />
        <div
          className="pointer-events-none absolute bottom-[-6rem] left-1/3 h-72 w-72 rounded-full"
          style={{
            background: "rgba(168,85,247,0.24)",
            filter: "blur(52px)",
          }}
        />

        <div
          className="pointer-events-none absolute inset-0 rounded-[2rem]"
          style={{
            background:
              "linear-gradient(135deg, rgba(255,255,255,0.34), rgba(255,255,255,0.10) 42%, rgba(255,255,255,0.04))",
          }}
        />

        <div className="relative h-full overflow-y-auto p-3 md:p-5">
          <div
            className="min-h-full rounded-[1.55rem] p-4 md:p-6"
            style={{
              background: "rgba(255,255,255,0.78)",
              border: "1px solid rgba(255,255,255,0.78)",
              boxShadow:
                "inset 0 1px 0 rgba(255,255,255,0.90), 0 18px 50px rgba(15,23,42,0.12)",
              backdropFilter: "blur(14px)",
              WebkitBackdropFilter: "blur(14px)",
            }}
          >
            {children}
          </div>
        </div>
      </div>
    </section>
  );
}

'@

$newContent = $before + $newCrystalSlab + $after

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $newContent, $utf8NoBom)

"CrystalSlab replaced with visible carousel card version." | Out-File $report -Append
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
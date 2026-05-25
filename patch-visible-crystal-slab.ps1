$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\glass-polish"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "visible-crystal-slab-patch-$stamp.txt"
$backup = Join-Path $outDir "page.before-visible-crystal-slab-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-visible-crystal-slab-$stamp.txt"

"=== VISIBLE CRYSTAL SLAB PATCH ===" | Out-File $report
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
    ? "translate-x-0 opacity-100"
    : side === "left"
      ? "-translate-x-[110%] opacity-0"
      : "translate-x-[110%] opacity-0";

  return (
    <section
      className={`absolute inset-0 transition-all duration-500 ease-out ${positionClass}`}
      aria-hidden={!active}
    >
      <div className="relative h-full overflow-hidden rounded-[2.25rem] border border-white/85 bg-white/[0.46] shadow-[0_30px_90px_rgba(15,23,42,0.22)] ring-1 ring-white/80 backdrop-blur-2xl dark:border-white/[0.18] dark:bg-slate-950/[0.34] dark:shadow-[0_30px_90px_rgba(0,0,0,0.55)] dark:ring-white/[0.12]">
        <div className="pointer-events-none absolute inset-0 bg-[radial-gradient(circle_at_12%_12%,rgba(16,185,129,0.26),transparent_31%),radial-gradient(circle_at_88%_18%,rgba(59,130,246,0.22),transparent_30%),radial-gradient(circle_at_48%_96%,rgba(244,114,182,0.18),transparent_38%),linear-gradient(135deg,rgba(255,255,255,0.80),rgba(255,255,255,0.34)_45%,rgba(255,255,255,0.18))] dark:bg-[radial-gradient(circle_at_12%_12%,rgba(16,185,129,0.18),transparent_31%),radial-gradient(circle_at_88%_18%,rgba(59,130,246,0.20),transparent_30%),radial-gradient(circle_at_48%_96%,rgba(244,114,182,0.16),transparent_38%),linear-gradient(135deg,rgba(15,23,42,0.68),rgba(15,23,42,0.36)_45%,rgba(15,23,42,0.22))]" />
        <div className="pointer-events-none absolute -left-20 -top-20 h-56 w-56 rounded-full bg-emerald-300/35 blur-3xl dark:bg-emerald-400/18" />
        <div className="pointer-events-none absolute -right-24 top-12 h-64 w-64 rounded-full bg-sky-300/30 blur-3xl dark:bg-sky-400/16" />
        <div className="pointer-events-none absolute bottom-[-5rem] left-1/3 h-64 w-64 rounded-full bg-pink-300/24 blur-3xl dark:bg-pink-400/14" />
        <div className="pointer-events-none absolute inset-x-8 top-0 h-px bg-gradient-to-r from-transparent via-white to-transparent opacity-95" />
        <div className="pointer-events-none absolute inset-y-8 left-0 w-px bg-gradient-to-b from-transparent via-white to-transparent opacity-70" />
        <div className="pointer-events-none absolute inset-0 rounded-[2.25rem] shadow-[inset_0_1px_0_rgba(255,255,255,0.82),inset_0_-40px_90px_rgba(255,255,255,0.16)] dark:shadow-[inset_0_1px_0_rgba(255,255,255,0.18),inset_0_-40px_90px_rgba(255,255,255,0.04)]" />

        <div className="relative h-full overflow-y-auto p-4 md:p-6">
          <div className="rounded-[1.6rem] border border-white/55 bg-white/[0.38] p-4 shadow-[inset_0_1px_0_rgba(255,255,255,0.75)] backdrop-blur-md dark:border-white/[0.10] dark:bg-white/[0.05] md:p-5">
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

"CrystalSlab replaced with stronger visible glass version." | Out-File $report -Append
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
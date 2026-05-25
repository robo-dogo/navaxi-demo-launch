$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\glass-polish"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "list-property-glass-class-patch-$stamp.txt"
$backup = Join-Path $outDir "page.before-glass-class-patch-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-glass-class-patch-$stamp.txt"

"=== LIST PROPERTY GLASS CLASS PATCH ===" | Out-File $report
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

$replacements = [ordered]@{
  "bg-white/62"       = "bg-white/[0.62]"
  "dark:bg-white/7"   = "dark:bg-white/[0.07]"
  "bg-white/58"       = "bg-white/[0.58]"
  "bg-white/55"       = "bg-white/[0.55]"
  "bg-white/85"       = "bg-white/[0.85]"
  "hover:bg-white/85" = "hover:bg-white/[0.85]"
  "dark:bg-white/15"  = "dark:bg-white/[0.15]"
}

foreach ($key in $replacements.Keys) {
  $countBefore = ([regex]::Matches($content, [regex]::Escape($key))).Count
  $content = $content.Replace($key, $replacements[$key])
  "$key -> $($replacements[$key]) : $countBefore replacement(s)" | Out-File $report -Append
}

# Strengthen the main CrystalSlab glass surface only.
$oldCrystalSurface = 'relative h-full overflow-hidden rounded-[2.1rem] border border-white/70 bg-white/[0.62] shadow-2xl ring-1 ring-slate-200/60 backdrop-blur-2xl dark:border-white/10 dark:bg-white/[0.07] dark:ring-white/10'

$newCrystalSurface = 'relative h-full overflow-hidden rounded-[2.1rem] border border-white/80 bg-white/[0.68] shadow-[0_24px_80px_rgba(15,23,42,0.18)] ring-1 ring-white/70 backdrop-blur-2xl dark:border-white/[0.16] dark:bg-white/[0.08] dark:shadow-[0_24px_80px_rgba(0,0,0,0.42)] dark:ring-white/[0.12]'

if ($content.Contains($oldCrystalSurface)) {
  $content = $content.Replace($oldCrystalSurface, $newCrystalSurface)
  "CrystalSlab main glass surface strengthened." | Out-File $report -Append
} else {
  "WARNING: Exact CrystalSlab surface string not found. Basic opacity class replacements still applied." | Out-File $report -Append
}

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
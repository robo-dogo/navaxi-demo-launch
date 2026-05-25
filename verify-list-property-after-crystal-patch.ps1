$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$outDir = Join-Path $root "debug-output\runtime-button"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$page = Join-Path $root "app\list-property\page.tsx"
$report = Join-Path $outDir "verify-after-crystal-patch-$stamp.txt"
$buildOut = Join-Path $outDir "build-after-crystal-patch-$stamp.txt"

"=== VERIFY AFTER CRYSTAL PATCH ===" | Out-File $report
"Date: $(Get-Date)" | Out-File $report -Append
"File: $page" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $page)) {
  "ERROR: app\list-property\page.tsx not found." | Out-File $report -Append
  notepad $report
  exit
}

$content = Get-Content $page -Raw
$lines = Get-Content $page

$start = $content.IndexOf("function CrystalSlab")
$end = $content.IndexOf("function SwitchPill", $start)

"=== CRYSTAL SLAB CHECK ===" | Out-File $report -Append

if ($start -lt 0) {
  "ERROR: function CrystalSlab not found." | Out-File $report -Append
} elseif ($end -lt 0) {
  "ERROR: function SwitchPill not found after CrystalSlab." | Out-File $report -Append
} else {
  $block = $content.Substring($start, $end - $start)

  if ($block -match "<button") {
    "WARNING: CrystalSlab still contains <button>." | Out-File $report -Append
  } else {
    "OK: CrystalSlab no longer contains <button>." | Out-File $report -Append
  }

  if ($block -match "<div") {
    "OK: CrystalSlab contains <div> wrapper." | Out-File $report -Append
  }

  "" | Out-File $report -Append
  "=== CRYSTAL SLAB BLOCK ===" | Out-File $report -Append
  $block | Out-File $report -Append
}

"" | Out-File $report -Append
"=== LINES 1025 TO 1060 ===" | Out-File $report -Append

for ($i = 1024; $i -le 1059 -and $i -lt $lines.Count; $i++) {
  "{0,5}: {1}" -f ($i + 1), $lines[$i] | Out-File $report -Append
}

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
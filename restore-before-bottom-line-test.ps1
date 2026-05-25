$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$page = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\mobile-frame"
$report = Join-Path $outDir "restore-before-bottom-line-test-$stamp.txt"
$buildOut = Join-Path $outDir "build-after-restore-before-bottom-line-test-$stamp.txt"

"=== RESTORE BEFORE BOTTOM LINE TEST ===" | Out-File $report
"Date: $(Get-Date)" | Out-File $report -Append
"" | Out-File $report -Append

$latestBackup = Get-ChildItem $outDir -Filter "page.before-carousel-bottom-line-test-*.tsx.txt" |
  Sort-Object LastWriteTime -Descending |
  Select-Object -First 1

if ($null -eq $latestBackup) {
  "ERROR: No page.before-carousel-bottom-line-test backup found." | Out-File $report -Append
  notepad $report
  exit
}

Copy-Item $page (Join-Path $outDir "page.rejected-bottom-line-test-$stamp.tsx.txt") -Force
Copy-Item $latestBackup.FullName $page -Force

"Restored from:" | Out-File $report -Append
$latestBackup.FullName | Out-File $report -Append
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
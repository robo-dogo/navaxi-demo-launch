$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"

$admin = Join-Path $root "app\admin\page.tsx"
$outDir = Join-Path $root "debug-output\journey-schema"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "restore-admin-page-after-promptbar-error-$stamp.txt"
$buildOut = Join-Path $outDir "build-after-restore-admin-page-$stamp.txt"

"=== RESTORE ADMIN PAGE AFTER PROMPTBAR ERROR ===" | Out-File $report
"Date: $(Get-Date)" | Out-File $report -Append
"" | Out-File $report -Append

$backup = Get-ChildItem $outDir -Filter "admin-page.before-promptbar-fix-*.tsx.txt" |
  Sort-Object LastWriteTime -Descending |
  Select-Object -First 1

if ($null -eq $backup) {
  "ERROR: No admin-page.before-promptbar-fix backup found." | Out-File $report -Append
  notepad $report
  exit
}

Copy-Item $admin (Join-Path $outDir "admin-page.broken-promptbar-insert-$stamp.tsx.txt") -Force
Copy-Item $backup.FullName $admin -Force

"Restored admin page from:" | Out-File $report -Append
$backup.FullName | Out-File $report -Append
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
$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"

$page = Join-Path $root "app\list-property\page.tsx"
$shell = Join-Path $root "components\PublicAIShell.tsx"
$outDir = Join-Path $root "debug-output\shell-frame"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "restore-before-listing-form-tab-$stamp.txt"
$buildOut = Join-Path $outDir "build-after-restore-before-listing-form-tab-$stamp.txt"

"=== RESTORE BEFORE LISTING FORM TAB PATCH ===" | Out-File $report
"Date: $(Get-Date)" | Out-File $report -Append
"" | Out-File $report -Append

$pageBackup = Get-ChildItem $outDir -Filter "page.before-listing-form-tab-*.tsx.txt" |
  Sort-Object LastWriteTime -Descending |
  Select-Object -First 1

$shellBackup = Get-ChildItem $outDir -Filter "PublicAIShell.before-listing-form-tab-*.tsx.txt" |
  Sort-Object LastWriteTime -Descending |
  Select-Object -First 1

if ($null -eq $pageBackup) {
  "ERROR: No page.before-listing-form-tab backup found." | Out-File $report -Append
  notepad $report
  exit
}

if ($null -eq $shellBackup) {
  "ERROR: No PublicAIShell.before-listing-form-tab backup found." | Out-File $report -Append
  notepad $report
  exit
}

Copy-Item $page (Join-Path $outDir "page.broken-listing-form-tab-$stamp.tsx.txt") -Force
Copy-Item $shell (Join-Path $outDir "PublicAIShell.broken-listing-form-tab-$stamp.tsx.txt") -Force

Copy-Item $pageBackup.FullName $page -Force
Copy-Item $shellBackup.FullName $shell -Force

"Restored page from:" | Out-File $report -Append
$pageBackup.FullName | Out-File $report -Append
"" | Out-File $report -Append

"Restored PublicAIShell from:" | Out-File $report -Append
$shellBackup.FullName | Out-File $report -Append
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
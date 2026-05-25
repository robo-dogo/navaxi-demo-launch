$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugRoot = Join-Path $root "debug-output"
$reportDir = Join-Path $debugRoot "build-fix"
$quarantineDir = Join-Path $debugRoot "quarantined-code-backups-$stamp"

New-Item -ItemType Directory -Force -Path $debugRoot | Out-Null
New-Item -ItemType Directory -Force -Path $reportDir | Out-Null
New-Item -ItemType Directory -Force -Path $quarantineDir | Out-Null

$report = Join-Path $reportDir "build-fix-report-$stamp.txt"

"=== STAYFINDER BUILD FIX REPORT ===" | Out-File $report
"Date: $(Get-Date)" | Out-File $report -Append
"Root: $root" | Out-File $report -Append
"" | Out-File $report -Append

"=== STEP 1: Find .ts / .tsx files inside debug-output ===" | Out-File $report -Append

$codeBackupFiles = Get-ChildItem -Path $debugRoot -Recurse -File -Include *.ts,*.tsx |
  Where-Object {
    $_.FullName -notlike "$quarantineDir*"
  }

if ($codeBackupFiles.Count -eq 0) {
  "No .ts or .tsx files found inside debug-output." | Out-File $report -Append
} else {
  foreach ($file in $codeBackupFiles) {
    $safeName = $file.FullName.Replace($root, "").TrimStart("\").Replace("\", "__")
    $destination = Join-Path $quarantineDir "$safeName.txt"

    Move-Item -Path $file.FullName -Destination $destination -Force

    "Moved:" | Out-File $report -Append
    "  From: $($file.FullName)" | Out-File $report -Append
    "  To:   $destination" | Out-File $report -Append
    "" | Out-File $report -Append
  }
}

"" | Out-File $report -Append
"=== STEP 2: Build check ===" | Out-File $report -Append

cmd /c "npm run build" >> $report 2>&1

"" | Out-File $report -Append
"=== END REPORT ===" | Out-File $report -Append

Write-Host ""
Write-Host "Done."
Write-Host "Open this report:"
Write-Host $report
Write-Host ""
notepad $report
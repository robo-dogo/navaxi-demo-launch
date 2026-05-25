$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$debugDir = Join-Path $root "debug-output"
$outDir = Join-Path $debugDir "build-fix"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$report = Join-Path $outDir "debug-output-typecheck-fix-$stamp.txt"

"=== DEBUG OUTPUT TYPECHECK FIX ===" | Out-File $report
"Date: $(Get-Date)" | Out-File $report -Append
"" | Out-File $report -Append

Set-Location $root

"=== STEP 1: Rename TypeScript backup files inside debug-output ===" | Out-File $report -Append

if (Test-Path $debugDir) {
  $files = Get-ChildItem -Path $debugDir -Recurse -File -Include *.ts,*.tsx

  if ($files.Count -eq 0) {
    "No .ts/.tsx files found inside debug-output." | Out-File $report -Append
  } else {
    foreach ($file in $files) {
      $newName = "$($file.FullName).backup.txt"
      Move-Item -Path $file.FullName -Destination $newName -Force
      "Renamed: $($file.FullName) -> $newName" | Out-File $report -Append
    }
  }
} else {
  "debug-output folder not found." | Out-File $report -Append
}

"" | Out-File $report -Append
"=== STEP 2: Exclude debug-output from tsconfig.json ===" | Out-File $report -Append

$tsconfigPath = Join-Path $root "tsconfig.json"

if (Test-Path $tsconfigPath) {
  Copy-Item $tsconfigPath "$tsconfigPath.backup-before-debug-output-exclude-$stamp" -Force

  $json = Get-Content $tsconfigPath -Raw | ConvertFrom-Json

  if (-not $json.PSObject.Properties.Name.Contains("exclude")) {
    $json | Add-Member -MemberType NoteProperty -Name "exclude" -Value @()
  }

  $excludeList = @($json.exclude)
  $needed = @("node_modules", "debug-output", "debug-output/**/*")

  foreach ($item in $needed) {
    if ($excludeList -notcontains $item) {
      $excludeList += $item
    }
  }

  $json.exclude = $excludeList

  $json |
    ConvertTo-Json -Depth 20 |
    Set-Content $tsconfigPath -Encoding UTF8

  "Updated tsconfig.json exclude list." | Out-File $report -Append
} else {
  "tsconfig.json not found." | Out-File $report -Append
}

"" | Out-File $report -Append
"=== STEP 3: Build check ===" | Out-File $report -Append

npm run build *>&1 | Out-File $report -Append

Write-Host "Done. Upload this report:"
Write-Host $report
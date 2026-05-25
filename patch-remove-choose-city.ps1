$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$debugDir = Join-Path $root "debug-output"
if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$report = Join-Path $debugDir "remove-choose-city-$stamp.txt"

"PATCH: remove exact Choose City button wrapper" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Root: $root" | Out-File $report -Append
"" | Out-File $report -Append

$files = Get-ChildItem -Path $root -Recurse -Include *.tsx,*.ts,*.jsx,*.js |
  Where-Object {
    $_.FullName -notmatch "\\node_modules\\" -and
    $_.FullName -notmatch "\\.next\\" -and
    $_.FullName -notmatch "\\debug-output\\"
  }

$changedFiles = @()
$foundFiles = @()

foreach ($file in $files) {
  $path = $file.FullName
  $content = Get-Content -Raw -Path $path

  if ($content -match "Choose City") {
    $foundFiles += $path

    "" | Out-File $report -Append
    "FOUND: $path" | Out-File $report -Append

    $matches = Select-String -Path $path -Pattern "Choose City" -Context 8,8
    $matches | ForEach-Object {
      $_.ToString() | Out-File $report -Append
    }

    $original = $content

    # TSX/JSX source form: className
    $patternClassName = '(?s)\s*<div\s+className="relative flex justify-end gap-1\.5">\s*<button\s+type="button"\s+className="rounded-lg bg-emerald-300 px-2\.5 py-1\.5 text-\[10px\] font-black text-slate-950 transition active:scale-95">\s*Choose City\s*</button>\s*</div>'

    # Rendered/HTML-like form: class
    $patternClass = '(?s)\s*<div\s+class="relative flex justify-end gap-1\.5">\s*<button\s+type="button"\s+class="rounded-lg bg-emerald-300 px-2\.5 py-1\.5 text-\[10px\] font-black text-slate-950 transition active:scale-95">\s*Choose City\s*</button>\s*</div>'

    $content = [regex]::Replace($content, $patternClassName, "")
    $content = [regex]::Replace($content, $patternClass, "")

    if ($content -ne $original) {
      $backup = "$path.bak-remove-choose-city-$stamp"
      Copy-Item -Path $path -Destination $backup -Force
      Set-Content -Path $path -Value $content -Encoding UTF8

      $changedFiles += $path
      "CHANGED: $path" | Out-File $report -Append
      "BACKUP: $backup" | Out-File $report -Append
    } else {
      "NOT CHANGED: exact removable wrapper was not matched in this file." | Out-File $report -Append
    }
  }
}

"" | Out-File $report -Append
"SUMMARY" | Out-File $report -Append
"Files containing Choose City: $($foundFiles.Count)" | Out-File $report -Append
"Files changed: $($changedFiles.Count)" | Out-File $report -Append

if ($changedFiles.Count -gt 0) {
  "" | Out-File $report -Append
  "Changed files:" | Out-File $report -Append
  $changedFiles | Out-File $report -Append
}

if ($foundFiles.Count -gt 0 -and $changedFiles.Count -eq 0) {
  "" | Out-File $report -Append
  "WARNING: Choose City was found, but the exact wrapper pattern did not match." | Out-File $report -Append
  "Send this report file so we can patch the actual source shape safely." | Out-File $report -Append
}

Write-Host ""
Write-Host "Done."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Files changed: $($changedFiles.Count)"
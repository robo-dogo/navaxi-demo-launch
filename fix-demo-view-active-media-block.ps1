$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "fix-demo-view-active-media-block-$stamp.txt"
$file = Join-Path $root "app\demo-view\page.tsx"

"FIX demo-view activeMedia hero block" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing app\demo-view\page.tsx"
}

Copy-Item $file "$file.bak-fix-active-media-block-$stamp" -Force
"BACKUP: $file.bak-fix-active-media-block-$stamp" | Out-File $report -Append

$lines = Get-Content -Path $file
$out = New-Object System.Collections.Generic.List[string]

for ($i = 0; $i -lt $lines.Count; $i++) {
  $line = $lines[$i]

  # Repair any broken hero section line.
  if ($line -match '^\s*<section\s+className="relative\s+h-\[56svh\]') {
    $indent = ([regex]::Match($line, '^\s*')).Value
    $out.Add($indent + '<section className="relative h-[56svh] min-h-[22rem] overflow-visible bg-slate-950">')
    "PATCHED line $($i + 1): repaired h-[56svh] section opening tag" | Out-File $report -Append
    continue
  }

  # Repair split alt expression:
  # alt={safeText(selectedProperty.title) ||
  # "Property detail"}
  if ($line -match '^\s*alt=\{safeText\(selectedProperty\.title\)\s*\|\|\s*$') {
    $indent = ([regex]::Match($line, '^\s*')).Value
    $next = if ($i + 1 -lt $lines.Count) { $lines[$i + 1] } else { "" }

    if ($next -match '^\s*"Property detail"\}') {
      $out.Add($indent + 'alt={safeText(selectedProperty.title) || "Property detail"}')
      $i++
      "PATCHED lines $($i)-$($i + 1): repaired split alt expression" | Out-File $report -Append
      continue
    }
  }

  # Repair malformed one-line alt if it exists.
  if ($line -match 'alt=\{safeText\(selectedProperty\.title\)\s*\|\|') {
    $fixed = [regex]::Replace(
      $line,
      'alt=\{safeText\(selectedProperty\.title\)\s*\|\|.*$',
      'alt={safeText(selectedProperty.title) || "Property detail"}'
    )
    $out.Add($fixed)
    "PATCHED line $($i + 1): repaired malformed alt expression" | Out-File $report -Append
    continue
  }

  $out.Add($line)
}

$content = $out -join "`r`n"

# Extra safety: remove accidental duplicate broken text if still present.
$content = $content -replace '\r?\n\s*"Property detail"\}', ''

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $content, $utf8NoBom)

"" | Out-File $report -Append
"Post-check h-[56svh] lines:" | Out-File $report -Append
Select-String -Path $file -Pattern 'h-\[56svh\]' -Context 1,2 | Out-File $report -Append

"" | Out-File $report -Append
"Post-check activeMedia lines:" | Out-File $report -Append
Select-String -Path $file -Pattern 'activeMedia|Property detail' -Context 2,2 | Out-File $report -Append

Write-Host ""
Write-Host "activeMedia block repair complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-active-media-fix.txt"
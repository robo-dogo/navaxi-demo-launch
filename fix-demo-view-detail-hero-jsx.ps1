$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "fix-demo-view-detail-hero-jsx-$stamp.txt"
$file = Join-Path $root "app\demo-view\page.tsx"

"FIX demo-view detail hero JSX block" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing app\demo-view\page.tsx"
}

Copy-Item $file "$file.bak-fix-detail-hero-jsx-$stamp" -Force
"BACKUP: $file.bak-fix-detail-hero-jsx-$stamp" | Out-File $report -Append

$lines = Get-Content -Path $file
$out = New-Object System.Collections.Generic.List[string]

$i = 0
while ($i -lt $lines.Count) {
  $line = $lines[$i]

  # Repair the specific internal detail hero section that contains activeMedia.
  # We detect the broken/target section by h-[56svh], then replace its opening
  # section tag area up to the <img line with a clean JSX opening block.
  if ($line -match '^\s*<section\s+className="relative\s+h-\[56svh\]') {
    $indent = ([regex]::Match($line, '^\s*')).Value

    $out.Add($indent + '<section')
    $out.Add($indent + '  className="relative h-[56svh] min-h-[22rem] overflow-visible bg-slate-950"')
    $out.Add($indent + '  onDoubleClick={() => setPropertyDetailLiked(true)}')
    $out.Add($indent + '>')

    "PATCHED near line $($i + 1): rebuilt h-[56svh] section opening block" | Out-File $report -Append

    # Skip old broken section-opening fragments until the img tag.
    $i++
    while ($i -lt $lines.Count -and $lines[$i] -notmatch '^\s*<img\b') {
      $skipped = $lines[$i]
      "  skipped old fragment line $($i + 1): $skipped" | Out-File $report -Append
      $i++
    }

    # Do not increment past <img>; next loop writes it normally.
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
      "PATCHED lines $($i + 1)-$($i + 2): repaired split alt expression" | Out-File $report -Append
      $i += 2
      continue
    }
  }

  # Repair malformed one-line alt if it exists.
  if ($line -match 'alt=\{safeText\(selectedProperty\.title\)\s*\|\|') {
    $indent = ([regex]::Match($line, '^\s*')).Value
    $out.Add($indent + 'alt={safeText(selectedProperty.title) || "Property detail"}')
    "PATCHED line $($i + 1): repaired malformed alt expression" | Out-File $report -Append
    $i++
    continue
  }

  # Remove orphaned Property detail line if previous broken alt left it behind.
  if ($line -match '^\s*"Property detail"\}\s*$') {
    "REMOVED orphan line $($i + 1): $line" | Out-File $report -Append
    $i++
    continue
  }

  $out.Add($line)
  $i++
}

$content = $out -join "`r`n"

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $content, $utf8NoBom)

"" | Out-File $report -Append
"Post-check h-[56svh] section:" | Out-File $report -Append
Select-String -Path $file -Pattern 'h-\[56svh\]|onDoubleClick|activeMedia|Property detail' -Context 2,2 | Out-File $report -Append

Write-Host ""
Write-Host "detail hero JSX repair complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-detail-hero-jsx.txt"
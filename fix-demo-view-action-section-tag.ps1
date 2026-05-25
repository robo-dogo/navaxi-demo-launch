$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"
if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "fix-demo-view-action-section-tag-$stamp.txt"
$file = Join-Path $root "app\demo-view\page.tsx"

"FIX demo-view detail action section tag" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing app\demo-view\page.tsx"
}

Copy-Item $file "$file.bak-fix-action-section-tag-$stamp" -Force
"BACKUP: $file.bak-fix-action-section-tag-$stamp" | Out-File $report -Append

$lines = Get-Content -Path $file
$out = New-Object System.Collections.Generic.List[string]

$i = 0
$patched = $false

while ($i -lt $lines.Count) {
  $line = $lines[$i]

  # Target the action slab section that starts right before:
  # <div className="flex flex-nowrap items-center gap-...
  if (
    $line -match '^\s*<section\s+className=\{\`\$\{dark\s*\?' -and
    ($i + 1 -lt $lines.Count) -and
    ($lines[$i + 1] -match 'flex\s+flex-nowrap\s+items-center\s+gap')
  ) {
    $indent = ([regex]::Match($line, '^\s*')).Value

    $out.Add($indent + '<section')
    $out.Add($indent + '  className={`${dark ? "px-3 pb-5 pt-3" : "px-3 pb-5 pt-3"} ${dark ? "bg-slate-950 text-white" : "bg-white text-slate-950"}`}')
    $out.Add($indent + '>')
    "PATCHED line $($i + 1): rebuilt action section opening tag" | Out-File $report -Append
    $patched = $true

    $i++
    continue
  }

  # Fallback: if section line contains px-3 pb-5 pt-3 and is followed soon by flex-nowrap action row.
  if (
    -not $patched -and
    $line -match '^\s*<section\s+className=.*px-3 pb-5 pt-3' -and
    (($lines[($i + 1)..([Math]::Min($i + 5, $lines.Count - 1))] -join "`n") -match 'flex\s+flex-nowrap\s+items-center\s+gap')
  ) {
    $indent = ([regex]::Match($line, '^\s*')).Value

    $out.Add($indent + '<section')
    $out.Add($indent + '  className={`${dark ? "px-3 pb-5 pt-3" : "px-3 pb-5 pt-3"} ${dark ? "bg-slate-950 text-white" : "bg-white text-slate-950"}`}')
    $out.Add($indent + '>')
    "PATCHED line $($i + 1): rebuilt action section opening tag fallback" | Out-File $report -Append
    $patched = $true

    # Skip broken fragments until the action row div.
    $i++
    while ($i -lt $lines.Count -and $lines[$i] -notmatch 'flex\s+flex-nowrap\s+items-center\s+gap') {
      "  skipped fragment line $($i + 1): $($lines[$i])" | Out-File $report -Append
      $i++
    }

    continue
  }

  $out.Add($line)
  $i++
}

if (-not $patched) {
  "" | Out-File $report -Append
  "WARNING: action section pattern not found. Nearby sections around Back/action area:" | Out-File $report -Append
  Select-String -Path $file -Pattern 'navaxi-demo-detail-source-back-button|px-3 pb-5 pt-3|flex-nowrap items-center gap|label: "Like"|label: "Share"|label: "Save"' -Context 4,6 | Out-File $report -Append
  throw "Action section pattern not found. Open report and send nearby section."
}

$content = $out -join "`r`n"

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $content, $utf8NoBom)

"" | Out-File $report -Append
"Post-check action area:" | Out-File $report -Append
Select-String -Path $file -Pattern 'px-3 pb-5 pt-3|flex-nowrap items-center gap|label: "Like"|label: "Share"|label: "Save"' -Context 3,8 | Out-File $report -Append

Write-Host ""
Write-Host "Action section tag repair complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-action-section-tag.txt"
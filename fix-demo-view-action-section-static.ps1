$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"
if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "fix-demo-view-action-section-static-$stamp.txt"
$file = Join-Path $root "app\demo-view\page.tsx"

"FIX demo-view action section static tag" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing app\demo-view\page.tsx"
}

Copy-Item $file "$file.bak-fix-action-section-static-$stamp" -Force
"BACKUP: $file.bak-fix-action-section-static-$stamp" | Out-File $report -Append

$lines = Get-Content -Path $file
$out = New-Object System.Collections.Generic.List[string]

$patched = $false
$i = 0

while ($i -lt $lines.Count) {
  $line = $lines[$i]

  # Match:
  # <section
  #   className={`${dark ? "px-3 pb-5 pt-3" ...`}
  # >
  if (
    -not $patched -and
    $line -match '^\s*<section\s*$' -and
    ($i + 1 -lt $lines.Count) -and
    ($lines[$i + 1] -match 'className=.*px-3 pb-5 pt-3')
  ) {
    $indent = ([regex]::Match($line, '^\s*')).Value

    $out.Add($indent + '<section className="px-3 pb-5 pt-3 bg-white text-slate-950">')

    "PATCHED lines $($i + 1)-$($i + 3): replaced broken template section with static tag" | Out-File $report -Append

    # Skip old <section, className, and > lines.
    $i += 3
    $patched = $true
    continue
  }

  # Fallback: single-line malformed section with px-3 pb-5 pt-3.
  if (
    -not $patched -and
    $line -match '^\s*<section.*px-3 pb-5 pt-3'
  ) {
    $indent = ([regex]::Match($line, '^\s*')).Value
    $out.Add($indent + '<section className="px-3 pb-5 pt-3 bg-white text-slate-950">')

    "PATCHED line $($i + 1): replaced malformed single-line section with static tag" | Out-File $report -Append

    # Skip until after bare ">" if it follows.
    $i++
    while ($i -lt $lines.Count -and $lines[$i] -match '^\s*>\s*$') {
      "SKIPPED stray > line $($i + 1)" | Out-File $report -Append
      $i++
    }

    $patched = $true
    continue
  }

  $out.Add($line)
  $i++
}

if (-not $patched) {
  "" | Out-File $report -Append
  "WARNING: target action section not found. Nearby:" | Out-File $report -Append
  Select-String -Path $file -Pattern 'px-3 pb-5 pt-3|flex-nowrap items-center gap-2|label: "Like"|label: "Share"|label: "Save"' -Context 5,8 | Out-File $report -Append
  throw "Target action section not found. Send report nearby section."
}

$content = $out -join "`r`n"

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $content, $utf8NoBom)

"" | Out-File $report -Append
"Post-check:" | Out-File $report -Append
Select-String -Path $file -Pattern 'px-3 pb-5 pt-3|flex-nowrap items-center gap-2|label: "Like"|label: "Share"|label: "Save"' -Context 3,8 | Out-File $report -Append

Write-Host ""
Write-Host "Action section static repair complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-action-section-static.txt"
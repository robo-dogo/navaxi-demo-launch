$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "hide-demo-workspace-nav-on-demo-view-$stamp.txt"
$file = Join-Path $root "components\DemoWorkspaceNav.tsx"

"HIDE DemoWorkspaceNav on /demo-view only" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing components\DemoWorkspaceNav.tsx"
}

Copy-Item $file "$file.bak-hide-on-demo-view-$stamp" -Force
"BACKUP: $file.bak-hide-on-demo-view-$stamp" | Out-File $report -Append

$content = Get-Content -Raw -Path $file
$original = $content

$insertBlock = @'
  if (pathname === "/demo-view" || pathname?.startsWith("/demo-view/")) {
    return <DemoEventTracker />;
  }

'@

if ($content -notmatch 'pathname === "/demo-view"') {
  $anchor = '  if (pathname === "/demo-fullscreen") {
    return <DemoEventTracker mode="fullscreen" />;
  }

'

  if ($content.Contains($anchor)) {
    $content = $content.Replace($anchor, $anchor + $insertBlock)
    "PATCHED: DemoWorkspaceNav now returns only DemoEventTracker on /demo-view." | Out-File $report -Append
  } else {
    throw "Could not find demo-fullscreen return block in DemoWorkspaceNav.tsx"
  }
} else {
  "SKIPPED: /demo-view hide logic already present." | Out-File $report -Append
}

if ($content -ne $original) {
  $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllText($file, $content, $utf8NoBom)
}

"" | Out-File $report -Append
"Post-check:" | Out-File $report -Append
Select-String -Path $file -Pattern 'demo-fullscreen|demo-view|navaxi-demo-nav-safe|Demo Nav|DemoEventTracker' -Context 2,4 |
  Out-File $report -Append

Write-Host ""
Write-Host "DemoWorkspaceNav /demo-view hide patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-hide-demo-nav.txt"
$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "inspect-demo-nav-blocker-$stamp.txt"

"INSPECT DEMO NAV BLOCKER" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Root: $root" | Out-File $report -Append
"" | Out-File $report -Append

function Section {
  param([string]$Title)
  "" | Out-File $report -Append
  ("=" * 100) | Out-File $report -Append
  $Title | Out-File $report -Append
  ("=" * 100) | Out-File $report -Append
}

function Search-All {
  param(
    [string]$Title,
    [string]$Pattern
  )

  Section $Title

  Get-ChildItem -Path $root -Recurse -Include *.tsx,*.ts,*.jsx,*.js,*.css |
    Where-Object {
      $_.FullName -notmatch "\\node_modules\\" -and
      $_.FullName -notmatch "\\.next\\" -and
      $_.FullName -notmatch "\\debug-output\\"
    } |
    Select-String -Pattern $Pattern -Context 5,10 |
    ForEach-Object {
      "FILE: $($_.Path)" | Out-File $report -Append
      "LINE: $($_.LineNumber)" | Out-File $report -Append
      $_.ToString() | Out-File $report -Append
      "" | Out-File $report -Append
    }
}

Search-All "A. Source of navaxi-demo-nav-safe" "navaxi-demo-nav-safe"
Search-All "B. Source of DemoWorkspaceNav" "DemoWorkspaceNav"
Search-All "C. Source of Demo Nav text" "Demo Nav"
Search-All "D. Shell/fullscreen links inside demo nav" "shellpage|fullscreen|demo-fullscreen|/shellpage|/demo-fullscreen"
Search-All "E. Fixed/high-z overlays on demo-view" "fixed|z-\[9998\]|z-\[9999\]|z-\[120\]|pointer-events|shellpage-chatbot-screen"
Search-All "F. Current layout demo mounts" "DemoView|ExistingPromptbarDemoMount|PropertyBack|BasicDetail|ReturnMemory|TopView|LocalPromptbar|FiveSlot|HtmlStyle"

Section "RECOMMENDED PATCH DECISION"
"Likely fix if confirmed:" | Out-File $report -Append
"1. Remove or hide <DemoWorkspaceNav /> from /demo-view for demo deployment." | Out-File $report -Append
"2. Keep real navbar view switch, promptbar/search, grid/basic/detail flow." | Out-File $report -Append
"3. Do not preserve Demo Nav in customer demo browsing journey." | Out-File $report -Append
"4. If needed later, move Demo Nav to /demo-admin-hub only." | Out-File $report -Append

Write-Host ""
Write-Host "Inspection complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Open report:"
Write-Host "notepad `"$report`""
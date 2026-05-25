$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$outDir = Join-Path $root "debug-output\final-shell-lock"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$out = Join-Path $outDir "final-shell-lock-inspect-$stamp.txt"

function Read-TextFileCompat {
  param([string]$Path)

  if (!(Test-Path -LiteralPath $Path)) {
    return ""
  }

  return (Get-Content -LiteralPath $Path) -join "`n"
}

function Write-Section {
  param([string]$Text)

  "" | Out-File $out -Append
  $Text | Out-File $out -Append
}

function Write-Matches {
  param(
    [string]$Path,
    [string]$Term,
    [int]$Before = 3,
    [int]$After = 6
  )

  "" | Out-File $out -Append
  "--- TERM: $Term ---" | Out-File $out -Append

  if (!(Test-Path -LiteralPath $Path)) {
    "MISSING FILE: $Path" | Out-File $out -Append
    return
  }

  Select-String -LiteralPath $Path -SimpleMatch $Term -Context $Before,$After |
    Out-String |
    Out-File $out -Append
}

"=== FINAL SHELL LOCK INSPECTION ===" | Out-File $out
"Date: $(Get-Date)" | Out-File $out -Append
"Root: $root" | Out-File $out -Append
"" | Out-File $out -Append

$importantFiles = @(
  "app\app\page.tsx",
  "app\page.tsx",
  "app\layout.tsx",
  "components\PublicAIShell.tsx",
  "components\Navbar.tsx",
  "components\Footer.tsx",
  "components\AppShell.tsx",
  "components\BusinessDimensionDock.tsx",
  "components\BusinessDimensionNav.tsx",
  "components\BottomBusinessDock.tsx",
  "components\FloatingBusinessDock.tsx",
  "app\admin\page.tsx",
  "app\contact\page.tsx",
  "app\saved\page.tsx",
  "app\list-property\page.tsx",
  "app\property\[id]\page.tsx"
)

"=== FILE EXISTENCE CHECK ===" | Out-File $out -Append

foreach ($relative in $importantFiles) {
  $path = Join-Path $root $relative

  if (Test-Path -LiteralPath $path) {
    "FOUND: $relative" | Out-File $out -Append
  } else {
    "MISSING: $relative" | Out-File $out -Append
  }
}

"" | Out-File $out -Append
"=== ALL PAGE FILES WITH PUBLIC AI / SHELL / DOCK REFERENCES ===" | Out-File $out -Append

$pageFiles = Get-ChildItem -LiteralPath (Join-Path $root "app") -Recurse -Filter "page.tsx" -ErrorAction SilentlyContinue

foreach ($file in $pageFiles) {
  $raw = Read-TextFileCompat $file.FullName

  if (
    $raw -match "PublicAIShell" -or
    $raw -match "Business" -or
    $raw -match "Dock" -or
    $raw -match "Navbar" -or
    $raw -match "compactLabel" -or
    $raw -match "prompt" -or
    $raw -match "listingJourney"
  ) {
    "" | Out-File $out -Append
    "--------------------------------------------------" | Out-File $out -Append
    "PAGE: $($file.FullName.Replace($root + '\',''))" | Out-File $out -Append
    "--------------------------------------------------" | Out-File $out -Append

    Write-Matches $file.FullName "PublicAIShell" 4 8
    Write-Matches $file.FullName "compactLabel" 3 5
    Write-Matches $file.FullName "listingJourney" 3 7
    Write-Matches $file.FullName "<main" 2 5
    Write-Matches $file.FullName "business" 3 6
    Write-Matches $file.FullName "Business" 3 6
    Write-Matches $file.FullName "Dock" 3 6
    Write-Matches $file.FullName "fixed" 3 6
    Write-Matches $file.FullName "bottom" 3 6
    Write-Matches $file.FullName "top" 3 6
  }
}

"" | Out-File $out -Append
"=== COMPONENT INSPECTION ===" | Out-File $out -Append

$componentFiles = @(
  "components\PublicAIShell.tsx",
  "components\Navbar.tsx",
  "components\Footer.tsx",
  "components\AppShell.tsx",
  "components\BusinessDimensionDock.tsx",
  "components\BusinessDimensionNav.tsx",
  "components\BottomBusinessDock.tsx",
  "components\FloatingBusinessDock.tsx"
)

$terms = @(
  "fixed",
  "bottom",
  "top",
  "left",
  "right",
  "z-",
  "h-",
  "max-h",
  "min-h",
  "rounded",
  "PublicAIShell",
  "business",
  "Business",
  "Dock",
  "icon",
  "Icon",
  "compactLabel",
  "defaultOpen",
  "listingJourney",
  "activeShellPanel",
  "overflow",
  "isOpen"
)

foreach ($relative in $componentFiles) {
  $path = Join-Path $root $relative

  "" | Out-File $out -Append
  "==================================================" | Out-File $out -Append
  "COMPONENT: $relative" | Out-File $out -Append
  "==================================================" | Out-File $out -Append

  if (!(Test-Path -LiteralPath $path)) {
    "MISSING" | Out-File $out -Append
    continue
  }

  $lines = Get-Content -LiteralPath $path
  "LINE COUNT: $($lines.Count)" | Out-File $out -Append
  "" | Out-File $out -Append

  foreach ($term in $terms) {
    Write-Matches $path $term 3 5
  }

  "" | Out-File $out -Append
  "=== FIRST 320 LINES ===" | Out-File $out -Append

  for ($i = 0; $i -lt 320 -and $i -lt $lines.Count; $i++) {
    "{0,5}: {1}" -f ($i + 1), $lines[$i] | Out-File $out -Append
  }
}

"" | Out-File $out -Append
"=== APP PAGE SOURCE OF TRUTH FULL FILE ===" | Out-File $out -Append

$appCandidates = @(
  (Join-Path $root "app\app\page.tsx"),
  (Join-Path $root "app\page.tsx")
)

foreach ($candidate in $appCandidates) {
  if (Test-Path -LiteralPath $candidate) {
    "" | Out-File $out -Append
    "SOURCE CANDIDATE: $candidate" | Out-File $out -Append

    $lines = Get-Content -LiteralPath $candidate

    for ($i = 0; $i -lt $lines.Count; $i++) {
      "{0,5}: {1}" -f ($i + 1), $lines[$i] | Out-File $out -Append
    }
  }
}

"" | Out-File $out -Append
"=== LIST PROPERTY CHECK ONLY - NO PATCHING ===" | Out-File $out -Append

$listPage = Join-Path $root "app\list-property\page.tsx"

if (Test-Path -LiteralPath $listPage) {
  Write-Matches $listPage "PublicAIShell" 5 10
  Write-Matches $listPage "MobileListingJourneyTab" 5 10
  Write-Matches $listPage "listingJourney" 5 10
  Write-Matches $listPage "<main" 3 8
}

"" | Out-File $out -Append
"=== END INSPECTION ===" | Out-File $out -Append

Write-Host ""
Write-Host "Done. Upload this file:"
Write-Host $out
Write-Host ""

notepad $out
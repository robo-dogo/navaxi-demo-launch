$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "demo-rescue-inspection-$stamp.txt"

"DEMO RESCUE SPRINT - INSPECTION REPORT" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Root: $root" | Out-File $report -Append
"" | Out-File $report -Append

function Write-Section {
  param([string]$Title)
  "" | Out-File $report -Append
  ("=" * 100) | Out-File $report -Append
  $Title | Out-File $report -Append
  ("=" * 100) | Out-File $report -Append
}

function Test-Route {
  param(
    [string]$RouteName,
    [string[]]$PossiblePaths
  )

  $exists = $false

  foreach ($path in $PossiblePaths) {
    $full = Join-Path $root $path
    if (Test-Path $full) {
      "FOUND ROUTE: $RouteName -> $path" | Out-File $report -Append
      $exists = $true
    }
  }

  if (-not $exists) {
    "MISSING ROUTE: $RouteName" | Out-File $report -Append
    "Checked:" | Out-File $report -Append
    $PossiblePaths | ForEach-Object { "  - $_" | Out-File $report -Append }
  }
}

function Search-Term {
  param(
    [string]$Label,
    [string[]]$Patterns
  )

  Write-Section $Label

  $files = Get-ChildItem -Path $root -Recurse -Include *.tsx,*.ts,*.jsx,*.js |
    Where-Object {
      $_.FullName -notmatch "\\node_modules\\" -and
      $_.FullName -notmatch "\\.next\\" -and
      $_.FullName -notmatch "\\debug-output\\"
    }

  foreach ($pattern in $Patterns) {
    "" | Out-File $report -Append
    "SEARCH PATTERN: $pattern" | Out-File $report -Append
    "-" * 80 | Out-File $report -Append

    $matches = $files | Select-String -Pattern $pattern -SimpleMatch -Context 5,7

    if ($matches) {
      $matches | ForEach-Object {
        "FILE: $($_.Path)" | Out-File $report -Append
        "LINE: $($_.LineNumber)" | Out-File $report -Append
        $_.ToString() | Out-File $report -Append
        "" | Out-File $report -Append
      }
    } else {
      "NO MATCHES" | Out-File $report -Append
    }
  }
}

Write-Section "ROUTE EXISTENCE CHECK"

Test-Route "/build-project" @(
  "app\build-project\page.tsx",
  "app\(site)\build-project\page.tsx",
  "app\(frontend)\build-project\page.tsx"
)

Test-Route "/support" @(
  "app\support\page.tsx",
  "app\(site)\support\page.tsx",
  "app\(frontend)\support\page.tsx"
)

Test-Route "/create-account" @(
  "app\create-account\page.tsx",
  "app\(site)\create-account\page.tsx",
  "app\(frontend)\create-account\page.tsx"
)

Test-Route "/demo-accounts" @(
  "app\demo-accounts\page.tsx",
  "app\(site)\demo-accounts\page.tsx",
  "app\(frontend)\demo-accounts\page.tsx"
)

Test-Route "/demo-listing" @(
  "app\demo-listing\page.tsx",
  "app\(site)\demo-listing\page.tsx",
  "app\(frontend)\demo-listing\page.tsx"
)

Test-Route "/list-property" @(
  "app\list-property\page.tsx",
  "app\(site)\list-property\page.tsx",
  "app\(frontend)\list-property\page.tsx"
)

Test-Route "/shellpage" @(
  "app\shellpage\page.tsx"
)

Test-Route "/demo-fullscreen" @(
  "app\demo-fullscreen\page.tsx"
)

Search-Term "CHATBOT / SHELL OPEN HANDLERS" @(
  "setIsOpen(true)",
  "setIsOpen(false)",
  "setChatOpen(true)",
  "setChatbotOpen(true)",
  "setIsChatOpen(true)",
  "setIsShellOpen(true)",
  "openChat",
  "openChatbot",
  "chatbot",
  "Chatbot",
  "AI assistant",
  "orb",
  "Orb"
)

Search-Term "PROMPT BAR / SEARCH HANDLERS" @(
  "prompt",
  "Prompt",
  "search",
  "Search",
  "onSubmit",
  "handleSubmit",
  "handlePrompt",
  "setSearch",
  "searchQuery",
  "query"
)

Search-Term "FULLSCREEN LINKS / ROUTES" @(
  "/demo-fullscreen",
  "demo-fullscreen",
  "Fullscreen",
  "full screen",
  "Full Screen",
  "fullscreen"
)

Search-Term "BUILD PROJECT / SUPPORT LINKS" @(
  "/build-project",
  "build-project",
  "Build Project",
  "/support",
  "support",
  "Support"
)

Search-Term "CONSULTANT / ACCOUNT / WORKSPACE TERMS" @(
  "Consultant",
  "Senior Consultant",
  "HumanAgent",
  "workspace",
  "Workspace",
  "create account",
  "Create Account",
  "demo-accounts",
  "demo-vault"
)

Search-Term "LISTING EDIT / SAVE TERMS" @(
  "edit listing",
  "Edit Listing",
  "updateListing",
  "saveListing",
  "Save Listing",
  "Save to Demo Vault",
  "demoListings",
  "centralListings",
  "localStorage"
)

Write-Section "SUMMARY"
"Inspection complete." | Out-File $report -Append
"Report path:" | Out-File $report -Append
$report | Out-File $report -Append

Write-Host ""
Write-Host "Demo rescue inspection complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Send me this report file or paste the SUMMARY plus the relevant sections."
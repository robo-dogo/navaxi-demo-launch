$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"
if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "demo-deployment-readiness-audit-$stamp.txt"

"DEMO DEPLOYMENT READINESS AUDIT" | Out-File $report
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

function CheckRoute {
  param([string]$Route, [string]$Path)

  $full = Join-Path $root $Path
  if (Test-Path $full) {
    "PASS route exists: $Route -> $Path" | Out-File $report -Append
  } else {
    "FAIL missing route: $Route -> $Path" | Out-File $report -Append
  }
}

function SearchPublicPages {
  param(
    [string]$Title,
    [string[]]$Terms
  )

  Section $Title

  $paths = @(
    "app\page.tsx",
    "app\create-account\page.tsx",
    "app\demo-accounts\page.tsx",
    "app\consultant-workspace\page.tsx",
    "app\demo-edit-listing\page.tsx",
    "app\demo-listing\page.tsx",
    "app\demo-vault\page.tsx",
    "app\build-project\page.tsx",
    "app\support\page.tsx",
    "app\demo-readiness\page.tsx",
    "components\ExistingPromptbarDemoMount.tsx",
    "components\PublicAIShell.tsx",
    "data\demoMode.ts"
  )

  foreach ($term in $Terms) {
    "" | Out-File $report -Append
    "TERM: $term" | Out-File $report -Append
    "-" * 80 | Out-File $report -Append

    $found = $false

    foreach ($relative in $paths) {
      $full = Join-Path $root $relative
      if (!(Test-Path $full)) { continue }

      $matches = Select-String -Path $full -Pattern $term -SimpleMatch -Context 2,3

      if ($matches) {
        $found = $true
        $matches | ForEach-Object {
          "FILE: $relative" | Out-File $report -Append
          "LINE: $($_.LineNumber)" | Out-File $report -Append
          $_.ToString() | Out-File $report -Append
          "" | Out-File $report -Append
        }
      }
    }

    if (-not $found) {
      "NO MATCHES" | Out-File $report -Append
    }
  }
}

Section "ROUTE CHECK"

CheckRoute "/" "app\page.tsx"
CheckRoute "/create-account" "app\create-account\page.tsx"
CheckRoute "/demo-accounts" "app\demo-accounts\page.tsx"
CheckRoute "/consultant-workspace" "app\consultant-workspace\page.tsx"
CheckRoute "/demo-edit-listing" "app\demo-edit-listing\page.tsx"
CheckRoute "/demo-listing" "app\demo-listing\page.tsx"
CheckRoute "/demo-vault" "app\demo-vault\page.tsx"
CheckRoute "/build-project" "app\build-project\page.tsx"
CheckRoute "/support" "app\support\page.tsx"
CheckRoute "/demo-readiness" "app\demo-readiness\page.tsx"

SearchPublicPages "DANGEROUS / HIDDEN DEMO LINKS" @(
  "/shellpage",
  "/demo-fullscreen",
  "Shellpage",
  "Fullscreen Workspace",
  "Full Screen",
  "fullscreen"
)

SearchPublicPages "CHATBOT / ORB / SCREEN CHECK" @(
  "chatbotEnabled: true",
  "chatbotEnabled: false",
  "canShowChatbotScreen",
  "setIsOpen(true)",
  "setIsChatOpen(true)",
  "DemoSearchDock",
  "navaxi-demo-search-dock-active"
)

SearchPublicPages "OLD UI LEFTOVER CHECK" @(
  "Choose City",
  "Minimize"
)

SearchPublicPages "DEMO SPINE LINK CHECK" @(
  "/create-account",
  "/consultant-workspace",
  "/demo-listing",
  "/demo-edit-listing",
  "/demo-vault",
  "/build-project",
  "/support"
)

Section "IMPORTANT DEMO STORAGE NOTE"
"Current demo may still rely heavily on browser localStorage unless Supabase/shared storage is already wired in your current files." | Out-File $report -Append
"localStorage means data is per browser/device. For 10-12 people across devices, shared common space needs backend/shared storage." | Out-File $report -Append
"For immediate demo, use one controlled demo machine/browser or verify deployed shared storage before inviting many users at once." | Out-File $report -Append

Section "SUMMARY"
"Audit complete." | Out-File $report -Append
"Next run npm run build and save output." | Out-File $report -Append

Write-Host ""
Write-Host "Demo deployment readiness audit complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Now run build check:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-$stamp.txt"
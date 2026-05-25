$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"
if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "consultant-workspace-flow-inspection-$stamp.txt"

"CONSULTANT WORKSPACE + EDIT LISTING INSPECTION" | Out-File $report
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

function Test-PathReport {
  param([string]$Label, [string]$Path)
  $full = Join-Path $root $Path
  if (Test-Path $full) {
    "FOUND: $Label -> $Path" | Out-File $report -Append
  } else {
    "MISSING: $Label -> $Path" | Out-File $report -Append
  }
}

function Search-Terms {
  param(
    [string]$Title,
    [string[]]$Terms
  )

  Write-Section $Title

  $files = Get-ChildItem -Path $root -Recurse -Include *.tsx,*.ts,*.jsx,*.js |
    Where-Object {
      $_.FullName -notmatch "\\node_modules\\" -and
      $_.FullName -notmatch "\\.next\\" -and
      $_.FullName -notmatch "\\debug-output\\"
    }

  foreach ($term in $Terms) {
    "" | Out-File $report -Append
    "TERM: $term" | Out-File $report -Append
    "-" * 80 | Out-File $report -Append

    $matches = $files | Select-String -SimpleMatch -Pattern $term -Context 4,8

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

Write-Section "ROUTE CHECK"

Test-PathReport "/demo-accounts" "app\demo-accounts\page.tsx"
Test-PathReport "/demo-listing" "app\demo-listing\page.tsx"
Test-PathReport "/demo-vault" "app\demo-vault\page.tsx"
Test-PathReport "/demo-admin" "app\demo-admin\page.tsx"
Test-PathReport "/consultant-workspace" "app\consultant-workspace\page.tsx"
Test-PathReport "/demo-edit-listing" "app\demo-edit-listing\page.tsx"

Search-Terms "STORAGE KEYS + LISTING SAVE FLOW" @(
  "localStorage",
  "stayfinder",
  "demoListings",
  "centralListings",
  "Save to Demo Vault",
  "Create Another Listing",
  "Copy Demo Share Text",
  "demo vault",
  "Demo Vault",
  "listing_vault",
  "shared listings",
  "Shared Listings",
  "loadDemoListings",
  "saveDemoListings"
)

Search-Terms "EDIT LISTING / UPDATE TERMS" @(
  "Edit Listing",
  "edit listing",
  "editListing",
  "updateListing",
  "Update Listing",
  "Save Changes",
  "listingId",
  "selectedListing"
)

Search-Terms "ACCOUNT / CONSULTANT WORKSPACE TERMS" @(
  "Consultant",
  "Senior Consultant",
  "HumanAgent",
  "workspace",
  "Workspace",
  "role",
  "demo-accounts",
  "Create Account",
  "Property Consultant"
)

Write-Section "SUMMARY"
"Inspection complete." | Out-File $report -Append
"Report path:" | Out-File $report -Append
$report | Out-File $report -Append

Write-Host ""
Write-Host "Consultant workspace inspection complete."
Write-Host "Report saved to:"
Write-Host $report
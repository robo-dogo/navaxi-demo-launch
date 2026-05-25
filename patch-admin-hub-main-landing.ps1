$ErrorActionPreference = "Stop"

$root = Get-Location

$adminFile = Join-Path $root "app\demo-admin\page.tsx"
$adminListingsDir = Join-Path $root "app\demo-admin-listings"
$adminListingsFile = Join-Path $adminListingsDir "page.tsx"
$adminHubFile = Join-Path $root "app\demo-admin-hub\page.tsx"
$navFile = Join-Path $root "components\DemoWorkspaceNav.tsx"

if (-not (Test-Path $adminFile)) {
  throw "Missing file: $adminFile"
}

if (-not (Test-Path $adminHubFile)) {
  throw "Missing file: $adminHubFile"
}

New-Item -ItemType Directory -Force -Path $adminListingsDir | Out-Null

# 1. Preserve current /demo-admin as /demo-admin-listings if not already created.
if (-not (Test-Path $adminListingsFile)) {
  Copy-Item $adminFile $adminListingsFile
  Write-Host "Copied current /demo-admin listing desk to app\demo-admin-listings\page.tsx"
} else {
  Write-Host "app\demo-admin-listings\page.tsx already exists. Preserved."
}

# 2. Backup and replace /demo-admin with Admin Hub component re-export.
$adminBackup = "$adminFile.before-admin-hub-main-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $adminFile $adminBackup

@'
export { default } from "../demo-admin-hub/page";
'@ | Set-Content -Path $adminFile -Encoding UTF8

Write-Host "Replaced /demo-admin with Admin Hub landing."
Write-Host "Backup:"
Write-Host $adminBackup

# 3. Update Admin Hub card links so Listing Desk points to /demo-admin-listings, not /demo-admin.
$hubBackup = "$adminHubFile.main-admin-link-update-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $adminHubFile $hubBackup

$hub = Get-Content $adminHubFile -Raw

$hub = $hub.Replace(
  'href: "/demo-admin",',
  'href: "/demo-admin-listings",'
)

# But Back to Admin buttons inside the hub should not point to listings.
# Restore any accidental "Back to Admin" link if the full replacement touched it.
$hub = $hub.Replace(
  'href="/demo-admin-listings"',
  'href="/demo-admin"'
)

# Now specifically set Listing Desk href using local context.
$hub = $hub.Replace(
@'
    title: "Listing Desk",
    label: "Inventory",
    href: "/demo-admin",
'@,
@'
    title: "Listing Desk",
    label: "Inventory",
    href: "/demo-admin-listings",
'@
)

Set-Content -Path $adminHubFile -Value $hub -Encoding UTF8

Write-Host "Updated Admin Hub Listing Desk link."
Write-Host "Backup:"
Write-Host $hubBackup

# 4. Update Demo Nav: /demo-admin is Admin Home, /demo-admin-listings is Listing Desk.
if (Test-Path $navFile) {
  $navBackup = "$navFile.admin-main-landing-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
  Copy-Item $navFile $navBackup

  $nav = Get-Content $navFile -Raw

  # Remove old /demo-admin-hub nav entry if present to reduce confusion.
  $nav = $nav.Replace('  { href: "/demo-admin-hub", label: "Admin Hub" },' + "`r`n", "")

  # Rename Demo Admin to Admin Home.
  $nav = $nav.Replace(
    '  { href: "/demo-admin", label: "Demo Admin" },',
    '  { href: "/demo-admin", label: "Admin Home" },'
  )

  # Add Listing Desk if not present.
  if (-not $nav.Contains('href: "/demo-admin-listings"')) {
    $nav = $nav.Replace(
      '  { href: "/demo-admin", label: "Admin Home" },',
@'
  { href: "/demo-admin", label: "Admin Home" },
  { href: "/demo-admin-listings", label: "Listing Desk" },
'@
    )
  }

  Set-Content -Path $navFile -Value $nav -Encoding UTF8

  Write-Host "Updated DemoWorkspaceNav."
  Write-Host "Backup:"
  Write-Host $navBackup
} else {
  Write-Host "DemoWorkspaceNav missing. Skipped nav update."
}

# 5. Patch links inside copied listing desk so its own admin/home references go to /demo-admin.
$listingsText = Get-Content $adminListingsFile -Raw

if ($listingsText -notlike '*href="/demo-admin"*') {
  # No-op. This page may already have nav via DemoWorkspaceNav.
  Write-Host "Listing Desk has no direct /demo-admin link to patch."
}

Set-Content -Path $adminListingsFile -Value $listingsText -Encoding UTF8

Write-Host ""
Write-Host "Admin landing patch complete."
Write-Host "Routes:"
Write-Host "/demo-admin          -> Admin Home / Control Room Hub"
Write-Host "/demo-admin-listings -> Listing Desk"
Write-Host "/demo-admin-hub      -> Hub backup/direct route"
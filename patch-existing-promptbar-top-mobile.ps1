$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"
if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "existing-promptbar-top-mobile-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-promptbar-top-mobile-$stamp" -Force
    Log "BACKUP: $Path.bak-promptbar-top-mobile-$stamp"
  }
}

"EXISTING PROMPTBAR TOP MOBILE/TABLET PATCH" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$mountPath = Join-Path $root "components\ExistingPromptbarDemoMount.tsx"
$globalsPath = Join-Path $root "app\globals.css"

if (!(Test-Path $mountPath)) {
  throw "Missing components\ExistingPromptbarDemoMount.tsx. Run the existing promptbar demo mode patch first."
}

if (!(Test-Path $globalsPath)) {
  throw "Missing app\globals.css"
}

# -------------------------------------------------------------------
# 1. Wrap the existing PublicAIShell promptbar mount with a scope class.
# This does not create a new search bar.
# -------------------------------------------------------------------

Backup-File $mountPath
$mount = Get-Content -Raw -Path $mountPath

if ($mount -notmatch "navaxi-existing-promptbar-demo-mount") {
  $old = @'
  return (
    <PublicAIShell
      placeholder="Search listings: 2BHK in Sakchi, rent under 20000, land in Mango..."
    />
  );
'@

  $new = @'
  return (
    <div className="navaxi-existing-promptbar-demo-mount">
      <PublicAIShell
        placeholder="Search listings: 2BHK in Sakchi, rent under 20000, land in Mango..."
      />
    </div>
  );
'@

  if ($mount.Contains($old)) {
    $mount = $mount.Replace($old, $new)
    Set-Content -Path $mountPath -Value $mount -Encoding UTF8
    Log "PATCHED: ExistingPromptbarDemoMount now has scope wrapper"
  } else {
    Log "WARNING: Exact PublicAIShell return block not matched. Applying safer regex wrapper."

    $mount = [regex]::Replace(
      $mount,
      '(?s)return\s*\(\s*(<PublicAIShell\s+.*?/>)\s*\);',
      "return (`r`n    <div className=`"navaxi-existing-promptbar-demo-mount`">`r`n      `$1`r`n    </div>`r`n  );",
      1
    )

    Set-Content -Path $mountPath -Value $mount -Encoding UTF8
    Log "PATCHED: ExistingPromptbarDemoMount wrapper applied by regex"
  }
} else {
  Log "SKIPPED: ExistingPromptbarDemoMount already has scope wrapper"
}

# -------------------------------------------------------------------
# 2. Add CSS override:
# Mobile/tablet only, move existing fixed promptbar to top under navbar.
# Uses :has(form) so we target the prompt/composer fixed container,
# not other possible fixed elements.
# -------------------------------------------------------------------

Backup-File $globalsPath
$globals = Get-Content -Raw -Path $globalsPath

$cssBlock = @'

/* =========================================================
   Navaxi Existing Promptbar Demo Position
   Mobile/tablet: keep old promptbar, but place it at top,
   snug under navbar like shellpage composer.
   No body padding. No scroll changes. No navbar changes.
   ========================================================= */
@media (max-width: 1024px) {
  .navaxi-existing-promptbar-demo-mount :where(.fixed):has(form) {
    top: 54px !important;
    bottom: auto !important;
    margin-top: 0 !important;
    margin-bottom: 0 !important;
  }
}

@media (max-width: 640px) {
  .navaxi-existing-promptbar-demo-mount :where(.fixed):has(form) {
    top: 54px !important;
    bottom: auto !important;
    padding-left: 0.75rem !important;
    padding-right: 0.75rem !important;
  }
}
'@

if ($globals -notmatch "Navaxi Existing Promptbar Demo Position") {
  Add-Content -Path $globalsPath -Value $cssBlock -Encoding UTF8
  Log "PATCHED: app\globals.css added top-position override for existing promptbar"
} else {
  Log "SKIPPED: app\globals.css already has existing promptbar demo position block"
}

Log ""
Log "SUMMARY"
Log "Existing promptbar reused."
Log "Mobile/tablet fixed promptbar moved to top: 54px."
Log "No new search bar created."
Log "No body padding or scroll change added."
Log "Navbar and shellpage were not patched."

Write-Host ""
Write-Host "Existing promptbar mobile/tablet top-position patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Next: run npm run dev and test mobile/tablet."
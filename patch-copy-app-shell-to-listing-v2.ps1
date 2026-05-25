$ErrorActionPreference = "Stop"

$root = Get-Location
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupDir = Join-Path $outDir "backup-copy-app-shell-to-listing-v2-$stamp"
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null

$homeFile = Join-Path $root "app\page.tsx"
$listFile = Join-Path $root "app\list-property\page.tsx"
$shellFile = Join-Path $root "components\PublicAIShell.tsx"
$journeyFile = Join-Path $root "components\journey\MobileListingJourneyTab.tsx"
$buildOut = Join-Path $outDir "copy-app-shell-to-listing-v2-build-$stamp.txt"
$reportOut = Join-Path $outDir "copy-app-shell-to-listing-v2-report-$stamp.txt"

Copy-Item -LiteralPath $homeFile -Destination (Join-Path $backupDir "app-page.tsx")
Copy-Item -LiteralPath $listFile -Destination (Join-Path $backupDir "list-property-page.tsx")
Copy-Item -LiteralPath $shellFile -Destination (Join-Path $backupDir "PublicAIShell.tsx")

if (Test-Path $journeyFile) {
  Copy-Item -LiteralPath $journeyFile -Destination (Join-Path $backupDir "MobileListingJourneyTab.tsx")
}

function Log {
  param([string]$Text)
  Add-Content -Path $reportOut -Value $Text
  Write-Host $Text
}

Log "Patch: copy app/page shell behavior to listing shell"
Log "Time: $(Get-Date)"
Log "Backup: $backupDir"
Log ""

# ------------------------------------------------------------
# 1) Undo my bad PublicAIShell geometry patch if backup exists.
#    Restore only PublicAIShell, not the listing page.
# ------------------------------------------------------------
$badPatchBackups = Get-ChildItem -LiteralPath $outDir -Directory |
  Where-Object { $_.Name -like "backup-shell-standardization-v1-*" } |
  Sort-Object LastWriteTime -Descending

if ($badPatchBackups.Count -gt 0) {
  $restoreCandidate = Join-Path $badPatchBackups[0].FullName "PublicAIShell.tsx"

  if (Test-Path $restoreCandidate) {
    Copy-Item -LiteralPath $restoreCandidate -Destination $shellFile -Force
    Log "Restored PublicAIShell from previous v1 backup:"
    Log $restoreCandidate
    Log ""
  } else {
    Log "Previous v1 backup folder found, but PublicAIShell.tsx was missing. Continuing with current file."
    Log ""
  }
} else {
  Log "No previous v1 backup found. Continuing with current PublicAIShell."
  Log ""
}

$home = Get-Content -LiteralPath $homeFile -Raw
$shell = Get-Content -LiteralPath $shellFile -Raw
$list = Get-Content -LiteralPath $listFile -Raw

if (-not $home.Contains("AI ACTIVATED")) {
  throw "Cannot find AI ACTIVATED in app/page.tsx. This means the app page shell target was not detected."
}

# ------------------------------------------------------------
# 2) Extract the real working app-page shell classes.
#    This is the 'copy shell from app page' step.
# ------------------------------------------------------------
$anchorIndex = $home.IndexOf("AI ACTIVATED")
$beforeAnchor = $home.Substring(0, $anchorIndex)

$sectionMatches = [regex]::Matches($beforeAnchor, '<section className="([^"]*fixed[^"]*)"')
if ($sectionMatches.Count -eq 0) {
  throw "Could not extract fixed shell <section> class from app/page.tsx."
}
$appOuterSectionClass = $sectionMatches[$sectionMatches.Count - 1].Groups[1].Value

$frameMatches = [regex]::Matches($beforeAnchor, '<div className="([^"]*bg-slate-950[^"]*text-white[^"]*)"')
if ($frameMatches.Count -eq 0) {
  throw "Could not extract AI frame class from app/page.tsx."
}
$appFrameClass = $frameMatches[$frameMatches.Count - 1].Groups[1].Value

Log "Copied from app/page.tsx:"
Log "Outer shell section class:"
Log $appOuterSectionClass
Log ""
Log "AI frame class:"
Log $appFrameClass
Log ""

# ------------------------------------------------------------
# 3) Apply app-page shell classes to PublicAIShell.
# ------------------------------------------------------------
$shell = [regex]::Replace(
  $shell,
  '<section className="[^"]*fixed inset-x-0[^"]*">',
  '<section className="' + $appOuterSectionClass + '">',
  1
)

$shell = [regex]::Replace(
  $shell,
  '<div className="[^"]*bg-slate-950[^"]*text-white[^"]*">',
  '<div className="' + $appFrameClass + '">',
  1
)

# ------------------------------------------------------------
# 4) Listing Form should be the active shell tab in all views.
#    Remove duplicate mobile-only effect if present, keep one all-view effect.
# ------------------------------------------------------------
$allViewEffectPattern = '(?s)\s*// Listing journey tab.*?useEffect\(\(\) => \{\s*if \(!hasListingJourney\) return;\s*setIsOpen\(true\);\s*setActiveShellPanel\("listing"\);\s*\}, \[hasListingJourney\]\);\s*'
$allViewEffect = @'

  // Listing Form tab is the listing-page shell payload in every viewport.
  useEffect(() => {
    if (!hasListingJourney) return;

    setIsOpen(true);
    setActiveShellPanel("listing");
  }, [hasListingJourney]);

'@

if ([regex]::IsMatch($shell, $allViewEffectPattern)) {
  $shell = [regex]::Replace($shell, $allViewEffectPattern, $allViewEffect, 1)
} else {
  $insertAfter = 'const hasListingJourney = Boolean(listingJourney);'
  if (-not $shell.Contains($insertAfter)) {
    throw "Could not find hasListingJourney anchor in PublicAIShell."
  }
  $shell = $shell.Replace($insertAfter, $insertAfter + $allViewEffect)
}

$mobileOnlyEffectPattern = '(?s)\s*// Mobile/tablet listing journey tab auto-open\.\s*useEffect\(\(\) => \{\s*if \(!hasListingJourney\) return;\s*const mediaQuery = window\.matchMedia\("\(max-width: 1023px\)"\);\s*if \(mediaQuery\.matches\) \{\s*setIsOpen\(true\);\s*setActiveShellPanel\("listing"\);\s*\}\s*\}, \[hasListingJourney\]\);\s*'
$shell = [regex]::Replace($shell, $mobileOnlyEffectPattern, "`r`n", 1)

# ------------------------------------------------------------
# 5) Fix listing-intent submit behavior.
#    A listing prompt must keep the Listing Form tab open.
# ------------------------------------------------------------
$submitOld = @'
    if (!isListingIntent(cleanQuery)) {
      router.push(`/?q=${encodeURIComponent(cleanQuery)}#properties`);
    } else {
      setIsOpen(false);
    }
'@

$submitNew = @'
    if (!isListingIntent(cleanQuery)) {
      router.push(`/?q=${encodeURIComponent(cleanQuery)}#properties`);
    } else if (hasListingJourney) {
      setIsOpen(true);
      setActiveShellPanel("listing");
    } else {
      setIsOpen(false);
    }
'@

if ($shell.Contains($submitOld)) {
  $shell = $shell.Replace($submitOld, $submitNew)
} else {
  Log "Submit block already changed or not found. Skipping submit behavior replacement."
}

# ------------------------------------------------------------
# 6) Payload gravity fix:
#    form content scrolls inside the shell; it cannot resize/move the chatbot.
# ------------------------------------------------------------
$shell = [regex]::Replace(
  $shell,
  '<div className="flex [^"]*flex-1[^"]*overflow-y-auto[^"]*">',
  '<div className="flex min-h-0 flex-1 overflow-hidden px-2 py-3 md:px-4 md:py-4">',
  1
)

$listingPanelOld = @'
<div className="listing-form-shell-panel h-full min-h-0 w-full overflow-hidden rounded-[1.35rem] bg-white/5 p-1.5 ring-1 ring-white/10 md:p-2">
                    {listingJourney}
                  </div>
'@

$listingPanelNew = @'
<div className="listing-form-shell-panel h-full min-h-0 w-full overflow-hidden rounded-[1.35rem] bg-white/5 p-1.5 ring-1 ring-white/10 md:p-2">
                    <div className="h-full min-h-0 w-full overflow-y-auto overscroll-contain">
                      {listingJourney}
                    </div>
                  </div>
'@

if ($shell.Contains($listingPanelOld)) {
  $shell = $shell.Replace($listingPanelOld, $listingPanelNew)
} elseif ($shell.Contains('{listingJourney}')) {
  Log "Listing panel exact block not found. Found listingJourney, but leaving wrapper unchanged to avoid JSX damage."
} else {
  throw "Could not find listingJourney in PublicAIShell."
}

Set-Content -LiteralPath $shellFile -Value $shell -Encoding UTF8

# ------------------------------------------------------------
# 7) Keep /list-property as shell-only page.
#    No background carousel/canvas visible.
# ------------------------------------------------------------
$list = [regex]::Replace(
  $list,
  '<main[^>]*className="[^"]*hidden[^"]*"[^>]*>',
  '<main aria-hidden="true" className="hidden">',
  1
)

Set-Content -LiteralPath $listFile -Value $list -Encoding UTF8

# ------------------------------------------------------------
# 8) Build check.
# ------------------------------------------------------------
npm run build *> $buildOut
$buildCode = $LASTEXITCODE

Log ""
Log "Build output:"
Log $buildOut

if ($buildCode -ne 0) {
  Log "Build failed. Send the build output file."
  exit $buildCode
}

Log "Build green. App shell behavior copied to PublicAIShell, and /list-property remains Listing Form tab only."
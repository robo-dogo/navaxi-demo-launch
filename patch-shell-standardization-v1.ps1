$ErrorActionPreference = "Stop"

$root = Get-Location
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupDir = Join-Path $outDir "backup-shell-standardization-v1-$stamp"
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null

$shellFile = Join-Path $root "components\PublicAIShell.tsx"
$listFile = Join-Path $root "app\list-property\page.tsx"
$buildOut = Join-Path $outDir "shell-standardization-v1-build-$stamp.txt"

Copy-Item -LiteralPath $shellFile -Destination (Join-Path $backupDir "PublicAIShell.tsx")
Copy-Item -LiteralPath $listFile -Destination (Join-Path $backupDir "list-property-page.tsx")

Write-Host "Backup saved to:"
Write-Host $backupDir
Write-Host ""

$shell = Get-Content -LiteralPath $shellFile -Raw

# 1) Keep Listing Form tab as all-view shell payload. Remove duplicate mobile-only auto-open logic.
$shell = $shell.Replace(
  "// Listing journey tab auto-open shell-locked.",
  "// Listing journey tab is the shell payload in every viewport."
)

$mobileEffectPattern = '(?s)\s*// Mobile/tablet listing journey tab auto-open\.\s*useEffect\(\(\) => \{\s*if \(!hasListingJourney\) return;\s*const mediaQuery = window\.matchMedia\("\(max-width: 1023px\)"\);\s*if \(mediaQuery\.matches\) \{\s*setIsOpen\(true\);\s*setActiveShellPanel\("listing"\);\s*\}\s*\}, \[hasListingJourney\]\);\s*'

$nextShell = [regex]::Replace($shell, $mobileEffectPattern, "`r`n", 1)

if ($nextShell -eq $shell) {
  Write-Host "Note: duplicate mobile auto-open block was not found or already removed."
} else {
  $shell = $nextShell
}

# 2) Fix listing prompt behavior: submitting listing intent should keep Listing Form open, not close shell.
$oldSubmitBlock = @'
    if (!isListingIntent(cleanQuery)) {
      router.push(`/?q=${encodeURIComponent(cleanQuery)}#properties`);
    } else {
      setIsOpen(false);
    }
'@

$newSubmitBlock = @'
    if (!isListingIntent(cleanQuery)) {
      router.push(`/?q=${encodeURIComponent(cleanQuery)}#properties`);
    } else if (hasListingJourney) {
      setIsOpen(true);
      setActiveShellPanel("listing");
    } else {
      setIsOpen(false);
    }
'@

if (-not $shell.Contains($oldSubmitBlock)) {
  throw "Could not find PublicAIShell submit behavior block. Stop before patching."
}

$shell = $shell.Replace($oldSubmitBlock, $newSubmitBlock)

# 3) Standardize opened AI shell geometry across pages.
$oldShellFrame = @'
<div className="relative flex w-full max-w-full max-h-[calc(100svh-11.25rem)] flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white md:min-h-[calc(100svh-17rem)] md:max-h-[calc(100svh-12rem)] lg:min-h-[calc(100svh-8.25rem)] lg:max-h-[calc(100svh-8.25rem)]">
'@

$newShellFrame = @'
<div className="relative flex h-[calc(100svh-7.5rem)] max-h-[calc(100svh-7.5rem)] w-full max-w-full flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white md:h-[calc(100svh-8rem)] md:max-h-[calc(100svh-8rem)] lg:h-[calc(100svh-8.25rem)] lg:max-h-[calc(100svh-8.25rem)]">
'@

if (-not $shell.Contains($oldShellFrame)) {
  throw "Could not find PublicAIShell frame class. Stop before patching."
}

$shell = $shell.Replace($oldShellFrame, $newShellFrame)

# 4) Stop inner content from forcing the shell to jump differently per page.
$oldInnerScroll = @'
<div className="flex min-h-[calc(100svh-18rem)] flex-1 overflow-y-auto px-2 py-4 md:min-h-[calc(100svh-20rem)] md:px-4">
'@

$newInnerScroll = @'
<div className="flex min-h-0 flex-1 overflow-y-auto px-2 py-3 md:px-4 md:py-4">
'@

if (-not $shell.Contains($oldInnerScroll)) {
  throw "Could not find PublicAIShell inner scroll class. Stop before patching."
}

$shell = $shell.Replace($oldInnerScroll, $newInnerScroll)

Set-Content -LiteralPath $shellFile -Value $shell -Encoding UTF8

$list = Get-Content -LiteralPath $listFile -Raw

# 5) Keep old listing canvas hard-hidden in every viewport.
$oldListMain = @'
<main className="hidden fixed inset-x-0 bottom-[3.35rem] top-[9.15rem] overflow-hidden bg-[#f8fafc] px-2 text-slate-950 dark:bg-slate-950 dark:text-white sm:px-3 sm:top-[9.45rem] md:bottom-[3.45rem] md:px-4 md:top-[9.75rem] lg:static lg:min-h-screen lg:overflow-visible lg:px-6 lg:pb-44 lg:pt-24">
'@

$newListMain = @'
<main aria-hidden="true" className="hidden">
'@

if (-not $list.Contains($oldListMain)) {
  throw "Could not find old hidden listing canvas main tag. Stop before patching."
}

$list = $list.Replace($oldListMain, $newListMain)

Set-Content -LiteralPath $listFile -Value $list -Encoding UTF8

npm run build *> $buildOut
$buildCode = $LASTEXITCODE

Write-Host ""
Write-Host "Build output saved to:"
Write-Host $buildOut
Write-Host ""

if ($buildCode -ne 0) {
  Write-Host "Build failed. Send me the build output file."
  exit $buildCode
}

Write-Host "Shell standardization v1 complete. Build green."
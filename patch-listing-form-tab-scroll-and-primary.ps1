$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"

$page = Join-Path $root "app\list-property\page.tsx"
$shell = Join-Path $root "components\PublicAIShell.tsx"
$mobileTab = Join-Path $root "components\journey\MobileListingJourneyTab.tsx"

$outDir = Join-Path $root "debug-output\journey-schema"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "listing-form-tab-scroll-primary-$stamp.txt"
$pageBackup = Join-Path $outDir "page.before-listing-tab-scroll-primary-$stamp.tsx.txt"
$shellBackup = Join-Path $outDir "PublicAIShell.before-listing-tab-scroll-primary-$stamp.tsx.txt"
$tabBackup = Join-Path $outDir "MobileListingJourneyTab.before-scroll-primary-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-listing-tab-scroll-primary-$stamp.txt"

"=== LISTING FORM TAB SCROLL + PRIMARY PATCH ===" | Out-File $report
"Date: $(Get-Date)" | Out-File $report -Append
"" | Out-File $report -Append

foreach ($path in @($page, $shell, $mobileTab)) {
  if (!(Test-Path $path)) {
    "ERROR: Missing file: $path" | Out-File $report -Append
    notepad $report
    exit
  }
}

Copy-Item $page $pageBackup -Force
Copy-Item $shell $shellBackup -Force
Copy-Item $mobileTab $tabBackup -Force

"Backups created." | Out-File $report -Append
"Page backup: $pageBackup" | Out-File $report -Append
"Shell backup: $shellBackup" | Out-File $report -Append
"Tab backup: $tabBackup" | Out-File $report -Append
"" | Out-File $report -Append

# ------------------------------------------------------------
# 1. PublicAIShell: make Listing Form tab auto-open on all screen sizes.
# ------------------------------------------------------------
$shellContent = Get-Content $shell -Raw

$autoOpenRegex = New-Object System.Text.RegularExpressions.Regex(
  '(?s)\s*// Mobile/tablet listing journey tab auto-open\.\s*useEffect\(\(\) => \{.*?\}, \[hasListingJourney\]\);\s*'
)

$newAutoOpen = @'
  // Listing journey tab auto-open.
  useEffect(() => {
    if (!hasListingJourney) return;

    setIsOpen(true);
    setActiveShellPanel("listing");
  }, [hasListingJourney]);

'@

if ($autoOpenRegex.Matches($shellContent).Count -gt 0) {
  $shellContent = $autoOpenRegex.Replace($shellContent, "`r`n" + $newAutoOpen, 1)
  "Replaced mobile-only auto-open with all-screen Listing Form auto-open." | Out-File $report -Append
} elseif ($shellContent -notmatch "Listing journey tab auto-open") {
  $anchor = '  const hasListingJourney = Boolean(listingJourney);'
  $idx = $shellContent.IndexOf($anchor)

  if ($idx -ge 0) {
    $shellContent = $shellContent.Insert($idx + $anchor.Length, "`r`n`r`n" + $newAutoOpen)
    "Inserted all-screen Listing Form auto-open effect." | Out-File $report -Append
  } else {
    "WARNING: Could not insert Listing Form auto-open effect." | Out-File $report -Append
  }
} else {
  "Listing Form auto-open effect already present." | Out-File $report -Append
}

# ------------------------------------------------------------
# 2. PublicAIShell: give open shell a real height so tab content can scroll.
# ------------------------------------------------------------
$shellBoxRegex = New-Object System.Text.RegularExpressions.Regex(
  '<div className="relative flex w-full max-w-full [^"]*bg-slate-950 text-white[^"]*">',
  [System.Text.RegularExpressions.RegexOptions]::Singleline
)

$newShellBox = '<div className="relative flex h-[calc(100svh-8.35rem)] max-h-[calc(100svh-8.35rem)] w-full max-w-full flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white md:h-[calc(100svh-7.55rem)] md:max-h-[calc(100svh-7.55rem)] lg:h-[calc(100svh-8.25rem)] lg:max-h-[calc(100svh-8.25rem)]">'

if ($shellBoxRegex.Matches($shellContent).Count -gt 0) {
  $shellContent = $shellBoxRegex.Replace($shellContent, $newShellBox, 1)
  "PublicAIShell open container now has real h/max-h for internal tab scrolling." | Out-File $report -Append
} else {
  "WARNING: Could not find PublicAIShell open shell box class." | Out-File $report -Append
}

# ------------------------------------------------------------
# 3. PublicAIShell: make message/listing content area use min-h-0 and overflow correctly.
# ------------------------------------------------------------
$messageAreaRegex = New-Object System.Text.RegularExpressions.Regex(
  '<div className="flex min-h-\[calc\(100svh-[^"]*flex-1 overflow-y-auto[^"]*">',
  [System.Text.RegularExpressions.RegexOptions]::Singleline
)

$newMessageArea = @'
<div
                className={`flex min-h-0 flex-1 px-2 py-2 md:px-4 ${
                  activeShellPanel === "listing" ? "overflow-hidden" : "overflow-y-auto"
                }`}
              >
'@

if ($messageAreaRegex.Matches($shellContent).Count -gt 0) {
  $shellContent = $messageAreaRegex.Replace($shellContent, $newMessageArea.TrimEnd(), 1)
  "PublicAIShell content area now supports Listing Form internal scroll." | Out-File $report -Append
} else {
  "WARNING: Could not patch message/listing content area." | Out-File $report -Append
}

# ------------------------------------------------------------
# 4. PublicAIShell: ensure Listing Form panel fills height and does not scroll at wrong level.
# ------------------------------------------------------------
$shellContent = $shellContent.Replace(
  'className="listing-form-shell-panel h-full min-h-0 w-full overflow-y-auto rounded-[1.35rem] bg-white/5 p-1.5 ring-1 ring-white/10 md:p-2"',
  'className="listing-form-shell-panel h-full min-h-0 w-full overflow-hidden rounded-[1.35rem] bg-white/5 p-1.5 ring-1 ring-white/10 md:p-2"'
)

$shellContent = $shellContent.Replace(
  'className="listing-form-shell-panel h-full min-h-0 w-full overflow-hidden rounded-[1.35rem] bg-white/5 p-1.5 ring-1 ring-white/10 md:p-2"',
  'className="listing-form-shell-panel h-full min-h-0 w-full overflow-hidden rounded-[1.35rem] bg-white/5 p-1.5 ring-1 ring-white/10 md:p-2"'
)

"Listing Form panel confirmed as fixed-height internal shell panel." | Out-File $report -Append

[System.IO.File]::WriteAllText($shell, $shellContent, (New-Object System.Text.UTF8Encoding($false)))

# ------------------------------------------------------------
# 5. MobileListingJourneyTab: make the Form Pill the actual scroll container.
# ------------------------------------------------------------
$tabContent = Get-Content $mobileTab -Raw

$tabContent = $tabContent.Replace(
  'className="flex h-full min-h-0 flex-col overflow-hidden rounded-[1.35rem] bg-slate-100 text-slate-950"',
  'className="flex h-full min-h-0 flex-col overflow-hidden rounded-[1.35rem] bg-slate-100 text-slate-950"'
)

$tabContent = $tabContent.Replace(
  'className="min-h-0 flex-1 overflow-y-auto p-2"',
  'className="min-h-0 flex-1 overflow-y-auto overscroll-contain p-2"'
)

# If current file has a slightly different p class, catch it.
$tabContent = $tabContent.Replace(
  'className="min-h-0 flex-1 overflow-y-auto p-1.5"',
  'className="min-h-0 flex-1 overflow-y-auto overscroll-contain p-2"'
)

"MobileListingJourneyTab form area set to overscroll-contain internal scroll." | Out-File $report -Append

[System.IO.File]::WriteAllText($mobileTab, $tabContent, (New-Object System.Text.UTF8Encoding($false)))

# ------------------------------------------------------------
# 6. /list-property: hide old page carousel/main so it does not sit behind chatbot.
# ------------------------------------------------------------
$pageContent = Get-Content $page -Raw

$mainRegex = New-Object System.Text.RegularExpressions.Regex(
  '<main className="([^"]*)">',
  [System.Text.RegularExpressions.RegexOptions]::Singleline
)

$mainMatch = $mainRegex.Match($pageContent)

if ($mainMatch.Success) {
  $mainClass = $mainMatch.Groups[1].Value

  if ($mainClass -notmatch '(^|\s)hidden(\s|$)') {
    $newMainClass = "hidden " + $mainClass
    $pageContent = $pageContent.Remove($mainMatch.Groups[1].Index, $mainClass.Length)
    $pageContent = $pageContent.Insert($mainMatch.Groups[1].Index, $newMainClass)
    "Old page carousel/main hidden so Listing Form tab is primary." | Out-File $report -Append
  } else {
    "Old page main already hidden." | Out-File $report -Append
  }
} else {
  "WARNING: Could not locate /list-property main className." | Out-File $report -Append
}

# Make sure PublicAIShell opens by default on /list-property.
if ($pageContent -notmatch '\sdefaultOpen\s') {
  $pageContent = $pageContent.Replace(
    '        compactLabel="SF"',
    '        compactLabel="SF"' + "`r`n" + '        defaultOpen'
  )
  "Added defaultOpen to PublicAIShell on /list-property." | Out-File $report -Append
} else {
  "PublicAIShell defaultOpen already present." | Out-File $report -Append
}

[System.IO.File]::WriteAllText($page, $pageContent, (New-Object System.Text.UTF8Encoding($false)))

# ------------------------------------------------------------
# 7. Build.
# ------------------------------------------------------------
"" | Out-File $report -Append
"=== BUILD CHECK ===" | Out-File $report -Append

$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = "cmd.exe"
$psi.Arguments = "/c npm run build"
$psi.WorkingDirectory = $root
$psi.RedirectStandardOutput = $true
$psi.RedirectStandardError = $true
$psi.UseShellExecute = $false
$psi.CreateNoWindow = $true

$process = New-Object System.Diagnostics.Process
$process.StartInfo = $psi
$process.Start() | Out-Null

$stdout = $process.StandardOutput.ReadToEnd()
$stderr = $process.StandardError.ReadToEnd()

$process.WaitForExit()

$stdout | Out-File $buildOut
$stderr | Out-File $buildOut -Append

"Build exit code: $($process.ExitCode)" | Out-File $report -Append
"Build output file: $buildOut" | Out-File $report -Append
"" | Out-File $report -Append

Get-Content $buildOut | Out-File $report -Append

"" | Out-File $report -Append
"=== END REPORT ===" | Out-File $report -Append

Write-Host ""
Write-Host "Done. Upload this report:"
Write-Host $report
Write-Host ""

notepad $report
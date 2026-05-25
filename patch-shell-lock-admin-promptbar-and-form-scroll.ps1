$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"

$page = Join-Path $root "app\list-property\page.tsx"
$shell = Join-Path $root "components\PublicAIShell.tsx"
$tab = Join-Path $root "components\journey\MobileListingJourneyTab.tsx"
$admin = Join-Path $root "app\admin\page.tsx"

$outDir = Join-Path $root "debug-output\journey-schema"
$shellFrameDir = Join-Path $root "debug-output\shell-frame"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "shell-lock-admin-promptbar-form-scroll-$stamp.txt"
$buildOut = Join-Path $outDir "build-after-shell-lock-admin-promptbar-form-scroll-$stamp.txt"

$pageBackup = Join-Path $outDir "page.before-shell-lock-admin-form-scroll-$stamp.tsx.txt"
$shellBackup = Join-Path $outDir "PublicAIShell.before-shell-lock-admin-form-scroll-$stamp.tsx.txt"
$tabBackup = Join-Path $outDir "MobileListingJourneyTab.before-shell-lock-admin-form-scroll-$stamp.tsx.txt"
$adminBackup = Join-Path $outDir "admin-page.before-promptbar-fix-$stamp.tsx.txt"

"=== SHELL LOCK + ADMIN PROMPTBAR + FORM SCROLL PATCH ===" | Out-File $report
"Date: $(Get-Date)" | Out-File $report -Append
"" | Out-File $report -Append

foreach ($required in @($page, $shell, $tab)) {
  if (!(Test-Path $required)) {
    "ERROR: Missing required file: $required" | Out-File $report -Append
    notepad $report
    exit
  }
}

Copy-Item $page $pageBackup -Force
Copy-Item $shell $shellBackup -Force
Copy-Item $tab $tabBackup -Force

if (Test-Path $admin) {
  Copy-Item $admin $adminBackup -Force
}

"Backups created." | Out-File $report -Append
"Page backup: $pageBackup" | Out-File $report -Append
"Shell backup: $shellBackup" | Out-File $report -Append
"Tab backup: $tabBackup" | Out-File $report -Append
if (Test-Path $admin) {
  "Admin backup: $adminBackup" | Out-File $report -Append
}
"" | Out-File $report -Append

# ------------------------------------------------------------
# 1. Restore PublicAIShell geometry from before risky shell-size edits.
# ------------------------------------------------------------
$restoreCandidates = @()

if (Test-Path $outDir) {
  $restoreCandidates += Get-ChildItem $outDir -Filter "PublicAIShell.before-listing-tab-scroll-primary-*.tsx.txt" -ErrorAction SilentlyContinue
}

if (Test-Path $shellFrameDir) {
  $restoreCandidates += Get-ChildItem $shellFrameDir -Filter "PublicAIShell.before-listing-form-tab-*.tsx.txt" -ErrorAction SilentlyContinue
}

$restoreShell = $restoreCandidates |
  Sort-Object LastWriteTime -Descending |
  Select-Object -First 1

if ($null -ne $restoreShell) {
  Copy-Item $restoreShell.FullName $shell -Force
  "PublicAIShell restored to pre-risk shell geometry from:" | Out-File $report -Append
  $restoreShell.FullName | Out-File $report -Append
} else {
  "WARNING: No preferred PublicAIShell restore backup found. Will patch current shell without geometry edits." | Out-File $report -Append
}

$shellContent = Get-Content $shell -Raw

# ------------------------------------------------------------
# 2. Ensure PublicAIShell supports Listing Form tab without geometry edits.
# ------------------------------------------------------------
if ($shellContent -notmatch "listingJourney\?: ReactNode") {
  $shellContent = $shellContent.Replace(
    '  compactLabel?: string;' + "`r`n" + '};',
    '  compactLabel?: string;' + "`r`n" +
    '  listingJourney?: ReactNode;' + "`r`n" +
    '  listingJourneyLabel?: string;' + "`r`n" +
    '};'
  )
  "Re-added listingJourney props." | Out-File $report -Append
}

if ($shellContent -notmatch 'listingJourneyLabel = "Listing Form"') {
  $shellContent = $shellContent.Replace(
    '  compactLabel = "AI",' + "`r`n" + '}: PublicAIShellProps) {',
    '  compactLabel = "AI",' + "`r`n" +
    '  listingJourney,' + "`r`n" +
    '  listingJourneyLabel = "Listing Form",' + "`r`n" +
    '}: PublicAIShellProps) {'
  )
  "Re-added listingJourney destructuring." | Out-File $report -Append
}

if ($shellContent -notmatch "activeShellPanel") {
  $shellContent = $shellContent.Replace(
    '  const [activeThreadId, setActiveThreadId] = useState("");',
    '  const [activeThreadId, setActiveThreadId] = useState("");' + "`r`n" +
    '  const [activeShellPanel, setActiveShellPanel] = useState<"listing" | "chat">("chat");'
  )
  "Re-added activeShellPanel state." | Out-File $report -Append
}

if ($shellContent -notmatch "const hasListingJourney = Boolean\(listingJourney\)") {
  $shellContent = $shellContent.Replace(
    '  const activeThread = threads.find((thread) => thread.id === activeThreadId) || threads[0];',
    '  const activeThread = threads.find((thread) => thread.id === activeThreadId) || threads[0];' + "`r`n" +
    '  const hasListingJourney = Boolean(listingJourney);'
  )
  "Re-added hasListingJourney const." | Out-File $report -Append
}

if ($shellContent -notmatch "Listing journey tab auto-open shell-locked") {
  $autoOpen = [string]::Join("`r`n", @(
    '',
    '  // Listing journey tab auto-open shell-locked.',
    '  useEffect(() => {',
    '    if (!hasListingJourney) return;',
    '',
    '    setIsOpen(true);',
    '    setActiveShellPanel("listing");',
    '  }, [hasListingJourney]);',
    ''
  ))

  $anchor = '  const hasListingJourney = Boolean(listingJourney);'
  $idx = $shellContent.IndexOf($anchor)

  if ($idx -ge 0) {
    $shellContent = $shellContent.Insert($idx + $anchor.Length, $autoOpen)
    "Added shell-locked Listing Form auto-open effect." | Out-File $report -Append
  }
}

if ($shellContent -notmatch "listing-form-shell-tab") {
  $tabRow = '              <div className="flex w-full max-w-full items-center gap-2 overflow-x-auto border-b border-white/10 px-2 py-3 md:px-4">'

  $tabRowReplacement = [string]::Join("`r`n", @(
    '              <div className="flex w-full max-w-full items-center gap-2 overflow-x-auto border-b border-white/10 px-2 py-3 md:px-4">',
    '                {hasListingJourney && (',
    '                  <button',
    '                    type="button"',
    '                    onClick={() => {',
    '                      setIsOpen(true);',
    '                      setActiveShellPanel("listing");',
    '                    }}',
    '                    className={`listing-form-shell-tab shrink-0 rounded-full px-3 py-1.5 text-xs font-black transition ${',
    '                      activeShellPanel === "listing"',
    '                        ? "bg-emerald-300 text-slate-950"',
    '                        : "bg-white/10 text-white/80 hover:bg-white/20 hover:text-white"',
    '                    }`}',
    '                  >',
    '                    {listingJourneyLabel}',
    '                  </button>',
    '                )}'
  ))

  if ($shellContent.Contains($tabRow)) {
    $shellContent = $shellContent.Replace($tabRow, $tabRowReplacement)
    "Re-added Listing Form tab button." | Out-File $report -Append
  } else {
    "WARNING: Could not find shell tab row for Listing Form button." | Out-File $report -Append
  }
}

if ($shellContent -notmatch "listing-form-shell-panel") {
  $messageConditional = '                {activeThread?.messages.length ? ('

  $messageReplacement = [string]::Join("`r`n", @(
    '                {activeShellPanel === "listing" && listingJourney ? (',
    '                  <div className="listing-form-shell-panel h-full min-h-0 w-full overflow-hidden rounded-[1.35rem] bg-white/5 p-1.5 ring-1 ring-white/10 md:p-2">',
    '                    {listingJourney}',
    '                  </div>',
    '                ) : activeThread?.messages.length ? ('
  ))

  if ($shellContent.Contains($messageConditional)) {
    $shellContent = $shellContent.Replace($messageConditional, $messageReplacement)
    "Re-added Listing Form shell panel." | Out-File $report -Append
  } else {
    "WARNING: Could not find message conditional for Listing Form panel." | Out-File $report -Append
  }
}

$panelRegex = New-Object System.Text.RegularExpressions.Regex(
  'className="listing-form-shell-panel[^"]*"',
  [System.Text.RegularExpressions.RegexOptions]::Singleline
)

$panelMatch = $panelRegex.Match($shellContent)

if ($panelMatch.Success) {
  $panelClass = $panelMatch.Value
  $fixedPanelClass = $panelClass.Replace("overflow-y-auto", "overflow-hidden")

  if ($fixedPanelClass -notmatch "overflow-hidden") {
    $fixedPanelClass = $fixedPanelClass.Replace("w-full", "w-full overflow-hidden")
  }

  if ($fixedPanelClass -notmatch "min-h-0") {
    $fixedPanelClass = $fixedPanelClass.Replace("h-full", "h-full min-h-0")
  }

  $shellContent = $shellContent.Remove($panelMatch.Index, $panelClass.Length)
  $shellContent = $shellContent.Insert($panelMatch.Index, $fixedPanelClass)

  "Listing Form panel set to overflow-hidden/min-h-0 without changing shell geometry." | Out-File $report -Append
}

[System.IO.File]::WriteAllText($shell, $shellContent, (New-Object System.Text.UTF8Encoding($false)))

# ------------------------------------------------------------
# 3. Fix MobileListingJourneyTab scroll discipline.
# ------------------------------------------------------------
$tabContent = Get-Content $tab -Raw

$tabContent = [regex]::Replace(
  $tabContent,
  'className="flex h-full min-h-0 flex-col[^"]*bg-slate-950 text-white"',
  'className="flex h-full min-h-0 flex-col overflow-hidden rounded-[1.15rem] bg-slate-950 text-white"',
  1
)

$tabContent = [regex]::Replace(
  $tabContent,
  'className="shrink-0[^"]*border-b border-white/10 bg-slate-950 p-[^"]*"',
  'className="shrink-0 overflow-hidden border-b border-white/10 bg-slate-950 p-1.5"',
  1
)

$tabContent = [regex]::Replace(
  $tabContent,
  'className="mt-1\.5 overflow-x-auto[^"]*"',
  'className="mt-1.5 overflow-x-auto overflow-y-hidden pb-0.5"',
  1
)

$tabContent = [regex]::Replace(
  $tabContent,
  'className="min-h-0 flex-1[^"]*p-1\.5"',
  'className="min-h-0 flex-1 overflow-y-auto overscroll-contain p-1.5"',
  1
)

$tabContent = $tabContent.Replace("overflow-y-auto overflow-y-auto", "overflow-y-auto")
$tabContent = $tabContent.Replace("overscroll-contain overscroll-contain", "overscroll-contain")
$tabContent = $tabContent.Replace("overflow-hidden overflow-hidden", "overflow-hidden")

[System.IO.File]::WriteAllText($tab, $tabContent, (New-Object System.Text.UTF8Encoding($false)))

"MobileListingJourneyTab scroll fixed: Form Pill body only." | Out-File $report -Append

# ------------------------------------------------------------
# 4. Ensure /list-property passes the Listing Form component.
# ------------------------------------------------------------
$pageContent = Get-Content $page -Raw

if ($pageContent -notmatch 'MobileListingJourneyTab') {
  $pageContent = $pageContent.Replace(
    'import PublicAIShell from "@/components/PublicAIShell";',
    'import PublicAIShell from "@/components/PublicAIShell";' + "`r`n" +
    'import MobileListingJourneyTab from "@/components/journey/MobileListingJourneyTab";'
  )
  "Added MobileListingJourneyTab import." | Out-File $report -Append
}

if ($pageContent -notmatch 'listingJourney=\{<MobileListingJourneyTab />\}') {
  $pageContent = $pageContent.Replace(
    '        compactLabel="SF"',
    '        compactLabel="SF"' + "`r`n" +
    '        listingJourney={<MobileListingJourneyTab />}' + "`r`n" +
    '        listingJourneyLabel="Listing Form"'
  )
  "Added listingJourney props to /list-property PublicAIShell." | Out-File $report -Append
}

[System.IO.File]::WriteAllText($page, $pageContent, (New-Object System.Text.UTF8Encoding($false)))

# ------------------------------------------------------------
# 5. Fix admin page missing promptbar.
# ------------------------------------------------------------
if (Test-Path $admin) {
  $adminContent = Get-Content $admin -Raw

  if ($adminContent -notmatch 'PublicAIShell') {
    if ($adminContent -match '"use client";') {
      $adminContent = $adminContent.Replace(
        '"use client";',
        '"use client";' + "`r`n`r`n" + 'import PublicAIShell from "@/components/PublicAIShell";'
      )
    } else {
      $adminContent = 'import PublicAIShell from "@/components/PublicAIShell";' + "`r`n" + $adminContent
    }

    $mainIndex = $adminContent.IndexOf("<main")

    if ($mainIndex -ge 0) {
      $shellInsertLines = @(
        '<PublicAIShell',
        '        placeholder="Ask for admin help, listing intelligence, modules, leads, or master-control guidance..."',
        '        compactLabel="ADM"',
        '      />',
        '',
        '      '
      )

      $shellInsert = [string]::Join("`r`n", $shellInsertLines)
      $adminContent = $adminContent.Insert($mainIndex, $shellInsert)

      "Added PublicAIShell promptbar to admin page." | Out-File $report -Append
    } else {
      "WARNING: Could not find <main> in admin page; PublicAIShell import added only." | Out-File $report -Append
    }
  } else {
    "Admin page already references PublicAIShell." | Out-File $report -Append
  }

  [System.IO.File]::WriteAllText($admin, $adminContent, (New-Object System.Text.UTF8Encoding($false)))
} else {
  "WARNING: app\admin\page.tsx not found. Admin promptbar not patched." | Out-File $report -Append
}

# ------------------------------------------------------------
# 6. Build check.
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
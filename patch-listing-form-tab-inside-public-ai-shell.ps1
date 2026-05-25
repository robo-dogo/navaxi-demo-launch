$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$page = Join-Path $root "app\list-property\page.tsx"
$shell = Join-Path $root "components\PublicAIShell.tsx"
$outDir = Join-Path $root "debug-output\shell-frame"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "listing-form-tab-inside-public-ai-shell-$stamp.txt"
$pageBackup = Join-Path $outDir "page.before-listing-form-tab-$stamp.tsx.txt"
$shellBackup = Join-Path $outDir "PublicAIShell.before-listing-form-tab-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-listing-form-tab-$stamp.txt"

"=== LISTING FORM TAB INSIDE PUBLIC AI SHELL PATCH ===" | Out-File $report
"Date: $(Get-Date)" | Out-File $report -Append
"Page: $page" | Out-File $report -Append
"Shell: $shell" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $page)) {
  "ERROR: app\list-property\page.tsx not found." | Out-File $report -Append
  notepad $report
  exit
}

if (!(Test-Path $shell)) {
  "ERROR: components\PublicAIShell.tsx not found." | Out-File $report -Append
  notepad $report
  exit
}

Copy-Item $page $pageBackup -Force
Copy-Item $shell $shellBackup -Force

"Backups created." | Out-File $report -Append
"Page backup: $pageBackup" | Out-File $report -Append
"Shell backup: $shellBackup" | Out-File $report -Append
"" | Out-File $report -Append

# ------------------------------------------------------------
# PART 1: Patch PublicAIShell to support a Listing Form tab.
# ------------------------------------------------------------
$shellContent = Get-Content $shell -Raw

# 1A. Add props.
if ($shellContent -notmatch "listingJourney\?: ReactNode") {
  $shellContent = $shellContent.Replace(
    '  compactLabel?: string;' + "`r`n" + '};',
    '  compactLabel?: string;' + "`r`n" +
    '  listingJourney?: ReactNode;' + "`r`n" +
    '  listingJourneyLabel?: string;' + "`r`n" +
    '};'
  )
  "Added listingJourney props to PublicAIShellProps." | Out-File $report -Append
} else {
  "PublicAIShellProps already has listingJourney." | Out-File $report -Append
}

# 1B. Add destructured props.
if ($shellContent -notmatch "listingJourneyLabel = `"Listing Form`"") {
  $shellContent = $shellContent.Replace(
    '  compactLabel = "AI",' + "`r`n" + '}: PublicAIShellProps) {',
    '  compactLabel = "AI",' + "`r`n" +
    '  listingJourney,' + "`r`n" +
    '  listingJourneyLabel = "Listing Form",' + "`r`n" +
    '}: PublicAIShellProps) {'
  )
  "Added listingJourney destructuring." | Out-File $report -Append
} else {
  "listingJourney destructuring already exists." | Out-File $report -Append
}

# 1C. Add active panel state.
if ($shellContent -notmatch "activeShellPanel") {
  $shellContent = $shellContent.Replace(
    '  const [activeThreadId, setActiveThreadId] = useState("");',
    '  const [activeThreadId, setActiveThreadId] = useState("");' + "`r`n" +
    '  const [activeShellPanel, setActiveShellPanel] = useState<"listing" | "chat">("chat");'
  )
  "Added activeShellPanel state." | Out-File $report -Append
} else {
  "activeShellPanel state already exists." | Out-File $report -Append
}

# 1D. Add hasListingJourney const + mobile auto-open effect.
if ($shellContent -notmatch "const hasListingJourney = Boolean\(listingJourney\)") {
  $shellContent = $shellContent.Replace(
    '  const activeThread = threads.find((thread) => thread.id === activeThreadId) || threads[0];',
    '  const activeThread = threads.find((thread) => thread.id === activeThreadId) || threads[0];' + "`r`n" +
    '  const hasListingJourney = Boolean(listingJourney);'
  )
  "Added hasListingJourney const." | Out-File $report -Append
} else {
  "hasListingJourney const already exists." | Out-File $report -Append
}

if ($shellContent -notmatch "PublicAIShell mobile listing journey auto-open") {
  $effectBlock = @'
  // PublicAIShell mobile listing journey auto-open.
  useEffect(() => {
    if (!hasListingJourney) return;

    const mediaQuery = window.matchMedia("(max-width: 1023px)");

    if (mediaQuery.matches) {
      setIsOpen(true);
      setActiveShellPanel("listing");
    }
  }, [hasListingJourney]);

'@

  $insertAfter = '  const hasListingJourney = Boolean(listingJourney);'
  $idx = $shellContent.IndexOf($insertAfter)

  if ($idx -ge 0) {
    $idxEnd = $idx + $insertAfter.Length
    $shellContent = $shellContent.Insert($idxEnd, "`r`n`r`n" + $effectBlock)
    "Added mobile auto-open Listing Form effect." | Out-File $report -Append
  } else {
    "WARNING: Could not insert mobile auto-open effect." | Out-File $report -Append
  }
} else {
  "Mobile auto-open effect already exists." | Out-File $report -Append
}

# 1E. Ensure chat actions switch back to chat panel.
$shellContent = $shellContent.Replace(
  '    setIsOpen(true);' + "`r`n" + '  }' + "`r`n" + "`r`n" + '  function closeThread',
  '    setIsOpen(true);' + "`r`n" +
  '    setActiveShellPanel("chat");' + "`r`n" +
  '  }' + "`r`n" + "`r`n" +
  '  function closeThread'
)

$shellContent = $shellContent.Replace(
  '  function selectThread(thread: ChatThread) {' + "`r`n" +
  '    setActiveThreadId(thread.id);' + "`r`n" +
  '    setIsOpen(true);' + "`r`n" +
  '  }',
  '  function selectThread(thread: ChatThread) {' + "`r`n" +
  '    setActiveThreadId(thread.id);' + "`r`n" +
  '    setIsOpen(true);' + "`r`n" +
  '    setActiveShellPanel("chat");' + "`r`n" +
  '  }'
)

$shellContent = $shellContent.Replace(
  '          onFocus={() => setIsOpen(true)}',
  '          onFocus={() => {' + "`r`n" +
  '            setIsOpen(true);' + "`r`n" +
  '            setActiveShellPanel("chat");' + "`r`n" +
  '          }}'
)

$shellContent = $shellContent.Replace(
  '    if (!cleanQuery) return;',
  '    if (!cleanQuery) return;' + "`r`n" + "`r`n" +
  '    setActiveShellPanel("chat");'
)

"Chat actions now switch activeShellPanel to chat." | Out-File $report -Append

# 1F. Add Listing Form tab button before thread tabs.
if ($shellContent -notmatch "listing-form-shell-tab") {
  $tabNeedle = '              <div className="flex w-full max-w-full items-center gap-2 overflow-x-auto border-b border-white/10 px-2 py-3 md:px-4">'
  $tabInsert = @'
              <div className="flex w-full max-w-full items-center gap-2 overflow-x-auto border-b border-white/10 px-2 py-3 md:px-4">
                {hasListingJourney && (
                  <button
                    type="button"
                    onClick={() => {
                      setIsOpen(true);
                      setActiveShellPanel("listing");
                    }}
                    className={`listing-form-shell-tab shrink-0 rounded-full px-3 py-1.5 text-xs font-black transition ${
                      activeShellPanel === "listing"
                        ? "bg-emerald-300 text-slate-950"
                        : "bg-white/10 text-white/80 hover:bg-white/20 hover:text-white"
                    }`}
                  >
                    {listingJourneyLabel}
                  </button>
                )}
'@

  if ($shellContent.Contains($tabNeedle)) {
    $shellContent = $shellContent.Replace($tabNeedle, $tabInsert)
    "Inserted Listing Form tab in PublicAIShell tab row." | Out-File $report -Append
  } else {
    "WARNING: Could not find PublicAIShell tab row." | Out-File $report -Append
  }
} else {
  "Listing Form tab already exists." | Out-File $report -Append
}

# 1G. Make thread active style depend on chat panel.
$shellContent = $shellContent.Replace(
  'activeThread?.id === thread.id',
  'activeShellPanel === "chat" && activeThread?.id === thread.id'
)

# Avoid accidental repeated replacement if script reruns.
$shellContent = $shellContent.Replace(
  'activeShellPanel === "chat" && activeShellPanel === "chat" && activeThread?.id === thread.id',
  'activeShellPanel === "chat" && activeThread?.id === thread.id'
)

"Thread active state now respects chat/listing panel." | Out-File $report -Append

# 1H. Render listingJourney in the message area when Listing Form tab is active.
if ($shellContent -notmatch "listing-form-shell-panel") {
  $messageNeedle = '                {activeThread?.messages.length ? ('
  $messageInsert = @'
                {activeShellPanel === "listing" && listingJourney ? (
                  <div className="listing-form-shell-panel h-full w-full overflow-y-auto rounded-[1.35rem] bg-white/5 p-1.5 ring-1 ring-white/10 md:p-2">
                    <div className="mx-auto h-full w-full max-w-5xl">
                      {listingJourney}
                    </div>
                  </div>
                ) : activeThread?.messages.length ? (
'@

  if ($shellContent.Contains($messageNeedle)) {
    $shellContent = $shellContent.Replace($messageNeedle, $messageInsert)
    "PublicAIShell message area now renders Listing Form panel." | Out-File $report -Append
  } else {
    "WARNING: Could not find message area conditional." | Out-File $report -Append
  }
} else {
  "Listing Form panel already exists." | Out-File $report -Append
}

[System.IO.File]::WriteAllText($shell, $shellContent, (New-Object System.Text.UTF8Encoding($false)))

# ------------------------------------------------------------
# PART 2: Patch /list-property to pass the journey into PublicAIShell.
# ------------------------------------------------------------
$pageContent = Get-Content $page -Raw

# If rejected fixed-bottom experiment is still present, do NOT try to keep it.
# This patch is meant to use the shell tab for mobile/tablet.
$pageContent = $pageContent.Replace(
  'fixed inset-x-0 bottom-[3.35rem] top-[9.15rem] overflow-hidden ',
  ''
)

$pageContent = $pageContent.Replace(
  'lg:static lg:min-h-screen lg:overflow-visible ',
  'min-h-screen '
)

# 2A. Extract current carousel section into listingJourneyContent.
if ($pageContent -notmatch "const listingJourneyContent = \(") {
  $carouselRegex = New-Object System.Text.RegularExpressions.Regex(
    '(?s)(<section className="order-1 relative[\s\S]*?</section>)\s*</section>\s*</main>'
  )

  $carouselMatch = $carouselRegex.Match($pageContent)

  if (-not $carouselMatch.Success) {
    "ERROR: Could not locate carousel section in /list-property. No page patch applied." | Out-File $report -Append
    [System.IO.File]::WriteAllText($page, $pageContent, (New-Object System.Text.UTF8Encoding($false)))
    notepad $report
    exit
  }

  $carouselBlock = $carouselMatch.Groups[1].Value

  $listingConst = @"

  const listingJourneyContent = (
$carouselBlock
  );

"@

  $returnIndex = $pageContent.IndexOf("  return (")

  if ($returnIndex -lt 0) {
    "ERROR: Could not find return statement in /list-property." | Out-File $report -Append
    [System.IO.File]::WriteAllText($page, $pageContent, (New-Object System.Text.UTF8Encoding($false)))
    notepad $report
    exit
  }

  $pageContent = $pageContent.Insert($returnIndex, $listingConst)
  "Extracted carousel JSX into listingJourneyContent const." | Out-File $report -Append

  # Replace original carousel section inside main with desktop-only render.
  $desktopRender = @'
<div className="hidden lg:block">
            {listingJourneyContent}
          </div>
'@

  $pageContent = $pageContent.Remove($carouselMatch.Groups[1].Index, $carouselMatch.Groups[1].Length)
  $pageContent = $pageContent.Insert($carouselMatch.Groups[1].Index, $desktopRender)

  "Original page carousel converted to desktop-only render." | Out-File $report -Append
} else {
  "listingJourneyContent already exists." | Out-File $report -Append
}

# 2B. Pass listingJourneyContent to PublicAIShell.
if ($pageContent -notmatch "listingJourney=\{listingJourneyContent\}") {
  $oldShellCall = @'
<PublicAIShell
        placeholder="Ask for listing help, legal guidance, media standards, or HumanAgent support..."
        compactLabel="SF"
      />
'@

  $newShellCall = @'
<PublicAIShell
        placeholder="Ask for listing help, legal guidance, media standards, or HumanAgent support..."
        compactLabel="SF"
        listingJourney={listingJourneyContent}
        listingJourneyLabel="Listing Form"
      />
'@

  if ($pageContent.Contains($oldShellCall)) {
    $pageContent = $pageContent.Replace($oldShellCall, $newShellCall)
    "PublicAIShell now receives listingJourneyContent." | Out-File $report -Append
  } else {
    # Fallback for compact old call.
    $oldCompactShellCall = @'
<PublicAIShell
        placeholder="Ask for listing help, legal guidance, media standards, or HumanAgent support..."
        compactLabel="SF"
      />
'@
    if ($pageContent.Contains($oldCompactShellCall)) {
      $pageContent = $pageContent.Replace($oldCompactShellCall, $newShellCall)
      "PublicAIShell now receives listingJourneyContent via fallback." | Out-File $report -Append
    } else {
      "WARNING: Could not find PublicAIShell call to add listingJourney prop." | Out-File $report -Append
    }
  }
} else {
  "PublicAIShell already receives listingJourneyContent." | Out-File $report -Append
}

# 2C. Ensure page main is desktop-only so mobile/tablet uses shell tab.
$mainRegex = New-Object System.Text.RegularExpressions.Regex(
  '<main className="([^"]*)">',
  [System.Text.RegularExpressions.RegexOptions]::Singleline
)

$mainMatch = $mainRegex.Match($pageContent)

if ($mainMatch.Success) {
  $mainClass = $mainMatch.Groups[1].Value

  if ($mainClass -notmatch '(^|\s)hidden(\s|$)' -and $mainClass -notmatch 'lg:block') {
    $newMainClass = "hidden lg:block " + $mainClass
    $pageContent = $pageContent.Remove($mainMatch.Groups[1].Index, $mainClass.Length)
    $pageContent = $pageContent.Insert($mainMatch.Groups[1].Index, $newMainClass)
    "Page main hidden on mobile/tablet and visible on desktop." | Out-File $report -Append
  } else {
    "Page main already appears mobile-hidden/desktop-visible." | Out-File $report -Append
  }
} else {
  "WARNING: Could not locate main className." | Out-File $report -Append
}

[System.IO.File]::WriteAllText($page, $pageContent, (New-Object System.Text.UTF8Encoding($false)))

# ------------------------------------------------------------
# PART 3: Build check.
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
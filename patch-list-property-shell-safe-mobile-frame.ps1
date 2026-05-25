$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$page = Join-Path $root "app\list-property\page.tsx"
$shell = Join-Path $root "components\PublicAIShell.tsx"
$outDir = Join-Path $root "debug-output\mobile-frame"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "shell-safe-mobile-frame-patch-$stamp.txt"
$pageBackup = Join-Path $outDir "page.before-shell-safe-mobile-frame-$stamp.tsx.txt"
$shellBackup = Join-Path $outDir "PublicAIShell.before-shell-safe-mobile-frame-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-shell-safe-mobile-frame-$stamp.txt"

"=== SHELL SAFE MOBILE FRAME PATCH ===" | Out-File $report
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
# PART 1: PublicAIShell broadcasts open state and stops body scroll lock.
# ------------------------------------------------------------
$shellContent = Get-Content $shell -Raw

$oldOverflowEffect = @'
  useEffect(() => {
    const previousOverflow = document.body.style.overflow;

    if (isOpen) {
      document.body.style.overflow = "hidden";
    } else {
      document.body.style.overflow = previousOverflow || "";
    }

    return () => {
      document.body.style.overflow = previousOverflow;
    };
  }, [isOpen]);
'@

$newShellStateEffect = @'
  useEffect(() => {
    const shellState = isOpen ? "open" : "closed";

    document.documentElement.dataset.publicAiShell = shellState;
    document.body.dataset.publicAiShell = shellState;

    window.dispatchEvent(
      new CustomEvent("stayfinder-public-ai-shell", {
        detail: { isOpen },
      })
    );

    return () => {
      delete document.documentElement.dataset.publicAiShell;
      delete document.body.dataset.publicAiShell;
    };
  }, [isOpen]);
'@

if ($shellContent.Contains($oldOverflowEffect)) {
  $shellContent = $shellContent.Replace($oldOverflowEffect, $newShellStateEffect)
  "PublicAIShell overflow lock replaced with open/closed event broadcast." | Out-File $report -Append
} elseif ($shellContent -match "stayfinder-public-ai-shell") {
  "PublicAIShell event broadcast already exists." | Out-File $report -Append
} else {
  "WARNING: Could not find exact PublicAIShell overflow-lock effect." | Out-File $report -Append
}

# Slightly reduce open chat max height on mobile/tablet so form can be reached by scroll.
$oldShellHeight = 'max-h-[calc(100svh-8.35rem)] flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white md:min-h-[calc(100svh-10.65rem)] md:max-h-[calc(100svh-7.55rem)] lg:min-h-[calc(100svh-8.25rem)] lg:max-h-[calc(100svh-8.25rem)]'
$newShellHeight = 'max-h-[calc(100svh-11.25rem)] flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white md:min-h-[calc(100svh-17rem)] md:max-h-[calc(100svh-12rem)] lg:min-h-[calc(100svh-8.25rem)] lg:max-h-[calc(100svh-8.25rem)]'

if ($shellContent.Contains($oldShellHeight)) {
  $shellContent = $shellContent.Replace($oldShellHeight, $newShellHeight)
  "PublicAIShell mobile/tablet open height reduced slightly for form access." | Out-File $report -Append
} else {
  "PublicAIShell exact height string not found. Height unchanged." | Out-File $report -Append
}

[System.IO.File]::WriteAllText($shell, $shellContent, (New-Object System.Text.UTF8Encoding($false)))

# ------------------------------------------------------------
# PART 2: list-property listens to AI shell state.
# ------------------------------------------------------------
$content = Get-Content $page -Raw

$activeNeedle = '  const [activeStep, setActiveStep] = useState(0);'

if ($content.Contains($activeNeedle) -and $content -notmatch "isPublicAiShellOpen") {
  $content = $content.Replace(
    $activeNeedle,
    '  const [activeStep, setActiveStep] = useState(0);' + "`r`n" +
    '  const [isPublicAiShellOpen, setIsPublicAiShellOpen] = useState(false);'
  )
  "Added isPublicAiShellOpen state." | Out-File $report -Append
} elseif ($content -match "isPublicAiShellOpen") {
  "isPublicAiShellOpen state already exists." | Out-File $report -Append
} else {
  "WARNING: activeStep state not found." | Out-File $report -Append
}

if ($content -notmatch "stayfinder-public-ai-shell") {
  $listenerEffect = @'
  useEffect(() => {
    function syncPublicAiShellState(event?: Event) {
      const customEvent = event as CustomEvent<{ isOpen?: boolean }> | undefined;
      const nextIsOpen =
        typeof customEvent?.detail?.isOpen === "boolean"
          ? customEvent.detail.isOpen
          : document.documentElement.dataset.publicAiShell === "open";

      setIsPublicAiShellOpen(nextIsOpen);
    }

    syncPublicAiShellState();

    window.addEventListener("stayfinder-public-ai-shell", syncPublicAiShellState as EventListener);

    return () => {
      window.removeEventListener("stayfinder-public-ai-shell", syncPublicAiShellState as EventListener);
    };
  }, []);

'@

  $firstEffectIndex = $content.IndexOf("  useEffect(() => {")
  if ($firstEffectIndex -ge 0) {
    $content = $content.Insert($firstEffectIndex, $listenerEffect)
    "Inserted list-property AI shell listener effect." | Out-File $report -Append
  } else {
    "WARNING: Could not insert AI shell listener effect." | Out-File $report -Append
  }
} else {
  "AI shell listener already exists in list-property." | Out-File $report -Append
}

# ------------------------------------------------------------
# PART 3: Replace CrystalSlab with responsive shell-safe height.
# ------------------------------------------------------------
$start = $content.IndexOf("function CrystalSlab")
$end = $content.IndexOf("function OptionButton", $start)

if ($start -lt 0 -or $end -lt 0) {
  "ERROR: Could not locate CrystalSlab block. No CrystalSlab patch applied." | Out-File $report -Append
} else {
  $before = $content.Substring(0, $start)
  $after = $content.Substring($end)

  $newCrystalSlab = @'
function CrystalSlab({
  active,
  side,
  children,
}: {
  active: boolean;
  side: "left" | "right" | "center";
  children: React.ReactNode;
}) {
  const positionClass = active
    ? "relative z-20 translate-x-0 opacity-100 scale-100"
    : side === "left"
      ? "pointer-events-none absolute inset-0 -translate-x-[112%] opacity-0 scale-[0.94] z-0"
      : "pointer-events-none absolute inset-0 translate-x-[112%] opacity-0 scale-[0.94] z-0";

  const frameHeight = "clamp(31rem, calc(100svh - 14.5rem), 45rem)";

  return (
    <section
      className={`transition-all duration-500 ease-out ${positionClass}`}
      aria-hidden={!active}
      style={active ? { height: frameHeight } : undefined}
    >
      <div className="relative h-full w-full overflow-visible px-0 py-2 sm:px-2 md:px-6 lg:px-10">
        {active && (
          <>
            <div
              className="pointer-events-none absolute left-2 top-12 hidden h-[76%] w-[22%] -rotate-3 rounded-[2.35rem] opacity-85 md:block"
              style={{
                background: "linear-gradient(135deg, rgba(16,185,129,0.32), rgba(14,165,233,0.18))",
                border: "1px solid rgba(16,185,129,0.40)",
                boxShadow: "0 22px 60px rgba(15,23,42,0.16)",
              }}
            />
            <div
              className="pointer-events-none absolute right-2 top-12 hidden h-[76%] w-[22%] rotate-3 rounded-[2.35rem] opacity-85 md:block"
              style={{
                background: "linear-gradient(135deg, rgba(14,165,233,0.28), rgba(168,85,247,0.22))",
                border: "1px solid rgba(14,165,233,0.38)",
                boxShadow: "0 22px 60px rgba(15,23,42,0.16)",
              }}
            />
          </>
        )}

        <div
          className="relative z-10 mx-auto h-full w-full max-w-5xl overflow-hidden rounded-[2.35rem]"
          style={{
            background: "linear-gradient(135deg, rgba(16,185,129,0.38), rgba(14,165,233,0.30) 48%, rgba(168,85,247,0.24))",
            border: "2px solid rgba(16,185,129,0.52)",
            borderRadius: "2.35rem",
            boxShadow: "0 30px 95px rgba(15,23,42,0.26), inset 0 1px 0 rgba(255,255,255,0.68)",
          }}
        >
          <div
            className="pointer-events-none absolute -left-20 -top-20 h-80 w-80 rounded-full"
            style={{ background: "rgba(16,185,129,0.42)", filter: "blur(46px)" }}
          />
          <div
            className="pointer-events-none absolute -right-24 top-20 h-80 w-80 rounded-full"
            style={{ background: "rgba(14,165,233,0.38)", filter: "blur(48px)" }}
          />
          <div
            className="pointer-events-none absolute bottom-[-7rem] left-1/3 h-80 w-80 rounded-full"
            style={{ background: "rgba(168,85,247,0.32)", filter: "blur(54px)" }}
          />

          <div className="relative h-full overflow-y-auto p-2 sm:p-3 md:p-5">
            <div
              className="min-h-full rounded-[2.35rem] p-3 sm:p-4 md:p-6"
              style={{
                background: "rgba(255,255,255,0.88)",
                border: "1px solid rgba(255,255,255,0.92)",
                borderRadius: "2.35rem",
                boxShadow: "0 18px 55px rgba(15,23,42,0.14), inset 0 1px 0 rgba(255,255,255,0.96)",
              }}
            >
              {children}
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}

'@

  $content = $before + $newCrystalSlab + $after
  "CrystalSlab replaced with responsive shell-safe frame height." | Out-File $report -Append
}

# ------------------------------------------------------------
# PART 4: Make list-property main frame respond to AI shell open state.
# ------------------------------------------------------------
$oldMain = '<PublicAIShell
        placeholder="Ask for listing help, legal guidance, media standards, or HumanAgent support..."
        compactLabel="SF"
      /><main className="min-h-screen bg-[#f8fafc] px-3 pb-24 pt-[12.25rem] text-slate-950 dark:bg-slate-950 dark:text-white sm:px-4 sm:pt-[12.7rem] md:px-6 md:pt-[13.25rem] lg:pb-44 lg:pt-24">'

$newMain = @'
<PublicAIShell
        placeholder="Ask for listing help, legal guidance, media standards, or HumanAgent support..."
        compactLabel="SF"
      />
      <main
        className={`min-h-screen bg-[#f8fafc] px-2 pb-24 text-slate-950 transition-[padding] duration-300 dark:bg-slate-950 dark:text-white sm:px-3 md:px-4 lg:px-6 lg:pb-44 lg:pt-24 ${
          isPublicAiShellOpen
            ? "pt-[calc(100svh-8.25rem)] sm:pt-[calc(100svh-8.5rem)] md:pt-[calc(100svh-9rem)] lg:pt-24"
            : "pt-[9.25rem] sm:pt-[9.75rem] md:pt-[10.25rem] lg:pt-24"
        }`}
      >
'@

if ($content.Contains($oldMain)) {
  $content = $content.Replace($oldMain, $newMain)
  "Main frame now shifts down when AI shell opens." | Out-File $report -Append
} else {
  "WARNING: Exact PublicAIShell/main block not found. Main frame unchanged." | Out-File $report -Append
}

$content = $content.Replace(
  '<section className="mx-auto flex min-h-[calc(100svh-16.5rem)] max-w-7xl flex-col gap-3 md:min-h-[calc(100svh-17rem)] lg:min-h-[calc(100vh-13rem)]">',
  '<section className="mx-auto flex min-h-[calc(100svh-13rem)] max-w-7xl flex-col justify-center gap-3 md:min-h-[calc(100svh-13.5rem)] lg:min-h-[calc(100vh-13rem)]">'
)

$content = $content.Replace(
  '<section className="order-1 relative w-full overflow-visible pb-2">',
  '<section className="order-1 relative w-full overflow-visible pb-6">'
)

"Page content frame tightened and centered inside shell-safe window." | Out-File $report -Append

[System.IO.File]::WriteAllText($page, $content, (New-Object System.Text.UTF8Encoding($false)))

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
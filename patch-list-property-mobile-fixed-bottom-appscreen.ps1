$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\mobile-frame"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "mobile-fixed-bottom-appscreen-$stamp.txt"
$backup = Join-Path $outDir "page.before-mobile-fixed-bottom-appscreen-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-mobile-fixed-bottom-appscreen-$stamp.txt"

"=== MOBILE FIXED BOTTOM APP SCREEN PATCH ===" | Out-File $report
"Date: $(Get-Date)" | Out-File $report -Append
"File: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  "ERROR: app\list-property\page.tsx not found." | Out-File $report -Append
  notepad $report
  exit
}

Copy-Item $file $backup -Force
"Backup created: $backup" | Out-File $report -Append
"" | Out-File $report -Append

$content = Get-Content $file -Raw

# ------------------------------------------------------------
# 1. Lock page scroll on mobile/tablet only.
#    The carousel keeps internal scroll.
#    Desktop remains normal.
# ------------------------------------------------------------
if ($content -notmatch "stayfinder-list-property-scroll-lock") {
  $scrollLockEffect = @'
  useEffect(() => {
    const previousHtmlOverflow = document.documentElement.style.overflow;
    const previousBodyOverflow = document.body.style.overflow;

    function syncListPropertyScrollLock() {
      const shouldLock = window.matchMedia("(max-width: 1023px)").matches;

      if (shouldLock) {
        document.documentElement.style.overflow = "hidden";
        document.body.style.overflow = "hidden";
        document.documentElement.classList.add("stayfinder-list-property-scroll-lock");
        document.body.classList.add("stayfinder-list-property-scroll-lock");
      } else {
        document.documentElement.style.overflow = previousHtmlOverflow;
        document.body.style.overflow = previousBodyOverflow;
        document.documentElement.classList.remove("stayfinder-list-property-scroll-lock");
        document.body.classList.remove("stayfinder-list-property-scroll-lock");
      }
    }

    syncListPropertyScrollLock();
    window.addEventListener("resize", syncListPropertyScrollLock);

    return () => {
      window.removeEventListener("resize", syncListPropertyScrollLock);
      document.documentElement.style.overflow = previousHtmlOverflow;
      document.body.style.overflow = previousBodyOverflow;
      document.documentElement.classList.remove("stayfinder-list-property-scroll-lock");
      document.body.classList.remove("stayfinder-list-property-scroll-lock");
    };
  }, []);

'@

  $firstEffectIndex = $content.IndexOf("  useEffect(() => {")

  if ($firstEffectIndex -ge 0) {
    $content = $content.Insert($firstEffectIndex, $scrollLockEffect)
    "Inserted mobile/tablet page scroll lock effect." | Out-File $report -Append
  } else {
    "WARNING: Could not find useEffect insertion point." | Out-File $report -Append
  }
} else {
  "Mobile/tablet page scroll lock already exists." | Out-File $report -Append
}

# ------------------------------------------------------------
# 2. Make main a fixed mobile/tablet app screen.
#    Bottom aligns just above business icons.
#    Desktop uses lg:static and remains normal.
# ------------------------------------------------------------
$mainRegex = New-Object System.Text.RegularExpressions.Regex(
  '<main\s+className="[^"]*bg-\[#f8fafc\][^"]*">',
  [System.Text.RegularExpressions.RegexOptions]::Singleline
)

$newMain = '<main className="fixed inset-x-0 bottom-[3.35rem] top-[9.15rem] overflow-hidden bg-[#f8fafc] px-2 text-slate-950 dark:bg-slate-950 dark:text-white sm:px-3 sm:top-[9.45rem] md:bottom-[3.45rem] md:px-4 md:top-[9.75rem] lg:static lg:min-h-screen lg:overflow-visible lg:px-6 lg:pb-44 lg:pt-24">'

$mainMatches = $mainRegex.Matches($content)

if ($mainMatches.Count -gt 0) {
  $content = $mainRegex.Replace($content, $newMain, 1)
  "Main frame fixed to mobile/tablet app-screen window. Desktop preserved with lg:static." | Out-File $report -Append
} else {
  "ERROR: Could not find main className to replace." | Out-File $report -Append
  [System.IO.File]::WriteAllText($file, $content, (New-Object System.Text.UTF8Encoding($false)))
  notepad $report
  exit
}

# ------------------------------------------------------------
# 3. Make outer section fill app screen and align carousel to bottom.
# ------------------------------------------------------------
$outerRegex = New-Object System.Text.RegularExpressions.Regex(
  '<section className="mx-auto flex[^"]*max-w-7xl[^"]*">',
  [System.Text.RegularExpressions.RegexOptions]::Singleline
)

$newOuter = '<section className="mx-auto flex h-full max-w-7xl flex-col justify-end gap-3 overflow-hidden pb-0 lg:h-auto lg:min-h-[calc(100vh-13rem)] lg:justify-center lg:overflow-visible lg:pb-0">'

$outerMatches = $outerRegex.Matches($content)

if ($outerMatches.Count -gt 0) {
  $content = $outerRegex.Replace($content, $newOuter, 1)
  "Outer section now fills fixed app screen and bottom-aligns carousel." | Out-File $report -Append
} else {
  "WARNING: Could not find outer section." | Out-File $report -Append
}

# ------------------------------------------------------------
# 4. Make carousel stage fill the fixed app screen on mobile/tablet.
# ------------------------------------------------------------
$carouselRegex = New-Object System.Text.RegularExpressions.Regex(
  '<section className="order-1 relative w-full overflow-visible[^"]*">',
  [System.Text.RegularExpressions.RegexOptions]::Singleline
)

$newCarousel = '<section className="order-1 relative flex h-full w-full items-end overflow-visible pb-0 lg:block lg:h-auto lg:pb-6">'

$carouselMatches = $carouselRegex.Matches($content)

if ($carouselMatches.Count -gt 0) {
  $content = $carouselRegex.Replace($content, $newCarousel, 1)
  "Carousel stage now fills app screen and sits on bottom on mobile/tablet." | Out-File $report -Append
} else {
  "WARNING: Could not find carousel section." | Out-File $report -Append
}

# ------------------------------------------------------------
# 5. Make carousel height fit the app-screen frame.
#    This prevents the top from sliding behind the promptbar.
# ------------------------------------------------------------
$heightRegex = New-Object System.Text.RegularExpressions.Regex(
  'const frameHeight = "clamp\([^"]+\)";'
)

$newHeight = 'const frameHeight = "min(100%, clamp(27rem, calc(100svh - 12.75rem), 42rem))";'

if ($heightRegex.Matches($content).Count -gt 0) {
  $content = $heightRegex.Replace($content, $newHeight, 1)
  "CrystalSlab height capped to fixed app-screen frame." | Out-File $report -Append
} else {
  "WARNING: frameHeight line not found." | Out-File $report -Append
}

# Add maxHeight to the active section style if not already present.
$content = $content.Replace(
  'style={active ? { height: frameHeight } : undefined}',
  'style={active ? { height: frameHeight, maxHeight: "100%" } : undefined}'
)

# ------------------------------------------------------------
# 6. Tighten inner padding on mobile/tablet only.
# ------------------------------------------------------------
$content = $content.Replace(
  'className="relative h-full overflow-y-auto p-1.5 sm:p-2.5 md:p-4 lg:p-5"',
  'className="relative h-full overflow-y-auto p-1 sm:p-2 md:p-4 lg:p-5"'
)

$content = $content.Replace(
  'className="relative h-full overflow-y-auto p-1.5 sm:p-3 md:p-5"',
  'className="relative h-full overflow-y-auto p-1 sm:p-2 md:p-4 lg:p-5"'
)

$content = $content.Replace(
  'className="min-h-full rounded-[2.35rem] p-2 sm:p-3 md:p-5 lg:p-6"',
  'className="min-h-full rounded-[2.35rem] p-2 sm:p-3 md:p-5 lg:p-6"'
)

$content = $content.Replace(
  'className="min-h-full rounded-[2.35rem] p-2.5 sm:p-4 md:p-6"',
  'className="min-h-full rounded-[2.35rem] p-2 sm:p-3 md:p-5 lg:p-6"'
)

"Mobile/tablet inner padding tightened." | Out-File $report -Append

# ------------------------------------------------------------
# 7. Save and build.
# ------------------------------------------------------------
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $content, $utf8NoBom)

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
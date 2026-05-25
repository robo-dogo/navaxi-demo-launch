$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\mobile-frame"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "carousel-bottom-line-test-$stamp.txt"
$backup = Join-Path $outDir "page.before-carousel-bottom-line-test-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-carousel-bottom-line-test-$stamp.txt"

"=== CAROUSEL BOTTOM LINE TEST PATCH ===" | Out-File $report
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
# 1. Make mobile/tablet main frame fixed between shell top and footer/dock.
#    Desktop is restored to normal static layout with lg:static.
# ------------------------------------------------------------
$mainClassRegex = New-Object System.Text.RegularExpressions.Regex(
  '<main className="[^"]*bg-\[#f8fafc\][^"]*lg:pt-24">',
  [System.Text.RegularExpressions.RegexOptions]::Singleline
)

$newMainOpen = '<main className="fixed inset-x-0 bottom-[3.55rem] top-[8.15rem] overflow-hidden bg-[#f8fafc] px-2 text-slate-950 dark:bg-slate-950 dark:text-white sm:px-3 sm:top-[8.65rem] md:bottom-[3.55rem] md:px-4 md:top-[9.1rem] lg:static lg:min-h-screen lg:overflow-visible lg:px-6 lg:pb-44 lg:pt-24">'

$mainMatches = $mainClassRegex.Matches($content).Count

if ($mainMatches -gt 0) {
  $content = $mainClassRegex.Replace($content, $newMainOpen, 1)
  "Main frame fixed on mobile/tablet between top shell and footer/dock. Desktop unchanged via lg:static." | Out-File $report -Append
} else {
  "ERROR: Could not find main class to replace." | Out-File $report -Append
  [System.IO.File]::WriteAllText($file, $content, (New-Object System.Text.UTF8Encoding($false)))
  notepad $report
  exit
}

# ------------------------------------------------------------
# 2. Make the content section fill the fixed frame and bottom-align.
# ------------------------------------------------------------
$outerSectionRegex = New-Object System.Text.RegularExpressions.Regex(
  '<section className="mx-auto flex[^"]*max-w-7xl[^"]*">',
  [System.Text.RegularExpressions.RegexOptions]::Singleline
)

$newOuterSection = '<section className="mx-auto flex h-full max-w-7xl flex-col justify-end gap-3 overflow-visible pb-0 lg:min-h-[calc(100vh-13rem)] lg:justify-center lg:pb-0">'

$outerMatches = $outerSectionRegex.Matches($content).Count

if ($outerMatches -gt 0) {
  $content = $outerSectionRegex.Replace($content, $newOuterSection, 1)
  "Outer section now fills frame and bottom-aligns carousel on mobile/tablet." | Out-File $report -Append
} else {
  "WARNING: Outer section not found." | Out-File $report -Append
}

# ------------------------------------------------------------
# 3. Remove carousel stage bottom padding on mobile/tablet.
# ------------------------------------------------------------
$carouselSectionRegex = New-Object System.Text.RegularExpressions.Regex(
  '<section className="order-1 relative w-full overflow-visible[^"]*">',
  [System.Text.RegularExpressions.RegexOptions]::Singleline
)

$newCarouselSection = '<section className="order-1 relative w-full overflow-visible pb-0 lg:pb-6">'

$carouselMatches = $carouselSectionRegex.Matches($content).Count

if ($carouselMatches -gt 0) {
  $content = $carouselSectionRegex.Replace($content, $newCarouselSection, 1)
  "Carousel stage bottom padding removed on mobile/tablet." | Out-File $report -Append
} else {
  "WARNING: Carousel section not found." | Out-File $report -Append
}

# ------------------------------------------------------------
# 4. Make carousel height fit inside fixed frame.
# ------------------------------------------------------------
$heightRegex = New-Object System.Text.RegularExpressions.Regex(
  'const frameHeight = "clamp\([^"]+\)";'
)

$newFrameHeight = 'const frameHeight = "min(100%, clamp(25.5rem, calc(100svh - 13.15rem), 42rem))";'

$heightMatches = $heightRegex.Matches($content).Count

if ($heightMatches -gt 0) {
  $content = $heightRegex.Replace($content, $newFrameHeight, 1)
  "CrystalSlab height now fits fixed mobile/tablet frame." | Out-File $report -Append
} else {
  "WARNING: frameHeight line not found." | Out-File $report -Append
}

# ------------------------------------------------------------
# 5. Keep inner scroll and slightly reduce mobile padding.
# ------------------------------------------------------------
$content = $content.Replace(
  'className="relative h-full overflow-y-auto p-1.5 sm:p-3 md:p-5"',
  'className="relative h-full overflow-y-auto p-1 sm:p-2 md:p-4 lg:p-5"'
)

$content = $content.Replace(
  'className="min-h-full rounded-[2.35rem] p-2.5 sm:p-4 md:p-6"',
  'className="min-h-full rounded-[2.35rem] p-2 sm:p-3 md:p-5 lg:p-6"'
)

"Mobile/tablet carousel inner padding tightened slightly." | Out-File $report -Append

# ------------------------------------------------------------
# 6. Save and build.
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
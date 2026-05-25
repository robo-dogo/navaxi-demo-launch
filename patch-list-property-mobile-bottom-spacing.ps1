$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\mobile-frame"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "mobile-bottom-spacing-patch-$stamp.txt"
$backup = Join-Path $outDir "page.before-mobile-bottom-spacing-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-mobile-bottom-spacing-$stamp.txt"

"=== MOBILE BOTTOM SPACING PATCH ===" | Out-File $report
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

# 1. Reduce bottom padding only for mobile/tablet.
# Desktop lg:pb-44 remains unchanged.
$oldMainClass = 'min-h-screen bg-[#f8fafc] px-2 pb-[4.85rem] pt-[8.15rem] text-slate-950 dark:bg-slate-950 dark:text-white sm:px-3 sm:pt-[8.65rem] md:px-4 md:pb-[5.25rem] md:pt-[9.1rem] lg:px-6 lg:pb-44 lg:pt-24'
$newMainClass = 'min-h-screen bg-[#f8fafc] px-2 pb-[3.35rem] pt-[8.15rem] text-slate-950 dark:bg-slate-950 dark:text-white sm:px-3 sm:pt-[8.65rem] md:px-4 md:pb-[3.55rem] md:pt-[9.1rem] lg:px-6 lg:pb-44 lg:pt-24'

if ($content.Contains($oldMainClass)) {
  $content = $content.Replace($oldMainClass, $newMainClass)
  "Reduced mobile/tablet main bottom padding. Desktop unchanged." | Out-File $report -Append
} else {
  "WARNING: Exact main class not found. Trying targeted replacements." | Out-File $report -Append

  $content = $content.Replace('pb-[4.85rem]', 'pb-[3.35rem]')
  $content = $content.Replace('md:pb-[5.25rem]', 'md:pb-[3.55rem]')

  "Applied targeted pb replacements. Check visual output." | Out-File $report -Append
}

# 2. Remove extra bottom padding from the shell-safe section on mobile/tablet.
$oldOuterSection = '<section className="mx-auto flex min-h-[calc(100svh-13rem)] max-w-7xl flex-col justify-end gap-3 pb-2 md:min-h-[calc(100svh-13.75rem)] md:pb-3 lg:min-h-[calc(100vh-13rem)] lg:justify-center lg:pb-0">'
$newOuterSection = '<section className="mx-auto flex min-h-[calc(100svh-13rem)] max-w-7xl flex-col justify-end gap-3 pb-0 md:min-h-[calc(100svh-13.75rem)] md:pb-0 lg:min-h-[calc(100vh-13rem)] lg:justify-center lg:pb-0">'

if ($content.Contains($oldOuterSection)) {
  $content = $content.Replace($oldOuterSection, $newOuterSection)
  "Removed extra bottom padding from outer page section on mobile/tablet." | Out-File $report -Append
} else {
  "Outer section exact class not found. Trying pb-only cleanup." | Out-File $report -Append
  $content = $content.Replace('gap-3 pb-2 md:min-h-[calc(100svh-13.75rem)] md:pb-3', 'gap-3 pb-0 md:min-h-[calc(100svh-13.75rem)] md:pb-0')
}

# 3. Remove extra bottom padding from carousel stage on mobile/tablet.
# Keep desktop lg:pb-6 intact.
$oldCarouselSection = '<section className="order-1 relative w-full overflow-visible pb-1 md:pb-2 lg:pb-6">'
$newCarouselSection = '<section className="order-1 relative w-full overflow-visible pb-0 md:pb-0 lg:pb-6">'

if ($content.Contains($oldCarouselSection)) {
  $content = $content.Replace($oldCarouselSection, $newCarouselSection)
  "Carousel stage bottom gap reduced on mobile/tablet. Desktop lg spacing unchanged." | Out-File $report -Append
} else {
  "Carousel section exact class not found. Trying targeted pb cleanup." | Out-File $report -Append
  $content = $content.Replace('pb-1 md:pb-2 lg:pb-6', 'pb-0 md:pb-0 lg:pb-6')
}

# 4. Slightly increase carousel usable height on mobile/tablet now that bottom spacing is tighter.
$oldFrameHeight = 'const frameHeight = "clamp(27.5rem, calc(100svh - 14.25rem), 42rem)";'
$newFrameHeight = 'const frameHeight = "clamp(28.5rem, calc(100svh - 13.15rem), 42rem)";'

if ($content.Contains($oldFrameHeight)) {
  $content = $content.Replace($oldFrameHeight, $newFrameHeight)
  "Carousel frame height slightly increased for mobile/tablet." | Out-File $report -Append
} else {
  "Frame height exact line not found. No height change applied." | Out-File $report -Append
}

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
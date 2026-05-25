$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\mobile-frame"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "bottom-align-after-footer-removal-$stamp.txt"
$backup = Join-Path $outDir "page.before-bottom-align-after-footer-removal-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-bottom-align-after-footer-removal-$stamp.txt"

"=== BOTTOM ALIGN AFTER FOOTER REMOVAL PATCH ===" | Out-File $report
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
# 1. Reduce mobile/tablet bottom padding now that footer is hidden.
#    Keep desktop lg:pb-44 unchanged.
# ------------------------------------------------------------
$oldToNew = [ordered]@{
  'pb-[3.35rem]' = 'pb-[0.55rem]'
  'md:pb-[3.55rem]' = 'md:pb-[0.65rem]'
  'pb-[4.85rem]' = 'pb-[0.55rem]'
  'md:pb-[5.25rem]' = 'md:pb-[0.65rem]'
}

foreach ($old in $oldToNew.Keys) {
  $count = ([regex]::Matches($content, [regex]::Escape($old))).Count
  $content = $content.Replace($old, $oldToNew[$old])
  "$old -> $($oldToNew[$old]) : $count occurrence(s)" | Out-File $report -Append
}

# ------------------------------------------------------------
# 2. Ensure outer page frame is bottom-aligned on mobile/tablet.
#    Desktop lg:justify-center remains intact.
# ------------------------------------------------------------
$outerRegex = New-Object System.Text.RegularExpressions.Regex(
  '<section className="mx-auto flex[^"]*max-w-7xl[^"]*">',
  [System.Text.RegularExpressions.RegexOptions]::Singleline
)

$outerMatches = $outerRegex.Matches($content)

if ($outerMatches.Count -gt 0) {
  $oldOuter = $outerMatches[0].Value

  $newOuter = '<section className="mx-auto flex min-h-[calc(100svh-13rem)] max-w-7xl flex-col justify-end gap-3 pb-0 md:min-h-[calc(100svh-13.75rem)] md:pb-0 lg:min-h-[calc(100vh-13rem)] lg:justify-center lg:pb-0">'

  $content = $content.Remove($outerMatches[0].Index, $oldOuter.Length)
  $content = $content.Insert($outerMatches[0].Index, $newOuter)

  "Outer section forced to mobile/tablet bottom alignment." | Out-File $report -Append
} else {
  "WARNING: Could not find outer max-w-7xl section." | Out-File $report -Append
}

# ------------------------------------------------------------
# 3. Remove carousel stage bottom gap on mobile/tablet.
#    Keep desktop lg gap available.
# ------------------------------------------------------------
$carouselRegex = New-Object System.Text.RegularExpressions.Regex(
  '<section className="order-1 relative w-full overflow-visible[^"]*">',
  [System.Text.RegularExpressions.RegexOptions]::Singleline
)

$carouselMatches = $carouselRegex.Matches($content)

if ($carouselMatches.Count -gt 0) {
  $oldCarousel = $carouselMatches[0].Value
  $newCarousel = '<section className="order-1 relative w-full overflow-visible pb-0 md:pb-0 lg:pb-6">'

  $content = $content.Remove($carouselMatches[0].Index, $oldCarousel.Length)
  $content = $content.Insert($carouselMatches[0].Index, $newCarousel)

  "Carousel stage bottom gap removed on mobile/tablet." | Out-File $report -Append
} else {
  "WARNING: Could not find carousel stage section." | Out-File $report -Append
}

# ------------------------------------------------------------
# 4. Slightly increase usable carousel height after bottom padding reduction.
#    This should make the card occupy the available shell window better.
# ------------------------------------------------------------
$heightRegex = New-Object System.Text.RegularExpressions.Regex(
  'const frameHeight = "clamp\([^"]+\)";'
)

$newHeight = 'const frameHeight = "clamp(29.5rem, calc(100svh - 12.4rem), 42rem)";'

if ($heightRegex.Matches($content).Count -gt 0) {
  $content = $heightRegex.Replace($content, $newHeight, 1)
  "Carousel frame height adjusted for footer-free mobile/tablet window." | Out-File $report -Append
} else {
  "WARNING: frameHeight line not found." | Out-File $report -Append
}

# ------------------------------------------------------------
# 5. Save and build.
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
$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\carousel-card"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "label-pill-border-radius-final-$stamp.txt"
$backup = Join-Path $outDir "page.before-label-pill-border-radius-final-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-label-pill-border-radius-final-$stamp.txt"

"=== LABEL PILL BORDER RADIUS FINAL PATCH ===" | Out-File $report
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

$labelNeedle = "Stage {activeStep + 1} of {slabSteps.length}"
$labelIndex = $content.IndexOf($labelNeedle)

if ($labelIndex -lt 0) {
  "ERROR: Could not find Label Pill block." | Out-File $report -Append
  notepad $report
  exit
}

$headerStart = $content.LastIndexOf('                <div className="relative mb-4', $labelIndex)

if ($headerStart -lt 0) {
  "ERROR: Could not find Label Pill opening div." | Out-File $report -Append
  notepad $report
  exit
}

$openTagEnd = $content.IndexOf(">", $headerStart)

if ($openTagEnd -lt 0) {
  "ERROR: Could not find Label Pill opening tag end." | Out-File $report -Append
  notepad $report
  exit
}

$openTag = $content.Substring($headerStart, $openTagEnd - $headerStart + 1)

if ($openTag -match "borderRadius") {
  "Label Pill already has inline borderRadius." | Out-File $report -Append
} else {
  $newOpenTag = $openTag.Replace(
    ">",
    "`r`n                  style={{ borderRadius: `"2.85rem`" }}`r`n                >"
  )

  $content = $content.Remove($headerStart, $openTag.Length)
  $content = $content.Insert($headerStart, $newOpenTag)

  "Added 2.85rem inline border radius to Label Pill border." | Out-File $report -Append
}

# Also soften any remaining exact Label Pill class radius if present.
$radiusReplacements = [ordered]@{
  "rounded-[2.35rem]" = "rounded-[2.85rem]"
  "rounded-[2.6rem]"  = "rounded-[2.85rem]"
}

foreach ($old in $radiusReplacements.Keys) {
  $count = ([regex]::Matches($content, [regex]::Escape($old))).Count
  $content = $content.Replace($old, $radiusReplacements[$old])
  "$old -> $($radiusReplacements[$old]) : $count occurrence(s)" | Out-File $report -Append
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
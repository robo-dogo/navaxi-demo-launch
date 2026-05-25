$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\carousel-card"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "label-pill-blunt-pencil-radius-$stamp.txt"
$backup = Join-Path $outDir "page.before-label-pill-blunt-pencil-radius-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-label-pill-blunt-pencil-radius-$stamp.txt"

"=== LABEL PILL BLUNT PENCIL RADIUS PATCH ===" | Out-File $report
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

# Undo the previous broad over-rounding.
$classCount = ([regex]::Matches($content, [regex]::Escape('rounded-[2.85rem]'))).Count
$content = $content.Replace('rounded-[2.85rem]', 'rounded-[2.35rem]')
"Reverted rounded-[2.85rem] class occurrences to rounded-[2.35rem]: $classCount" | Out-File $report -Append

# Find the Label Pill and set only its inline borderRadius to a small shaved-corner radius.
$labelNeedle = "Stage {activeStep + 1} of {slabSteps.length}"
$labelIndex = $content.IndexOf($labelNeedle)

if ($labelIndex -lt 0) {
  "ERROR: Could not find Label Pill block." | Out-File $report -Append
  [System.IO.File]::WriteAllText($file, $content, (New-Object System.Text.UTF8Encoding($false)))
  notepad $report
  exit
}

$headerStart = $content.LastIndexOf('                <div className="relative mb-4', $labelIndex)
$openTagEnd = $content.IndexOf(">", $headerStart)

if ($headerStart -lt 0 -or $openTagEnd -lt 0) {
  "ERROR: Could not locate Label Pill opening tag." | Out-File $report -Append
  [System.IO.File]::WriteAllText($file, $content, (New-Object System.Text.UTF8Encoding($false)))
  notepad $report
  exit
}

$openTag = $content.Substring($headerStart, $openTagEnd - $headerStart + 1)

if ($openTag -match 'style=\{\{ borderRadius: "[^"]+" \}\}') {
  $newOpenTag = [regex]::Replace(
    $openTag,
    'style=\{\{ borderRadius: "[^"]+" \}\}',
    'style={{ borderRadius: "0.85rem" }}'
  )
  "Changed existing Label Pill inline borderRadius to 0.85rem." | Out-File $report -Append
} else {
  $newOpenTag = $openTag.Replace(
    ">",
    "`r`n                  style={{ borderRadius: `"0.85rem`" }}`r`n                >"
  )
  "Added Label Pill inline borderRadius 0.85rem." | Out-File $report -Append
}

$content = $content.Remove($headerStart, $openTag.Length)
$content = $content.Insert($headerStart, $newOpenTag)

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
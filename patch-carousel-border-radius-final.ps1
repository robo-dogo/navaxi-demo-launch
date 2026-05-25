$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\carousel-card"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "carousel-border-radius-final-$stamp.txt"
$backup = Join-Path $outDir "page.before-carousel-border-radius-final-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-carousel-border-radius-final-$stamp.txt"

"=== CAROUSEL BORDER RADIUS FINAL PATCH ===" | Out-File $report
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

# Force softer outer carousel shell edges.
$outerOld = 'border: "2px solid rgba(16,185,129,0.52)",'
$outerNew = 'border: "2px solid rgba(16,185,129,0.52)",' + "`r`n" + '            borderRadius: "2.85rem",'

$outerCount = ([regex]::Matches($content, [regex]::Escape($outerOld))).Count

if ($content.Contains($outerOld) -and $content -notmatch 'borderRadius: "2\.85rem"') {
  $content = $content.Replace($outerOld, $outerNew)
  "Added 2.85rem border radius to main carousel border." | Out-File $report -Append
} else {
  "Main carousel border-radius already present or target not found. Target count: $outerCount" | Out-File $report -Append
}

# Force softer inner form pill edges.
$innerOld = 'border: "1px solid rgba(255,255,255,0.92)",'
$innerNew = 'border: "1px solid rgba(255,255,255,0.92)",' + "`r`n" + '                borderRadius: "2.35rem",'

$innerCount = ([regex]::Matches($content, [regex]::Escape($innerOld))).Count

if ($content.Contains($innerOld) -and $content -notmatch 'borderRadius: "2\.35rem"') {
  $content = $content.Replace($innerOld, $innerNew)
  "Added 2.35rem border radius to inner form pill border." | Out-File $report -Append
} else {
  "Inner form pill border-radius already present or target not found. Target count: $innerCount" | Out-File $report -Append
}

# Force softer side-preview cards too.
$content = $content.Replace('rounded-[2rem]', 'rounded-[2.35rem]')
$content = $content.Replace('rounded-[2.25rem]', 'rounded-[2.6rem]')

"Softened remaining carousel-adjacent rounded classes." | Out-File $report -Append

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
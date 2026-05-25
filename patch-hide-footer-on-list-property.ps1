$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$footer = Join-Path $root "components\Footer.tsx"
$outDir = Join-Path $root "debug-output\mobile-frame"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "hide-footer-on-list-property-$stamp.txt"
$backup = Join-Path $outDir "Footer.before-hide-on-list-property-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-hide-footer-on-list-property-$stamp.txt"

"=== HIDE FOOTER ON LIST PROPERTY PATCH ===" | Out-File $report
"Date: $(Get-Date)" | Out-File $report -Append
"Footer: $footer" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $footer)) {
  "ERROR: components\Footer.tsx not found." | Out-File $report -Append
  notepad $report
  exit
}

Copy-Item $footer $backup -Force
"Backup created: $backup" | Out-File $report -Append
"" | Out-File $report -Append

$content = Get-Content $footer -Raw

# 1. Footer needs to become a client component because it will read pathname.
if ($content -notmatch '^\s*"use client";') {
  $content = '"use client";' + "`r`n`r`n" + $content.TrimStart()
  "Added use client directive." | Out-File $report -Append
} else {
  "Footer already has use client directive." | Out-File $report -Append
}

# 2. Add usePathname import if missing.
if ($content -notmatch 'usePathname') {
  $clientLine = '"use client";' + "`r`n"
  $importLine = 'import { usePathname } from "next/navigation";' + "`r`n"

  if ($content.Contains($clientLine)) {
    $content = $content.Replace($clientLine, $clientLine + "`r`n" + $importLine)
    "Added usePathname import after use client." | Out-File $report -Append
  } else {
    $content = $importLine + $content
    "Added usePathname import at file top." | Out-File $report -Append
  }
} else {
  "usePathname import/reference already exists." | Out-File $report -Append
}

# 3. Add route guard inside Footer component.
if ($content -notmatch 'pathname\?\.startsWith\("/list-property"\)') {
  $functionRegex = New-Object System.Text.RegularExpressions.Regex(
    '(export\s+default\s+function\s+Footer\s*\([^)]*\)\s*\{)',
    [System.Text.RegularExpressions.RegexOptions]::Singleline
  )

  if ($functionRegex.Matches($content).Count -gt 0) {
    $guard = @'
$1
  const pathname = usePathname();

  if (pathname?.startsWith("/list-property")) {
    return null;
  }

'@

    $content = $functionRegex.Replace($content, $guard, 1)
    "Inserted Footer route guard for /list-property." | Out-File $report -Append
  } else {
    "ERROR: Could not find export default function Footer(...). No route guard inserted." | Out-File $report -Append
    [System.IO.File]::WriteAllText($footer, $content, (New-Object System.Text.UTF8Encoding($false)))
    notepad $report
    exit
  }
} else {
  "Footer route guard already exists." | Out-File $report -Append
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($footer, $content, $utf8NoBom)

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
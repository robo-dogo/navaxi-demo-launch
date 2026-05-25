$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "fix-property-use-client-order-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path -LiteralPath $Path) {
    Copy-Item -LiteralPath $Path -Destination "$Path.bak-fix-use-client-order-$stamp" -Force
    Log "BACKUP: $Path.bak-fix-use-client-order-$stamp"
  }
}

function Write-Utf8NoBom {
  param(
    [string]$Path,
    [string]$Content
  )

  $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
}

"FIX PROPERTY use client ORDER" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$files = @(
  (Join-Path $root "app\property\[id]\page.tsx"),
  (Join-Path $root "app\properties\[id]\page.tsx")
)

foreach ($file in $files) {
  if (!(Test-Path -LiteralPath $file)) {
    Log "SKIPPED missing: $file"
    continue
  }

  Backup-File $file

  $content = [System.IO.File]::ReadAllText($file)
  $original = $content

  # Remove BOM/mojibake if it appeared before "use client".
  $content = $content.TrimStart([char]0xFEFF)
  $content = $content -replace '^∩╗┐', ''

  # Remove the direct import inserted into the page.
  # The back button is mounted from app/layout.tsx, so page-level import is not needed.
  $content = [regex]::Replace(
    $content,
    '^\s*import\s+PropertyBackToBrowseButton\s+from\s+["'']@/components/PropertyBackToBrowseButton["''];\s*\r?\n',
    '',
    [System.Text.RegularExpressions.RegexOptions]::Multiline
  )

  # Remove any direct JSX inserted into the property page.
  $content = [regex]::Replace(
    $content,
    '\s*<PropertyBackToBrowseButton\s*/>',
    ''
  )

  # Ensure "use client"; is the first real statement if the file already uses client hooks.
  if ($content -match '"use client";') {
    $content = [regex]::Replace($content, '^\s*("use client";)', '$1', 1)
  } else {
    $content = '"use client";' + "`r`n`r`n" + $content
  }

  # Final safety: if anything still appears before "use client", move directive to top.
  $content = [regex]::Replace($content, '(?s)^\s*(.*?)("use client";)\s*', '"use client";' + "`r`n`r`n", 1)

  if ($content -ne $original) {
    Write-Utf8NoBom -Path $file -Content $content
    Log "PATCHED: cleaned $file"
  } else {
    Log "NO CHANGE: $file"
  }
}

Log ""
Log "SUMMARY"
Log "Removed direct back-button import/JSX from property pages."
Log "Ensured use client is first real line."
Log "Saved files as UTF-8 without BOM."
Log "Back button should still render from app/layout.tsx."

Write-Host ""
Write-Host "Property use client order fix complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-use-client-fix.txt"
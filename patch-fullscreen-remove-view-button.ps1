$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\demo-fullscreen\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.remove-view-button-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

$text = $text.Replace(
'  { href: "/shellpage", label: "View" },
',
""
)

Set-Content -Path $file -Value $text -Encoding UTF8

Write-Host "Removed broken View button from fullscreen menu."
Write-Host "Bot fullscreen remains available."
Write-Host "Backup created:"
Write-Host $backup
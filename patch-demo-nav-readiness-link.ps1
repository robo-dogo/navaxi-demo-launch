$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "components\DemoWorkspaceNav.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.readiness-link-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

if ($text -like '*href: "/demo-readiness"*') {
  Write-Host "Readiness link already exists."
  exit 0
}

$old = '  { href: "/demo-fullscreen", label: "Fullscreen" },'
$new = @'
  { href: "/demo-readiness", label: "Readiness" },
  { href: "/demo-fullscreen", label: "Fullscreen" },
'@

$text = $text.Replace($old, $new)

Set-Content -Path $file -Value $text -Encoding UTF8

Write-Host "Patched DemoWorkspaceNav with Readiness link."
Write-Host "Backup created:"
Write-Host $backup
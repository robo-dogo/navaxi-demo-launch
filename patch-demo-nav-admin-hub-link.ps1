$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "components\DemoWorkspaceNav.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.admin-hub-link-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

if ($text.Contains('href: "/demo-admin-hub"')) {
  Write-Host "Admin Hub link already exists."
  exit 0
}

$needle = '  { href: "/demo-admin", label: "Demo Admin" },'
$replacement = @'
  { href: "/demo-admin-hub", label: "Admin Hub" },
  { href: "/demo-admin", label: "Demo Admin" },
'@

if (-not $text.Contains($needle)) {
  throw "Could not find Demo Admin link in DemoWorkspaceNav. Patch stopped safely."
}

$text = $text.Replace($needle, $replacement)

Set-Content -Path $file -Value $text -Encoding UTF8

Write-Host "Patched DemoWorkspaceNav with Admin Hub link."
Write-Host "Backup created:"
Write-Host $backup
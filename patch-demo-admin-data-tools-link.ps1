$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\demo-admin\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.data-tools-link-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

if ($text -like '*href="/demo-admin-data-tools"*') {
  Write-Host "Data Tools link already exists. No patch needed."
  Write-Host "File checked:"
  Write-Host $file
  exit 0
}

$oldBlock = @'
            <a
              href="/demo-accounts"
              className="rounded-full bg-white px-4 py-2 text-xs font-black text-slate-950 shadow-sm"
            >
              Open Accounts
            </a>
'@

$newBlock = @'
            <a
              href="/demo-accounts"
              className="rounded-full bg-white px-4 py-2 text-xs font-black text-slate-950 shadow-sm"
            >
              Open Accounts
            </a>

            <a
              href="/demo-admin-data-tools"
              className="rounded-full bg-amber-300 px-4 py-2 text-xs font-black text-slate-950 shadow-sm"
            >
              Open Data Tools
            </a>
'@

if ($text -notlike "*Open Accounts*") {
  throw "Could not find Open Accounts link block. Patch stopped safely."
}

$text = $text.Replace($oldBlock, $newBlock)

Set-Content -Path $file -Value $text -Encoding UTF8

Write-Host "Patched app\demo-admin\page.tsx"
Write-Host "Added Open Data Tools link."
Write-Host "Backup created:"
Write-Host $backup
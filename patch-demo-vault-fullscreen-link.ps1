$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\demo-vault\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.fullscreen-link-fix-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

if ($text -like '*href="/demo-fullscreen"*') {
  Write-Host "Fullscreen Workspace link already exists in demo-vault. No patch needed."
  exit 0
}

$linkBlock = @'

            <a
              href="/demo-fullscreen"
              className="rounded-full bg-emerald-300 px-4 py-2 text-xs font-black text-slate-950 shadow-sm"
            >
              Fullscreen Workspace
            </a>
'@

$pattern = '(?s)(<a\s+href="/demo-admin".*?</a>)'

if ([regex]::IsMatch($text, $pattern)) {
  $text = [regex]::Replace($text, $pattern, ('$1' + $linkBlock), 1)
} else {
  $fallbackPattern = '(?s)(<a\s+href="/demo-listing".*?</a>)'

  if ([regex]::IsMatch($text, $fallbackPattern)) {
    $text = [regex]::Replace($text, $fallbackPattern, ('$1' + $linkBlock), 1)
  } else {
    throw "Could not find demo-admin or demo-listing link in demo-vault. Patch stopped safely."
  }
}

Set-Content -Path $file -Value $text -Encoding UTF8

Write-Host "Patched app\demo-vault\page.tsx"
Write-Host "Added Fullscreen Workspace link."
Write-Host "Backup created:"
Write-Host $backup
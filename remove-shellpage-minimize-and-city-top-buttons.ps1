$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.remove-minimize-city-top-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

# 1. Remove the text Minimize button block.
$minimizePattern = '(?s)<div className="min-w-0">\s*<button\s+type="button"\s+onClick=\{\(\) => setIsOpen\(false\)\}\s+className="rounded-lg bg-sky-200 px-3 py-2 text-\[10px\] font-black uppercase tracking-\[0\.14em\] text-slate-950 shadow-sm">\s*Minimize\s*</button>\s*</div>'

if ([regex]::IsMatch($text, $minimizePattern)) {
  $text = [regex]::Replace($text, $minimizePattern, '<div className="min-w-0" />', 1)
  Write-Host "Removed text Minimize button."
} else {
  Write-Host "Text Minimize button block not found."
}

# 2. Remove the chatbot top Choose City-only block.
$cityTopPattern = '(?s)<div className="relative flex justify-end gap-1\.5">\s*<button\s+type="button"\s+onClick=\{\(\) => setIsCitySelectorOpen\(\(current\) => !current\)\}\s+className="rounded-lg bg-emerald-300 px-2\.5 py-1\.5 text-\[10px\] font-black text-slate-950 transition active:scale-95">\s*Choose City\s*</button>\s*</div>'

if ([regex]::IsMatch($text, $cityTopPattern)) {
  $text = [regex]::Replace($text, $cityTopPattern, '<div className="relative flex justify-end gap-1.5" />', 1)
  Write-Host "Removed chatbot top Choose City block."
} else {
  Write-Host "Chatbot top Choose City block not found."
}

Set-Content -Path $file -Value $text -Encoding UTF8

Write-Host "Done."
Write-Host "Backup created:"
Write-Host $backup
$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\demo-fullscreen\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.scroll-click-fix-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

# Remove broad pointer-events blocking for business/icon classes.
$text = $text.Replace(
@'
        body.navaxi-demo-fullscreen-active .fullscreen-shell-standard [class*="business"],
        body.navaxi-demo-fullscreen-active .fullscreen-shell-standard [class*="Business"] {
          pointer-events: none;
        }

'@,
""
)

# Let the fullscreen content itself be the scroll container instead of locking it.
$text = $text.Replace(
  'className="fullscreen-shell-standard h-[100dvh] w-screen overflow-hidden bg-[#090313]"',
  'className="fullscreen-shell-standard h-[100dvh] w-screen overflow-y-auto overflow-x-hidden overscroll-contain bg-[#090313]"'
)

# Make sure the inner ShellPage can receive normal clicks.
$text = $text.Replace(
  '<ShellPage />',
  '<div className="min-h-[100dvh] w-full pointer-events-auto"><ShellPage /></div>'
)

Set-Content -Path $file -Value $text -Encoding UTF8

Write-Host "Patched /demo-fullscreen regular page scroll/click behavior."
Write-Host "Backup created:"
Write-Host $backup
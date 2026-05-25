$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\app\list-property\page.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (!(Test-Path $file)) {
  Write-Host "List property page not found:"
  Write-Host $file
  exit 1
}

Copy-Item $file "$backupDir\list-property.before-glass-slab-visibility-fix-$timestamp.tsx" -Force

$content = Get-Content $file -Raw

# 1. Give the slab carousel viewport a real visible height.
$content = $content.Replace(
  '<section className="relative flex-1 overflow-hidden">',
  '<section className="relative h-[calc(100svh-22.5rem)] min-h-[31rem] overflow-hidden rounded-[2.25rem] md:h-[calc(100svh-23rem)] md:min-h-[34rem] lg:h-[calc(100vh-16.5rem)] lg:min-h-[34rem]">'
)

# 2. Make the outer slide wrapper fill the viewport clearly.
$content = $content.Replace(
  'className={`absolute inset-0 transition-all duration-500 ease-out ${positionClass}`}',
  'className={`absolute inset-0 h-full w-full transition-all duration-500 ease-out ${positionClass}`}'
)

# 3. Make the glass slab visually obvious, while still elegant.
$content = $content.Replace(
  'className="relative h-full overflow-hidden rounded-[2.1rem] border border-white/70 bg-white/62 shadow-2xl ring-1 ring-slate-200/60 backdrop-blur-2xl dark:border-white/10 dark:bg-white/7 dark:ring-white/10"',
  'className="relative h-full overflow-hidden rounded-[2.1rem] border border-white/80 bg-white/78 shadow-2xl shadow-slate-400/20 ring-2 ring-blue-300/35 backdrop-blur-2xl dark:border-white/15 dark:bg-slate-900/78 dark:shadow-black/40 dark:ring-violet-400/25"'
)

# 4. Add stronger crystal light/shadow inside the slab.
$content = $content.Replace(
  'className="pointer-events-none absolute inset-0 bg-[radial-gradient(circle_at_18%_12%,rgba(255,255,255,0.92),transparent_28%),linear-gradient(135deg,rgba(255,255,255,0.38),rgba(255,255,255,0.06))] dark:bg-[radial-gradient(circle_at_18%_12%,rgba(255,255,255,0.16),transparent_30%),linear-gradient(135deg,rgba(255,255,255,0.08),rgba(255,255,255,0.02))]"',
  'className="pointer-events-none absolute inset-0 bg-[radial-gradient(circle_at_16%_10%,rgba(255,255,255,0.98),transparent_24%),radial-gradient(circle_at_86%_18%,rgba(99,102,241,0.18),transparent_28%),linear-gradient(135deg,rgba(255,255,255,0.55),rgba(255,255,255,0.12)_45%,rgba(59,130,246,0.08))] dark:bg-[radial-gradient(circle_at_16%_10%,rgba(255,255,255,0.18),transparent_26%),radial-gradient(circle_at_86%_18%,rgba(139,92,246,0.22),transparent_28%),linear-gradient(135deg,rgba(255,255,255,0.09),rgba(255,255,255,0.02)_45%,rgba(59,130,246,0.10))]"'
)

# 5. Give content enough readable space inside the slab.
$content = $content.Replace(
  '<div className="relative h-full overflow-y-auto p-4 md:p-6">{children}</div>',
  '<div className="relative h-full overflow-y-auto p-4 md:p-6 lg:p-7">{children}</div>'
)

Set-Content -Path $file -Value $content -Encoding UTF8

Write-Host ""
Write-Host "Glass slab visibility fix complete."
Write-Host "Updated:"
Write-Host $file
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir
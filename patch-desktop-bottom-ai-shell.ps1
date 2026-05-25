$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$pageFile = "$project\app\page.tsx"
$backupDir = "$project\debug-output\backups"
$debugDir = "$project\debug-output"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
New-Item -ItemType Directory -Path $debugDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (Test-Path $pageFile) {
  Copy-Item $pageFile "$backupDir\page.before-desktop-bottom-ai-shell-$timestamp.tsx" -Force
}

$page = Get-Content $pageFile -Raw
$warnings = @()

# ------------------------------------------------------------
# 1. Desktop AI shell goes to bottom.
#    Mobile/tablet remains top shell.
# ------------------------------------------------------------

$page2 = [regex]::Replace(
  $page,
  '<section className="fixed inset-x-0 top-\[[^\]]+\] z-40 mx-auto w-full px-3[^"]*">',
  '<section className="fixed inset-x-0 top-[3.55rem] z-40 mx-auto w-full px-3 lg:top-auto lg:bottom-4 lg:px-6">'
)

if ($page2 -eq $page) {
  $warnings += "AI shell section class replacement did not match."
} else {
  $page = $page2
}

# ------------------------------------------------------------
# 2. Desktop open chat should expand upward from bottom.
#    Keep mobile/tablet size untouched; add lg overrides only.
# ------------------------------------------------------------

$page = $page.Replace(
  'max-h-[calc(100svh-8.35rem)] flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white md:min-h-[calc(100svh-10.65rem)] md:max-h-[calc(100svh-7.55rem)]',
  'max-h-[calc(100svh-8.35rem)] flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white md:min-h-[calc(100svh-10.65rem)] md:max-h-[calc(100svh-7.55rem)] lg:min-h-[calc(100svh-8.25rem)] lg:max-h-[calc(100svh-8.25rem)]'
)

# ------------------------------------------------------------
# 3. Desktop content spacer:
#    Desktop feed starts below navbar, not below top chatbot.
#    Prompt is now fixed at bottom.
# ------------------------------------------------------------

$page2 = [regex]::Replace(
  $page,
  'className=\{isChatOpen \? "h-\[calc\(100svh-4rem\)\] md:h-\[calc\(100svh-3\.5rem\)\]" : "h-\[[^"]+\]([^"]*)"\}',
  'className={isChatOpen ? "h-[calc(100svh-4rem)] md:h-[calc(100svh-3.5rem)] lg:h-24" : "h-[8.6rem] sm:h-[8.95rem] md:h-36 lg:h-24"}'
)

if ($page2 -eq $page) {
  $warnings += "Spacer replacement did not match."
} else {
  $page = $page2
}

# ------------------------------------------------------------
# 4. Main gets desktop bottom padding so feed does not hide behind prompt.
# ------------------------------------------------------------

$page = $page.Replace(
  'min-h-screen overflow-x-hidden bg-[#f8fafc] pb-28 text-slate-950 dark:bg-slate-950 dark:text-white md:pb-0',
  'min-h-screen overflow-x-hidden bg-[#f8fafc] pb-28 text-slate-950 dark:bg-slate-950 dark:text-white md:pb-0 lg:pb-44'
)

$page = $page.Replace(
  'min-h-screen overflow-x-hidden bg-slate-50 pb-28 text-slate-950 dark:bg-slate-950 dark:text-white md:pb-0',
  'min-h-screen overflow-x-hidden bg-[#f8fafc] pb-28 text-slate-950 dark:bg-slate-950 dark:text-white md:pb-0 lg:pb-44'
)

# ------------------------------------------------------------
# 5. Universal square image tiles.
#    Mobile/tablet/desktop all use square image language.
# ------------------------------------------------------------

$page2 = [regex]::Replace(
  $page,
  'className="group relative aspect-square overflow-hidden bg-slate-200 focus:outline-none[^"]*"',
  'className="group relative aspect-square overflow-hidden bg-slate-200 focus:outline-none"'
)

if ($page2 -eq $page) {
  $warnings += "PropertyPhotoTileCard class replacement may not have matched."
} else {
  $page = $page2
}

# ------------------------------------------------------------
# 6. Desktop grid density: 5 columns.
# ------------------------------------------------------------

$page = $page.Replace(
  'className="grid grid-cols-3 gap-[2px] sm:gap-[6px] lg:gap-2"',
  'className="grid grid-cols-3 gap-[2px] sm:gap-[6px] lg:grid-cols-5 lg:gap-2"'
)

# Fallback if current grid class differs slightly.
$page = $page.Replace(
  'className="grid grid-cols-3 gap-[2px] sm:gap-[6px]"',
  'className="grid grid-cols-3 gap-[2px] sm:gap-[6px] lg:grid-cols-5 lg:gap-2"'
)

# ------------------------------------------------------------
# 7. Property section: keep background seamless and tighten origin.
# ------------------------------------------------------------

$page2 = [regex]::Replace(
  $page,
  '<section id="properties" className="relative z-0 mx-auto max-w-7xl scroll-mt-40 px-4 pb-16[^"]*">',
  '<section id="properties" className="relative z-0 mx-auto max-w-7xl scroll-mt-40 px-4 pb-16 pt-[6px] md:px-6 lg:pt-0">'
)

if ($page2 -eq $page) {
  $warnings += "Property section class replacement did not match."
} else {
  $page = $page2
}

# ------------------------------------------------------------
# 8. If warnings happen, save them.
# ------------------------------------------------------------

if ($warnings.Count -gt 0) {
  $warnings | Out-File "$debugDir\patch-desktop-bottom-ai-shell-warnings.txt"
  Write-Host ""
  Write-Host "Warnings saved to:"
  Write-Host "$debugDir\patch-desktop-bottom-ai-shell-warnings.txt"
}

Set-Content -Path $pageFile -Value $page -Encoding UTF8

Write-Host ""
Write-Host "Desktop bottom AI shell patch complete."
Write-Host "Updated:"
Write-Host $pageFile
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir
$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$pageFile = "$project\app\page.tsx"
$navbarFile = "$project\components\Navbar.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (Test-Path $pageFile) {
  Copy-Item $pageFile "$backupDir\page.before-platform-shell-polish-$timestamp.tsx" -Force
}

if (Test-Path $navbarFile) {
  Copy-Item $navbarFile "$backupDir\Navbar.before-platform-shell-polish-$timestamp.tsx" -Force
}

$page = Get-Content $pageFile -Raw
$navbar = Get-Content $navbarFile -Raw

# ------------------------------------------------------------
# 1. Make navbar transparent so controls feel like floating app icons.
# ------------------------------------------------------------

$navbar = $navbar.Replace(
  'border-b border-white/20 bg-white/60 shadow-sm backdrop-blur-xl dark:border-white/10 dark:bg-slate-950/60',
  'bg-transparent shadow-none'
)

$navbar = $navbar.Replace(
  'border-b border-slate-200 bg-white/95 shadow-sm backdrop-blur dark:border-white/10 dark:bg-slate-950/95',
  'bg-transparent shadow-none'
)

# ------------------------------------------------------------
# 2. Replace rainbow border with blue/violet AI illumination.
# ------------------------------------------------------------

$page = $page.Replace(
  'linear-gradient(135deg,#ef4444 0%,#f97316 13%,#eab308 26%,#22c55e 39%,#06b6d4 52%,#3b82f6 65%,#8b5cf6 78%,#ec4899 91%,#ef4444 100%)',
  'linear-gradient(135deg,#38bdf8 0%,#60a5fa 18%,#3b82f6 36%,#6366f1 54%,#8b5cf6 72%,#a855f7 88%,#38bdf8 100%)'
)

# ------------------------------------------------------------
# 3. Reduce navbar-chat spacing and slightly lengthen mobile chatbot.
#    Desktop behavior/size is preserved.
# ------------------------------------------------------------

$page = $page.Replace(
  'fixed inset-x-0 top-[5.15rem] z-40 mx-auto w-full px-3 md:top-[6.35rem] md:px-6',
  'fixed inset-x-0 top-[4.65rem] z-40 mx-auto w-full px-3 md:top-[5.7rem] md:px-6'
)

$page = $page.Replace(
  'max-h-[calc(100svh-10.1rem)] flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white md:min-h-[calc(100svh-11rem)] md:max-h-[calc(100svh-8rem)]',
  'max-h-[calc(100svh-9.25rem)] flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white md:min-h-[calc(100svh-11rem)] md:max-h-[calc(100svh-8rem)]'
)

# ------------------------------------------------------------
# 4. Remove switch from prompt bar.
# ------------------------------------------------------------

$page = $page.Replace(
  '        <TinyLeverSwitch isOn={isChatOpen} onClick={toggleChatOpen} />' + "`r`n`r`n",
  ''
)

$page = $page.Replace(
  '        <TinyLeverSwitch isOn={isChatOpen} onClick={toggleChatOpen} />' + "`n`n",
  ''
)

# Keep unused legacy switch harmless if still present.
$page = $page.Replace('bg-red-500 shadow-red-500/40', 'bg-amber-400 shadow-amber-400/40')

# ------------------------------------------------------------
# 5. Add platform-wide AI state button below prompt bar.
# ------------------------------------------------------------

$aiToggleComponent = @'
function AIPortalToggle({
  isOpen,
  onToggle,
}: {
  isOpen: boolean;
  onToggle: () => void;
}) {
  return (
    <div className="grid grid-cols-[1fr_auto_1fr] items-center gap-2 px-1 pt-2">
      <div className="h-px rounded-full bg-white/10" />

      <button
        type="button"
        onClick={onToggle}
        className={`touch-manipulation rounded-full px-4 py-2 text-xs font-black shadow-lg transition active:scale-95 ${
          isOpen
            ? "bg-gradient-to-r from-emerald-300 via-emerald-500 to-teal-500 text-slate-950 shadow-emerald-500/25"
            : "bg-gradient-to-r from-amber-200 via-yellow-300 to-orange-300 text-slate-950 shadow-yellow-400/25"
        }`}
      >
        <span className="inline-flex items-center gap-2">
          <span
            className={`h-2 w-2 rounded-full ${
              isOpen
                ? "bg-emerald-950 shadow-[0_0_14px_rgba(6,95,70,0.9)]"
                : "bg-orange-700 shadow-[0_0_14px_rgba(194,65,12,0.8)]"
            }`}
          />
          {isOpen ? "AI Activated" : "AI Minimized"}
        </span>
      </button>

      <div className="h-px rounded-full bg-white/10" />
    </div>
  );
}

'@

$page = $page.Replace(
  'function PropertyTileCard({ property }: { property: Property }) {',
  $aiToggleComponent + 'function PropertyTileCard({ property }: { property: Property }) {'
)

# ------------------------------------------------------------
# 6. Place AI state button below composer in both open and minimized states.
# ------------------------------------------------------------

$page = $page.Replace(
  @'
                  {composer}

                  {activeThread?.messages.length > 0 && (
'@,
  @'
                  {composer}

                  <AIPortalToggle isOpen={isChatOpen} onToggle={toggleChatOpen} />

                  {activeThread?.messages.length > 0 && (
'@
)

$page = $page.Replace(
  @'
              <div className="rounded-[1.72rem] bg-slate-950 p-2">
                {composer}
              </div>
'@,
  @'
              <div className="rounded-[1.72rem] bg-slate-950 p-2">
                {composer}
                <AIPortalToggle isOpen={isChatOpen} onToggle={toggleChatOpen} />
              </div>
'@
)

# ------------------------------------------------------------
# 7. Since the active button takes vertical space, keep the full chat body
#    balanced without changing desktop width or main proportions.
# ------------------------------------------------------------

$page = $page.Replace(
  'flex min-h-[calc(100svh-18rem)] flex-1 overflow-y-auto px-2 py-4 md:min-h-[calc(100svh-20rem)] md:px-4',
  'flex min-h-[calc(100svh-18.75rem)] flex-1 overflow-y-auto px-2 py-4 md:min-h-[calc(100svh-20.5rem)] md:px-4'
)

Set-Content -Path $pageFile -Value $page -Encoding UTF8
Set-Content -Path $navbarFile -Value $navbar -Encoding UTF8

Write-Host ""
Write-Host "Platform shell polish patch complete."
Write-Host "Updated:"
Write-Host $pageFile
Write-Host $navbarFile
Write-Host ""
Write-Host "Backups saved in:"
Write-Host $backupDir
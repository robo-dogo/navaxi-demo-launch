$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\app\page.tsx"
$backupDir = "$project\debug-output\backups"
$debugDir = "$project\debug-output"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
New-Item -ItemType Directory -Path $debugDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (Test-Path $file) {
  Copy-Item $file "$backupDir\page.before-mobile-shell-controls-$timestamp.tsx" -Force
}

$content = Get-Content $file -Raw
$warnings = @()

# ------------------------------------------------------------
# 1. Replace AIPortalToggle with centered AI status + right-side icons.
# ------------------------------------------------------------

$newAIPortalToggle = @'
function AIPortalToggle({
  isOpen,
  onToggle,
  listingView,
  onListingViewChange,
  showClear,
  onClear,
}: {
  isOpen: boolean;
  onToggle: () => void;
  listingView: ListingView;
  onListingViewChange: (view: ListingView) => void;
  showClear: boolean;
  onClear: () => void;
}) {
  return (
    <div className="grid grid-cols-[1fr_auto_1fr] items-center gap-2 px-1 pb-[2px] pt-[3px]">
      <div className="min-w-0" />

      <button
        type="button"
        onClick={onToggle}
        className={`touch-manipulation rounded-full px-3 py-[4px] text-[10.5px] font-black leading-none shadow-md transition active:scale-95 ${
          isOpen
            ? "bg-gradient-to-r from-emerald-300 via-emerald-500 to-teal-500 text-slate-950 shadow-emerald-500/20"
            : "bg-gradient-to-r from-amber-200 via-yellow-300 to-orange-300 text-slate-950 shadow-yellow-400/20"
        }`}
      >
        <span className="inline-flex items-center gap-1.5">
          <span
            className={`h-1.5 w-1.5 rounded-full ${
              isOpen
                ? "bg-emerald-950 shadow-[0_0_10px_rgba(6,95,70,0.85)]"
                : "bg-orange-700 shadow-[0_0_10px_rgba(194,65,12,0.75)]"
            }`}
          />
          {isOpen ? "AI ACTIVATED" : "AI ON STANDBY"}
        </span>
      </button>

      <div className="flex min-w-0 justify-end gap-1">
        {showClear && (
          <button
            type="button"
            onClick={onClear}
            className="grid h-8 w-8 place-items-center rounded-full bg-white/10 text-xs font-black text-white ring-1 ring-white/15 transition hover:bg-white/20 active:scale-95"
            aria-label="Clear chat"
            title="Clear chat"
          >
            x
          </button>
        )}

        <div className="inline-flex h-8 min-w-[5.75rem] items-center justify-center rounded-full bg-white/10 p-1 ring-1 ring-white/15">
          <button
            type="button"
            onClick={() => onListingViewChange("tiles")}
            className={`grid h-6 flex-1 place-items-center rounded-full text-sm font-black transition ${
              listingView === "tiles"
                ? "bg-white/20 text-white shadow-sm"
                : "text-white/70 hover:text-white"
            }`}
            aria-label="Tiles view"
            title="Tiles view"
          >
            {"\u25A6"}
          </button>

          <button
            type="button"
            onClick={() => onListingViewChange("basic")}
            className={`grid h-6 flex-1 place-items-center rounded-full text-sm font-black transition ${
              listingView === "basic"
                ? "bg-white/20 text-white shadow-sm"
                : "text-white/70 hover:text-white"
            }`}
            aria-label="Basic view"
            title="Basic view"
          >
            {"\u2630"}
          </button>
        </div>
      </div>
    </div>
  );
}
'@

$content2 = [regex]::Replace(
  $content,
  'function AIPortalToggle\(\{[\s\S]*?\n\}\r?\n\r?\nfunction PropertyPhotoTileCard',
  $newAIPortalToggle + "`r`n`r`nfunction PropertyPhotoTileCard"
)

if ($content2 -eq $content) {
  $warnings += "AIPortalToggle replacement did not match."
} else {
  $content = $content2
}

# ------------------------------------------------------------
# 2. Replace AIPortalToggle usages with listing-view + clear props.
# ------------------------------------------------------------

$content = $content.Replace(
  '<AIPortalToggle isOpen={isChatOpen} onToggle={toggleChatOpen} />',
  '<AIPortalToggle isOpen={isChatOpen} onToggle={toggleChatOpen} listingView={listingView} onListingViewChange={setListingView} showClear={Boolean(activeThread?.messages.length)} onClear={clearCurrentThread} />'
)

# ------------------------------------------------------------
# 3. Remove old separate Clear button under the AI toggle.
# ------------------------------------------------------------

$content2 = [regex]::Replace(
  $content,
  '\s*\{activeThread\?\.messages\.length > 0 && \(\s*<div className="mt-1 flex justify-end">[\s\S]*?</div>\s*\)\}',
  ''
)

if ($content2 -eq $content) {
  $warnings += "Old separate Clear button block may not have matched. If duplicate Clear appears, upload page.tsx."
} else {
  $content = $content2
}

# ------------------------------------------------------------
# 4. Remove old Tiles/Basic control from listings area.
# ------------------------------------------------------------

$content2 = [regex]::Replace(
  $content,
  '\s*<div className="mb-4 flex justify-start">\s*<div className="inline-flex rounded-full border border-slate-200 bg-white p-1 shadow-sm dark:border-white/10 dark:bg-white/5">[\s\S]*?</div>\s*</div>',
  ''
)

if ($content2 -eq $content) {
  $warnings += "Old Tiles/Basic listing-area control may not have matched."
} else {
  $content = $content2
}

# ------------------------------------------------------------
# 5. Reduce minimized prompt-to-grid spacing.
# ------------------------------------------------------------

$content = [regex]::Replace(
  $content,
  'className=\{isChatOpen \? "h-\[calc\(100svh-4rem\)\] md:h-\[calc\(100svh-3\.5rem\)\]" : "h-\[[^"]+\] md:h-[^"]+"\}',
  'className={isChatOpen ? "h-[calc(100svh-4rem)] md:h-[calc(100svh-3.5rem)]" : "h-[8.1rem] md:h-32"}'
)

# ------------------------------------------------------------
# 6. Reduce listing section top padding now that control moved.
# ------------------------------------------------------------

$content = $content.Replace(
  '<section id="properties" className="relative z-0 mx-auto max-w-7xl scroll-mt-40 px-4 pb-16 pt-2 md:px-6 md:pt-4">',
  '<section id="properties" className="relative z-0 mx-auto max-w-7xl scroll-mt-40 px-4 pb-16 pt-1 md:px-6 md:pt-2">'
)

if ($warnings.Count -gt 0) {
  $warnings | Out-File "$debugDir\patch-mobile-shell-controls-warnings.txt"
  Write-Host ""
  Write-Host "Warnings saved to:"
  Write-Host "$debugDir\patch-mobile-shell-controls-warnings.txt"
}

Set-Content -Path $file -Value $content -Encoding UTF8

Write-Host ""
Write-Host "Mobile shell controls patch complete."
Write-Host "Updated:"
Write-Host $file
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir
$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.shell-browse-chatbot-polish-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

# ============================================================
# 1. Regular website shell framing:
# hide the "Shellpage canvas / Regular website preview area" intro
# when browse mode is active.
# ============================================================

$text = $text.Replace(
  'const isCanvasImmersive =
    ["detail", "regularDetail"].includes(activeMode) || isBrowseBasicMode;',
  'const isCanvasImmersive =
    ["browse", "detail", "regularDetail"].includes(activeMode) || isBrowseBasicMode;'
)

# ============================================================
# 2. Regular browse page:
# replace the big text header with only listing count above grid.
# ============================================================

$oldRegularBrowseHeader = @'
          <div className="flex flex-wrap items-end justify-between gap-3">
            <div>
              <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                Regular browse page
              </p>
              <h2 className="mt-1 text-2xl font-black tracking-tight text-slate-950">
                Property feed outside the AI shell
              </h2>
              <p className="mt-2 text-sm font-semibold text-slate-500">
                Demo listings posted from AI List appear here first.
              </p>
            </div>
            <span className="rounded-full bg-slate-950 px-4 py-2 text-xs font-black text-white">
              {combinedProperties.length} listings
            </span>
          </div>
'@

$newRegularBrowseHeader = @'
          <div className="flex items-center justify-end">
            <span className="rounded-full bg-slate-950 px-3 py-1.5 text-[11px] font-black text-white">
              {visibleProperties.length} listings
            </span>
          </div>
'@

if ($text.Contains($oldRegularBrowseHeader)) {
  $text = $text.Replace($oldRegularBrowseHeader, $newRegularBrowseHeader)
} else {
  Write-Host "Regular browse header exact block not found. Skipped that block."
}

# ============================================================
# 3. Chatbot Browse header:
# compress Navaxi Browse / Instagram-style grid / Post / Clear demo into a snug 2-line top bar.
# ============================================================

$oldChatbotBrowseHeader = @'
    return (
      <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-3">
        <div className="shrink-0 rounded-[1.35rem] bg-white/8 p-3 ring-1 ring-white/10">
          <div className="flex flex-wrap items-start justify-between gap-3">
            <div>
              <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-300">
                Navaxi Browse
              </p>
              <h2 className="mt-1 text-lg font-black text-white">
                Instagram-style property grid
              </h2>
              <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
                Central shared listings, local demo listings, and city filtering work together. Tap a tile to open Detail.
              </p>
            </div>

            <div className="flex gap-2">
              <button
                type="button"
                onClick={() => setActiveMode("listing")}
                className="rounded-full bg-emerald-300 px-3 py-2 text-xs font-black text-slate-950 transition active:scale-95"
              >
                Post
              </button>

              {demoListings.length > 0 && (
                <button
                  type="button"
                  onClick={() => {
                    setDemoListings([]);
                    setDemoListingSuccess("");
                  }}
                  className="rounded-full bg-white/10 px-3 py-2 text-xs font-black text-white transition hover:bg-white/15 active:scale-95"
                >
                  Clear demo
                </button>
              )}
            </div>
          </div>
        </div>

        <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
'@

$newChatbotBrowseHeader = @'
    return (
      <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-2">
        <div className="shrink-0 rounded-xl bg-sky-200/95 p-2 text-slate-950 ring-1 ring-sky-100">
          <div className="flex items-center justify-between gap-2">
            <div className="min-w-0">
              <p className="truncate text-[10px] font-black uppercase tracking-[0.16em] text-slate-700">
                Navaxi Browse · Property Grid
              </p>
              <p className="mt-0.5 truncate text-[10px] font-bold text-slate-600">
                {visibleProperties.length} listings · tap a tile for Detail
              </p>
            </div>

            <div className="flex shrink-0 gap-1.5">
              <button
                type="button"
                onClick={() => setActiveMode("listing")}
                className="rounded-lg bg-emerald-300 px-2.5 py-1.5 text-[10px] font-black text-slate-950 transition active:scale-95"
              >
                Post
              </button>

              {demoListings.length > 0 && (
                <button
                  type="button"
                  onClick={() => {
                    setDemoListings([]);
                    setDemoListingSuccess("");
                  }}
                  className="rounded-lg bg-slate-950 px-2.5 py-1.5 text-[10px] font-black text-white transition active:scale-95"
                >
                  Clear
                </button>
              )}
            </div>
          </div>
        </div>

        <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
'@

if ($text.Contains($oldChatbotBrowseHeader)) {
  $text = $text.Replace($oldChatbotBrowseHeader, $newChatbotBrowseHeader)
} else {
  Write-Host "Chatbot browse header exact block not found. Skipped that block."
}

# ============================================================
# 4. Remove / replace corrupted verified badge text.
# This catches the visible corrupted "'ace" style bug and corrupted check symbols.
# ============================================================

$text = $text.Replace('"''ace"', '"✓"')
$text = $text.Replace("'ace", "✓")
$text = $text.Replace("âœ…", "✓")
$text = $text.Replace("âœ“", "✓")

# If there are literal corrupted badge labels in JSX text nodes, make them safe.
$text = $text.Replace(">''ace<", ">✓<")
$text = $text.Replace(">'ace<", ">✓<")
$text = $text.Replace(">ace<", ">✓<")

# ============================================================
# 5. Photo-grid bottom-left area text:
# keep overlay but align text left as standard.
# ============================================================

$text = $text.Replace(
  'className="absolute bottom-0 left-0 z-20 max-w-[82%] rounded-tr-xl bg-slate-950/55 px-1.5 py-1 shadow-[0_2px_8px_rgba(0,0,0,0.45)] backdrop-blur-[1px]"',
  'className="absolute bottom-0 left-0 z-20 max-w-[82%] rounded-tr-xl bg-slate-950/55 px-1.5 py-1 text-left shadow-[0_2px_8px_rgba(0,0,0,0.45)] backdrop-blur-[1px]"'
)

$text = $text.Replace(
  'className="line-clamp-1 text-[9px] font-black leading-none text-white/85 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]"',
  'className="line-clamp-1 text-left text-[9px] font-black leading-none text-white/85 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]"'
)

# ============================================================
# 6. Light sky-blue default for chatbot browse header/container area.
# This is intentionally scoped to the Browse header first to avoid breaking shell internals.
# ============================================================

$text = $text.Replace(
  'bg-white/8 p-3 ring-1 ring-white/10',
  'bg-sky-200/95 p-2 text-slate-950 ring-1 ring-sky-100'
)

Set-Content -Path $file -Value $text -Encoding UTF8

Write-Host "Patched shellpage browse/chatbot UI polish."
Write-Host "Backup created:"
Write-Host $backup
Write-Host ""
Write-Host "Check:"
Write-Host "1. Regular website browse shows only listing count above grid."
Write-Host "2. Photo-grid verified badge no longer shows corrupted text."
Write-Host "3. Area sq.ft text aligns left."
Write-Host "4. Chatbot Browse top section is compressed."
Write-Host "5. Chatbot Browse header is sky blue."
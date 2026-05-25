$ErrorActionPreference = "Stop"

$root = Get-Location
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupDir = Join-Path $outDir "backup-public-ai-promptbar-lock-v2-$stamp"
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null

$shellFile = Join-Path $root "components\PublicAIShell.tsx"
$buildOut = Join-Path $outDir "public-ai-promptbar-lock-v2-build-$stamp.txt"

Copy-Item -LiteralPath $shellFile -Destination (Join-Path $backupDir "PublicAIShell.tsx")

$content = Get-Content -LiteralPath $shellFile -Raw

# ------------------------------------------------------------
# 1) Lock the open chatbot frame height.
#    The form/listing payload must never determine shell position/height.
# ------------------------------------------------------------
$content = [regex]::Replace(
  $content,
  '<div className="[^"]*bg-slate-950[^"]*text-white[^"]*">',
  '<div className="relative flex h-[calc(100svh-7.5rem)] max-h-[calc(100svh-7.5rem)] w-full max-w-full flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white md:h-[calc(100svh-8rem)] md:max-h-[calc(100svh-8rem)] lg:h-[calc(100svh-8.25rem)] lg:max-h-[calc(100svh-8.25rem)]">',
  1
)

# ------------------------------------------------------------
# 2) Lock the middle content area.
#    Content can scroll internally, but cannot stretch/push chatbot.
# ------------------------------------------------------------
$content = [regex]::Replace(
  $content,
  '<div className="flex [^"]*flex-1[^"]*overflow-[^"]*px-2[^"]*">',
  '<div className="flex min-h-0 flex-1 overflow-hidden px-2 py-3 md:px-4 md:py-4">',
  1
)

# ------------------------------------------------------------
# 3) Ensure Listing Form is internal scroll only.
# ------------------------------------------------------------
$content = $content.Replace(
  '<div className="listing-form-shell-panel h-full min-h-0 w-full overflow-hidden rounded-[1.35rem] bg-white/5 p-1.5 ring-1 ring-white/10 md:p-2">
                    {listingJourney}
                  </div>',
  '<div className="listing-form-shell-panel h-full min-h-0 w-full overflow-hidden rounded-[1.35rem] bg-white/5 p-1.5 ring-1 ring-white/10 md:p-2">
                    <div className="h-full min-h-0 w-full overflow-y-auto overscroll-contain">
                      {listingJourney}
                    </div>
                  </div>'
)

# If previous patch already added wrapper, avoid double wrapper.
$content = $content.Replace(
  '<div className="h-full min-h-0 w-full overflow-y-auto overscroll-contain">
                      <div className="h-full min-h-0 w-full overflow-y-auto overscroll-contain">
                      {listingJourney}
                    </div>
                    </div>',
  '<div className="h-full min-h-0 w-full overflow-y-auto overscroll-contain">
                      {listingJourney}
                    </div>'
)

# ------------------------------------------------------------
# 4) Replace composer only.
# ------------------------------------------------------------
$composerPattern = '(?s)  const composer = \(\s*<form.*?\n  \);\s*\n\s*return \('

$newComposer = @'
  const composer = (
    <form onSubmit={handleSubmit} className="w-full max-w-full">
      <div
        className="w-full rounded-[1.65rem] p-[2px] shadow-2xl"
        style={{
          background:
            "linear-gradient(135deg,#38bdf8 0%,#60a5fa 18%,#3b82f6 36%,#6366f1 54%,#8b5cf6 72%,#a855f7 88%,#38bdf8 100%)",
        }}
      >
        <div className="flex min-h-[3.45rem] w-full max-w-full items-center gap-1.5 rounded-[1.48rem] bg-white px-1.5 py-1.5 text-slate-950 shadow-[0_18px_44px_rgba(15,23,42,0.24)] backdrop-blur-xl md:gap-2 md:px-2">
          <button
            type="button"
            onClick={() => setIsOpen((current) => !current)}
            className={`grid h-8 w-8 shrink-0 place-items-center rounded-full shadow-md transition active:scale-95 md:h-9 md:w-9 ${
              isOpen
                ? "bg-gradient-to-br from-emerald-200 via-emerald-400 to-teal-500 shadow-emerald-500/30"
                : "bg-gradient-to-br from-amber-200 via-yellow-300 to-orange-300 shadow-yellow-400/30"
            }`}
            aria-label={isOpen ? "AI activated" : "AI on standby"}
            title={isOpen ? "AI activated" : "AI on standby"}
          >
            <span
              className={`h-2.5 w-2.5 rounded-full bg-slate-950/90 shadow-[0_0_14px_rgba(15,23,42,0.45)] ${
                isOpen ? "ring-[3px] ring-emerald-50/85" : "ring-[3px] ring-amber-50/85"
              }`}
            />
          </button>

          <button
            type="button"
            className="grid h-8 shrink-0 place-items-center rounded-full bg-slate-100 px-2 text-[10px] font-black text-slate-700 ring-1 ring-slate-200 transition hover:bg-slate-200 md:h-9 md:px-3 md:text-[11px]"
            title="Grid / Basic view"
          >
            View
          </button>

          <div className="flex min-h-10 min-w-0 flex-1 items-center gap-1.5 rounded-[1.18rem] bg-slate-50 px-1.5 py-1 ring-1 ring-slate-200 transition focus-within:bg-white focus-within:ring-emerald-300 md:min-h-11 md:gap-2 md:px-2">
            <label
              className="grid h-8 w-8 shrink-0 cursor-pointer place-items-center rounded-full bg-white text-base font-black text-slate-700 ring-1 ring-slate-200 transition hover:bg-slate-50"
              title="Attach file"
            >
              +
              <input type="file" className="hidden" aria-label="Attach file" />
            </label>

            <textarea
              value={query}
              onFocus={() => {
                setIsOpen(true);
              }}
              onChange={(event) => setQuery(event.target.value)}
              placeholder={placeholder}
              rows={1}
              className="max-h-20 min-h-8 min-w-0 flex-1 resize-none bg-transparent px-1 py-2 text-sm font-semibold leading-5 text-slate-950 outline-none placeholder:text-slate-500"
            />

            <select
              aria-label="AI model"
              className="hidden h-8 shrink-0 rounded-full bg-white px-2 text-[10px] font-black text-slate-600 ring-1 ring-slate-200 outline-none md:block"
              defaultValue="sf-ai"
            >
              <option value="sf-ai">SF AI</option>
              <option value="fast">Fast</option>
              <option value="deep">Deep</option>
            </select>

            <button
              type="button"
              className="grid h-8 w-8 shrink-0 place-items-center rounded-full bg-white text-[10px] font-black text-slate-700 ring-1 ring-slate-200 transition hover:bg-slate-50 active:scale-95"
              aria-label="Voice input"
              title="Voice input"
            >
              mic
            </button>

            <button
              type="submit"
              className="grid h-8 w-8 shrink-0 place-items-center rounded-full bg-slate-950 text-lg font-black leading-none text-white shadow-md transition hover:bg-slate-800 active:scale-95"
              aria-label="Send"
              title="Send"
            >
              ↑
            </button>
          </div>
        </div>
      </div>
    </form>
  );

  return (
'@

if (-not [regex]::IsMatch($content, $composerPattern)) {
  throw "Could not find composer block safely. Stop before changing file."
}

$content = [regex]::Replace($content, $composerPattern, $newComposer, 1)

# ------------------------------------------------------------
# 5) Bottom composer holder: no dark slab, no extra color block.
# ------------------------------------------------------------
$content = [regex]::Replace(
  $content,
  '<div className="shrink-0[^"]*">\s*\{composer\}\s*</div>',
  '<div className="shrink-0 bg-transparent px-2 pb-2 pt-1 md:px-3 md:pb-3 md:pt-1">{composer}</div>',
  1
)

# ------------------------------------------------------------
# 6) Minimized state: only promptbar, no wrapper slab.
# ------------------------------------------------------------
$content = [regex]::Replace(
  $content,
  '<div className="mx-auto w-full">\s*\{composer\}\s*</div>',
  '<div className="mx-auto w-full">{composer}</div>',
  1
)

Set-Content -LiteralPath $shellFile -Value $content -Encoding UTF8

npm run build *> $buildOut
$code = $LASTEXITCODE

Write-Host ""
Write-Host "Backup saved to:"
Write-Host $backupDir
Write-Host ""
Write-Host "Build output saved to:"
Write-Host $buildOut
Write-Host ""

if ($code -ne 0) {
  Write-Host "Build failed. Send the build output file."
  exit $code
}

Write-Host "Promptbar lock v2 complete. Build green."
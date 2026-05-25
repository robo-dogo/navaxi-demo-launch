$ErrorActionPreference = "Stop"

$root = Get-Location
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupDir = Join-Path $outDir "backup-listing-page-locked-shell-only-v1-$stamp"
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null

$listFile = Join-Path $root "app\list-property\page.tsx"
$lockedShellFile = Join-Path $root "components\ListingLockedShell.tsx"
$buildOut = Join-Path $outDir "listing-page-locked-shell-only-v1-build-$stamp.txt"

Copy-Item -LiteralPath $listFile -Destination (Join-Path $backupDir "list-property-page-before.tsx")

if (Test-Path $lockedShellFile) {
  Copy-Item -LiteralPath $lockedShellFile -Destination (Join-Path $backupDir "ListingLockedShell-before.tsx")
}

# ------------------------------------------------------------
# 1) Create listing-page-only locked shell.
#    This does NOT touch PublicAIShell.
# ------------------------------------------------------------
$lockedShell = @'
"use client";

import { FormEvent, ReactNode, useState } from "react";

type ListingLockedShellProps = {
  defaultOpen?: boolean;
  placeholder?: string;
  compactLabel?: string;
  listingJourney: ReactNode;
  listingJourneyLabel?: string;
};

export default function ListingLockedShell({
  defaultOpen = true,
  placeholder = "Ask for listing help...",
  compactLabel = "SF",
  listingJourney,
  listingJourneyLabel = "Listing Form",
}: ListingLockedShellProps) {
  const [isOpen, setIsOpen] = useState(defaultOpen);
  const [query, setQuery] = useState("");

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setQuery("");
    setIsOpen(true);
  }

  const composer = (
    <form onSubmit={handleSubmit} className="w-full">
      <div className="flex min-h-[3.15rem] w-full items-center gap-1.5 rounded-[1.45rem] bg-slate-950 px-1.5 py-1.5 text-white shadow-2xl md:gap-2 md:px-2">
        <button
          type="button"
          onClick={() => setIsOpen((current) => !current)}
          className={`grid h-7 w-7 shrink-0 place-items-center rounded-full shadow-md transition active:scale-95 md:h-8 md:w-8 ${
            isOpen
              ? "bg-gradient-to-br from-emerald-200 via-emerald-400 to-teal-500 shadow-emerald-500/30"
              : "bg-gradient-to-br from-amber-200 via-yellow-300 to-orange-300 shadow-yellow-400/30"
          }`}
          aria-label={isOpen ? "AI activated" : "AI on standby"}
          title={isOpen ? "AI activated" : "AI on standby"}
        >
          <span
            className={`h-2 w-2 rounded-full bg-slate-950/95 ${
              isOpen ? "ring-[3px] ring-emerald-50/85" : "ring-[3px] ring-amber-50/85"
            }`}
          />
        </button>

        <button
          type="button"
          className="grid h-8 shrink-0 place-items-center rounded-full bg-white/10 px-2 text-[10px] font-black text-white ring-1 ring-white/15 transition hover:bg-white/15 md:h-9 md:px-3 md:text-[11px]"
          title="Grid / Basic view"
        >
          View
        </button>

        <div className="flex min-h-10 min-w-0 flex-1 items-center gap-1 rounded-[1.05rem] bg-slate-950 px-1 py-0.5 md:gap-1.5 md:px-1.5">
          <label
            className="grid h-8 w-8 shrink-0 cursor-pointer place-items-center rounded-full bg-white/10 text-base font-black text-white transition hover:bg-white/15"
            title="Attach file"
          >
            +
            <input type="file" className="hidden" aria-label="Attach file" />
          </label>

          <textarea
            value={query}
            onFocus={() => setIsOpen(true)}
            onChange={(event) => setQuery(event.target.value)}
            placeholder={placeholder}
            rows={1}
            className="max-h-20 min-h-8 min-w-0 flex-1 resize-none bg-transparent px-1 py-2 text-sm font-semibold leading-5 text-white outline-none placeholder:text-white/50"
          />

          <select
            aria-label="AI model"
            className="hidden h-8 shrink-0 rounded-full bg-white/10 px-2 text-[10px] font-black text-white outline-none transition hover:bg-white/15 md:block"
            defaultValue="sf-ai"
          >
            <option value="sf-ai">SF AI</option>
            <option value="fast">Fast</option>
            <option value="deep">Deep</option>
          </select>

          <button
            type="button"
            className="grid h-8 w-8 shrink-0 place-items-center rounded-full bg-white/10 text-[10px] font-black text-white transition hover:bg-white/15 active:scale-95"
            aria-label="Voice input"
            title="Voice input"
          >
            mic
          </button>

          <button
            type="submit"
            className="grid h-8 w-8 shrink-0 place-items-center rounded-full bg-white text-lg font-black leading-none text-slate-950 shadow-md transition hover:bg-slate-100 active:scale-95"
            aria-label="Send"
            title="Send"
          >
            ↑
          </button>
        </div>
      </div>
    </form>
  );

  return (
    <section className="fixed inset-x-0 bottom-[3.55rem] top-[4.15rem] z-40 mx-auto w-full px-3 md:bottom-[3.75rem] md:top-[4.35rem] lg:bottom-4 lg:top-[4.4rem] lg:px-6">
      <div className="mx-auto flex h-full min-h-0 w-full max-w-5xl flex-col">
        {isOpen ? (
          <div
            className="flex h-full min-h-0 w-full flex-col overflow-hidden rounded-[1.9rem] p-[2px] shadow-2xl"
            style={{
              background:
                "linear-gradient(135deg,#38bdf8 0%,#60a5fa 18%,#3b82f6 36%,#6366f1 54%,#8b5cf6 72%,#a855f7 88%,#38bdf8 100%)",
            }}
          >
            <div className="flex h-full min-h-0 w-full flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white">
              <div className="flex shrink-0 items-center gap-2 overflow-x-auto border-b border-white/10 px-3 py-3">
                <button
                  type="button"
                  className="shrink-0 rounded-full bg-emerald-300 px-3 py-1.5 text-xs font-black text-slate-950"
                >
                  {listingJourneyLabel}
                </button>

                <button
                  type="button"
                  className="shrink-0 rounded-full bg-white/10 px-3 py-1.5 text-xs font-black text-white/80"
                >
                  Context 1
                </button>

                <button
                  type="button"
                  className="shrink-0 rounded-full bg-emerald-500 px-3 py-2 text-xs font-black text-white"
                >
                  + New
                </button>

                <div className="ml-auto grid h-8 w-8 shrink-0 place-items-center rounded-full bg-white text-xs font-black text-slate-950">
                  {compactLabel}
                </div>
              </div>

              <div className="min-h-0 flex-1 overflow-hidden px-2 py-3 md:px-4 md:py-4">
                <div className="h-full min-h-0 w-full overflow-hidden rounded-[1.35rem] bg-white/5 p-1.5 ring-1 ring-white/10 md:p-2">
                  <div className="h-full min-h-0 w-full overflow-y-auto overscroll-contain">
                    {listingJourney}
                  </div>
                </div>
              </div>

              <div className="shrink-0 bg-slate-950 px-2 pb-2 pt-0 md:px-3 md:pb-3">
                {composer}
              </div>
            </div>
          </div>
        ) : (
          <div className="mt-auto w-full rounded-[1.45rem] bg-slate-950">
            {composer}
          </div>
        )}
      </div>
    </section>
  );
}
'@

Set-Content -LiteralPath $lockedShellFile -Value $lockedShell -Encoding UTF8

# ------------------------------------------------------------
# 2) Make /list-property use ListingLockedShell, not PublicAIShell.
# ------------------------------------------------------------
$list = Get-Content -LiteralPath $listFile -Raw

$list = $list.Replace(
  'import PublicAIShell from "@/components/PublicAIShell";',
  'import ListingLockedShell from "@/components/ListingLockedShell";'
)

$list = $list.Replace('<PublicAIShell', '<ListingLockedShell')
$list = $list.Replace('</PublicAIShell>', '</ListingLockedShell>')
$list = $list.Replace('/>', '/>')

# Hide the old page canvas/background content.
$list = [regex]::Replace(
  $list,
  '<main[^>]*>',
  '<main aria-hidden="true" className="hidden">',
  1
)

Set-Content -LiteralPath $listFile -Value $list -Encoding UTF8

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

Write-Host "Listing page now uses its own locked shell. Build green."
$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-four-demo-modes-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-four-demo-modes-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Add regular detail mode to the shellpage mode type.
$content = $content.Replace(
  'type ShellMode = "browse" | "listing" | "detail" | "chat" | "saved";',
  'type ShellMode = "browse" | "listing" | "detail" | "regularDetail" | "chat" | "saved";'
)

# 2) Replace the visible shellpage mode buttons with the four demo modes.
$oldModes = @'
const businessModes: Array<{ id: ShellMode; label: string; short: string }> = [
  { id: "browse", label: "Browse", short: "B" },
  { id: "listing", label: "List", short: "L" },
  { id: "detail", label: "Detail", short: "D" },
  { id: "chat", label: "Chat", short: "C" },
  { id: "saved", label: "Saved", short: "S" },
];
'@

$newModes = @'
const businessModes: Array<{ id: ShellMode; label: string; short: string }> = [
  { id: "browse", label: "AI Browse", short: "B" },
  { id: "listing", label: "AI List", short: "L" },
  { id: "detail", label: "AI Detail", short: "D" },
  { id: "regularDetail", label: "Regular Detail", short: "R" },
];
'@

if (-not $content.Contains($oldModes)) {
  throw "Could not find businessModes block. Stop before patching."
}

$content = $content.Replace($oldModes, $newModes)

# 3) Insert a regular property detail preview mode after the AI detail renderer.
$anchor = @'
  function renderChatMode() {
'@

$regularDetailBlock = @'
  function renderRegularDetailMode() {
    if (!selectedProperty) {
      return (
        <div className="grid h-full place-items-center rounded-[1.35rem] bg-white p-6 text-center text-slate-950">
          <div>
            <h2 className="text-xl font-black">No property selected</h2>
            <p className="mt-2 text-sm font-semibold text-slate-500">
              Open AI Browse and select a property first.
            </p>
          </div>
        </div>
      );
    }

    return (
      <div className="h-full min-h-0 overflow-y-auto overscroll-contain rounded-[1.35rem] bg-[#f8fafc] p-3 text-slate-950">
        <div className="mx-auto grid max-w-5xl gap-4">
          <div className="overflow-hidden rounded-[1.6rem] bg-white shadow-xl ring-1 ring-slate-200">
            <img
              src={normalizeImageSrc(selectedProperty.image)}
              alt={safeText(selectedProperty.title) || "Property detail"}
              className="h-56 w-full object-cover md:h-72"
            />

            <div className="grid gap-4 p-4 md:grid-cols-[1fr_18rem] md:p-6">
              <div>
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                  Regular website detail
                </p>

                <h2 className="mt-2 text-2xl font-black tracking-tight md:text-3xl">
                  {safeText(selectedProperty.title) || "Selected property"}
                </h2>

                <p className="mt-2 text-sm font-semibold text-slate-500">
                  {safeText(selectedProperty.location) || safeText(selectedProperty.city)}
                </p>

                <div className="mt-4 grid grid-cols-2 gap-2 md:grid-cols-4">
                  {[
                    ["Price", safeText(selectedProperty.price) || "On request"],
                    ["Type", safeText(selectedProperty.type) || "Property"],
                    ["Beds", safeText(selectedProperty.bedrooms) || "-"],
                    ["Area", safeText(selectedProperty.area) || "-"],
                  ].map(([label, value]) => (
                    <div key={label} className="rounded-2xl bg-slate-50 p-3 ring-1 ring-slate-200">
                      <p className="text-[10px] font-black uppercase tracking-[0.14em] text-slate-400">
                        {label}
                      </p>
                      <p className="mt-1 text-sm font-black text-slate-950">{value}</p>
                    </div>
                  ))}
                </div>

                <p className="mt-4 text-sm font-semibold leading-6 text-slate-600">
                  {safeText(selectedProperty.description) ||
                    "This is the regular non-chatbot property detail version. It can be used for normal websites while the AI shell remains optional."}
                </p>
              </div>

              <aside className="rounded-[1.4rem] bg-slate-950 p-4 text-white shadow-xl">
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-300">
                  Inquiry
                </p>
                <h3 className="mt-2 text-lg font-black">Interested?</h3>
                <p className="mt-2 text-xs font-semibold leading-5 text-white/60">
                  Contact the owner or request human verification support.
                </p>

                <div className="mt-4 grid gap-2">
                  <button type="button" className="rounded-full bg-emerald-400 px-4 py-3 text-sm font-black text-slate-950">
                    Contact Owner
                  </button>
                  <button type="button" className="rounded-full bg-white/10 px-4 py-3 text-sm font-black text-white">
                    Ask AI
                  </button>
                </div>
              </aside>
            </div>
          </div>
        </div>
      </div>
    );
  }

'@

if (-not $content.Contains($anchor)) {
  throw "Could not find renderChatMode anchor. Stop before patching."
}

if ($content -notmatch "function renderRegularDetailMode") {
  $content = $content.Replace($anchor, $regularDetailBlock + $anchor)
}

# 4) Wire the new mode into renderPayload.
$content = $content.Replace(
  'if (activeMode === "detail") return renderDetailMode();
    if (activeMode === "chat") return renderChatMode();',
  'if (activeMode === "detail") return renderDetailMode();
    if (activeMode === "regularDetail") return renderRegularDetailMode();
    if (activeMode === "chat") return renderChatMode();'
)

Set-Content -LiteralPath $file -Value $content -Encoding UTF8

npm run build *> $buildOut
$code = $LASTEXITCODE

Write-Host ""
Write-Host "Backup:"
Write-Host $backup
Write-Host ""
Write-Host "Build output:"
Write-Host $buildOut
Write-Host ""

if ($code -ne 0) {
  Write-Host "Build failed. Send the build output file."
  exit $code
}

Write-Host "Shellpage four demo modes added. Build green."
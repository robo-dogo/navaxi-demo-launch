$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.button-only-top-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

# ============================================================
# 1. Regular page mode:
# Remove Regular browse page / Property feed / Demo listings text.
# Leave only the listing count pill.
# ============================================================

$regularPattern = '(?s)<div className="flex flex-wrap items-end justify-between gap-3">\s*<div>\s*<p className="text-\[11px\] font-black uppercase tracking-\[0\.22em\] text-emerald-600">\s*Regular browse page\s*</p>\s*<h2 className="mt-1 text-2xl font-black tracking-tight text-slate-950">\s*Property feed outside the AI shell\s*</h2>\s*<p className="mt-2 text-sm font-semibold text-slate-500">\s*Demo listings posted from AI List appear here first\.\s*</p>\s*</div>\s*<span className="rounded-full bg-slate-950 px-4 py-2 text-xs font-black text-white">\s*\{(?:combinedProperties|visibleProperties)\.length\} listings\s*</span>\s*</div>'

$regularReplacement = @'
<div className="flex items-center justify-end">
            <span className="rounded-full bg-slate-950 px-3 py-1.5 text-[11px] font-black text-white">
              {visibleProperties.length} listings
            </span>
          </div>
'@

if ([regex]::IsMatch($text, $regularPattern)) {
  $text = [regex]::Replace($text, $regularPattern, $regularReplacement, 1)
  Write-Host "Regular browse text header removed."
} else {
  Write-Host "Regular browse exact block not found. Trying fallback text removal."
  $text = $text.Replace('              <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                Regular browse page
              </p>
              <h2 className="mt-1 text-2xl font-black tracking-tight text-slate-950">
                Property feed outside the AI shell
              </h2>
              <p className="mt-2 text-sm font-semibold text-slate-500">
                Demo listings posted from AI List appear here first.
              </p>', '')
}

# ============================================================
# 2. Chatbot main top identity:
# Remove Shellpage / Attached-layer shell sandbox text.
# Replace with one compact minimize button.
# ============================================================

$identityPattern = '(?s)<div className="min-w-0">\s*<p className="text-\[10px\] font-black uppercase tracking-\[0\.24em\] text-emerald-300">\s*Shellpage\s*</p>\s*<h1 className="truncate text-lg font-black text-white md:text-xl">\s*Attached-layer shell sandbox\s*</h1>\s*</div>'

$identityReplacement = @'
<div className="min-w-0">
                <button
                  type="button"
                  onClick={() => setIsOpen(false)}
                  className="rounded-lg bg-sky-200 px-3 py-2 text-[10px] font-black uppercase tracking-[0.14em] text-slate-950 shadow-sm"
                >
                  Minimize
                </button>
              </div>
'@

if ([regex]::IsMatch($text, $identityPattern)) {
  $text = [regex]::Replace($text, $identityPattern, $identityReplacement, 1)
  Write-Host "Shellpage identity text replaced with compact minimize button."
} else {
  Write-Host "Shellpage identity block not found. Skipped."
}

# ============================================================
# 3. Chatbot browse header:
# Remove text; keep controls only.
# Top section becomes button-only: Post + City Selector nearby.
# ============================================================

$browseHeaderPattern = '(?s)<div className="shrink-0 rounded-\[1\.35rem\] bg-white/8 p-3 ring-1 ring-white/10">\s*<div className="flex flex-wrap items-start justify-between gap-3">\s*<div>\s*<p className="text-\[10px\] font-black uppercase tracking-\[0\.22em\] text-emerald-300">\s*Navaxi Browse\s*</p>\s*<h2 className="mt-1 text-lg font-black text-white">\s*Instagram-style property grid\s*</h2>\s*<p className="mt-1 text-xs font-semibold leading-5 text-white/55">\s*.*?Tap a tile to open Detail\.\s*</p>\s*</div>\s*<div className="flex gap-2">(?<buttons>.*?)</div>\s*</div>\s*</div>'

$browseHeaderReplacement = @'
<div className="shrink-0 rounded-xl bg-sky-200/95 p-2 text-slate-950 ring-1 ring-sky-100">
          <div className="flex items-center justify-between gap-2">
            <div className="flex shrink-0 gap-1.5">
              ${buttons}
            </div>

            <div className="min-w-0 flex-1">
              {renderCitySelector("chatbot")}
            </div>
          </div>
        </div>
'@

if ([regex]::IsMatch($text, $browseHeaderPattern)) {
  $text = [regex]::Replace($text, $browseHeaderPattern, $browseHeaderReplacement, 1)
  Write-Host "Chatbot browse header converted to button-only controls."
} else {
  Write-Host "Original chatbot browse header block not found. Trying v2 compact-header pattern."

  $browseHeaderPatternV2 = '(?s)<div className="shrink-0 rounded-xl bg-sky-200/95 p-2 text-slate-950 ring-1 ring-sky-100">\s*<div className="flex items-center justify-between gap-2">\s*<div className="min-w-0">\s*<p className="truncate text-\[10px\] font-black uppercase tracking-\[0\.16em\] text-slate-700">\s*Navaxi Browse - Property Grid\s*</p>\s*<p className="mt-0\.5 truncate text-\[10px\] font-bold text-slate-600">\s*\{visibleProperties\.length\} listings - tap a tile for Detail\s*</p>\s*</div>\s*<div className="flex shrink-0 gap-1\.5">(?<buttons>.*?)</div>\s*</div>\s*</div>'

  if ([regex]::IsMatch($text, $browseHeaderPatternV2)) {
    $text = [regex]::Replace($text, $browseHeaderPatternV2, $browseHeaderReplacement, 1)
    Write-Host "Chatbot browse v2 compact header converted to button-only controls."
  } else {
    Write-Host "Chatbot browse header not found. Skipped."
  }
}

# ============================================================
# 4. Make renderCitySelector compact in chatbot surface.
# This removes text-heavy City Selector section from chatbot.
# Regular/basic surface keeps enough structure.
# ============================================================

$oldCityLabel = @'
            <p
              className={`text-[10px] font-black uppercase tracking-[0.2em] ${
                shellMode ? "text-emerald-200" : "text-emerald-600"
              }`}
            >
              City Selector
            </p>
            <p
              className={`mt-1 text-sm font-black ${
                shellMode ? "text-white" : "text-slate-950"
              }`}
            >
              {selectedCity === "All Cities" ? "Showing all cities" : `Showing ${selectedCity}`}
            </p>
            <p
              className={`mt-1 text-xs font-bold ${
                shellMode ? "text-white/50" : "text-slate-500"
              }`}
            >
              {visibleProperties.length} visible listing{visibleProperties.length === 1 ? "" : "s"}
            </p>
'@

$newCityLabel = @'
            {!shellMode && (
              <>
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
                  City Selector
                </p>
                <p className="mt-1 text-sm font-black text-slate-950">
                  {selectedCity === "All Cities" ? "Showing all cities" : `Showing ${selectedCity}`}
                </p>
                <p className="mt-1 text-xs font-bold text-slate-500">
                  {visibleProperties.length} visible listing{visibleProperties.length === 1 ? "" : "s"}
                </p>
              </>
            )}
'@

if ($text.Contains($oldCityLabel)) {
  $text = $text.Replace($oldCityLabel, $newCityLabel)
  Write-Host "City selector text hidden in chatbot surface."
} else {
  Write-Host "City selector text block not found. Skipped compact city text change."
}

# Reduce chatbot city selector shell box visual bulk.
$text = $text.Replace(
  'shellMode
            ? "bg-white/8 p-3 text-white ring-1 ring-white/10"
            : "bg-white p-4 text-slate-950 shadow-sm ring-1 ring-slate-200"',
  'shellMode
            ? "bg-transparent p-0 text-slate-950"
            : "bg-white p-4 text-slate-950 shadow-sm ring-1 ring-slate-200"'
)

$text = $text.Replace(
  'className={`rounded-[1.25rem] ${',
  'className={`rounded-xl ${'
)

# Make city button fit beside Post.
$text = $text.Replace(
  'className={`rounded-full px-3 py-2 text-xs font-black transition active:scale-95 ${',
  'className={`rounded-lg px-2.5 py-1.5 text-[10px] font-black transition active:scale-95 ${'
)

# ============================================================
# 5. Safety: corrupted verified badge visible text.
# Use ASCII-safe check entity.
# ============================================================

$text = $text.Replace("'ace", "&#10003;")
$text = $text.Replace("''ace", "&#10003;")
$text = $text.Replace(">ace<", ">&#10003;<")
$text = $text.Replace(">'ace<", ">&#10003;<")
$text = $text.Replace(">''ace<", ">&#10003;<")

Set-Content -Path $file -Value $text -Encoding UTF8

Write-Host ""
Write-Host "Patched shellpage button-only top controls."
Write-Host "Backup created:"
Write-Host $backup
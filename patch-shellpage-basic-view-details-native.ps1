$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-basic-view-details-native-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-basic-view-details-native-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# Basic View only:
# The slab layout is accepted, but Details+ is not opening/showing details.
# Fix: use a native <details>/<summary> block under the title.
# This avoids fragile React click-state issues and guarantees expand/collapse works.

$detailsButtonPattern = '(?s)\s*<button\s+type="button"\s+onClick=\{\(event\) => \{.*?setExpandedBasicPropertyId.*?\}\}\s+className=\{`flex shrink-0 items-center gap-1\.5 bg-transparent p-0 text-\[11px\] font-black uppercase tracking-\[0\.12em\] shadow-none ring-0 transition active:scale-95 \$\{.*?\}`\}\s*>\s*Details\s*<span className="text-base leading-none">\{isExpanded \? "-" : "\+"\}</span>\s*</button>'

if ([regex]::IsMatch($content, $detailsButtonPattern)) {
  $content = [regex]::Replace($content, $detailsButtonPattern, "", 1)
} else {
  Write-Host "Details button in action row not found or already removed. Continuing."
}

$oldExpandedBlock = @'
                  {isExpanded && (
                    <div
                      className={`mt-3 overflow-hidden border-t ${
                        surface === "regular" ? "border-slate-200" : "border-white/10"
                      }`}
                    >
                      {detailRows.map(([label, value], rowIndex) => (
                        <div
                          key={label}
                          className={`grid grid-cols-[7rem_1fr] gap-3 px-0 py-2 text-sm ${
                            surface === "regular"
                              ? rowIndex % 2 === 0
                                ? "bg-white"
                                : "bg-slate-50/70"
                              : rowIndex % 2 === 0
                                ? "bg-white/5"
                                : "bg-white/[0.025]"
                          }`}
                        >
                          <p
                            className={`pl-1 text-[10px] font-black uppercase tracking-[0.14em] ${
                              surface === "regular" ? "text-slate-400" : "text-white/40"
                            }`}
                          >
                            {label}
                          </p>
                          <p
                            className={`pr-1 font-bold leading-6 ${
                              surface === "regular" ? "text-slate-700" : "text-white/80"
                            }`}
                          >
                            {value}
                          </p>
                        </div>
                      ))}
                    </div>
                  )}
'@

$nativeDetailsBlock = @'
                  <details className="group mt-2">
                    <summary
                      className={`flex cursor-pointer list-none items-center gap-1.5 text-[11px] font-black uppercase tracking-[0.12em] ${
                        surface === "regular" ? "text-slate-950" : "text-white"
                      }`}
                    >
                      <span>Details</span>
                      <span className="text-base leading-none group-open:hidden">+</span>
                      <span className="hidden text-base leading-none group-open:inline">-</span>
                    </summary>

                    <div
                      className={`mt-2 overflow-hidden border-t ${
                        surface === "regular" ? "border-slate-200" : "border-white/10"
                      }`}
                    >
                      {detailRows.map(([label, value], rowIndex) => (
                        <div
                          key={label}
                          className={`grid grid-cols-[7rem_1fr] gap-3 px-0 py-2 text-sm ${
                            surface === "regular"
                              ? rowIndex % 2 === 0
                                ? "bg-white"
                                : "bg-slate-50/70"
                              : rowIndex % 2 === 0
                                ? "bg-white/5"
                                : "bg-white/[0.025]"
                          }`}
                        >
                          <p
                            className={`pl-1 text-[10px] font-black uppercase tracking-[0.14em] ${
                              surface === "regular" ? "text-slate-400" : "text-white/40"
                            }`}
                          >
                            {label}
                          </p>
                          <p
                            className={`pr-1 font-bold leading-6 ${
                              surface === "regular" ? "text-slate-700" : "text-white/80"
                            }`}
                          >
                            {value}
                          </p>
                        </div>
                      ))}
                    </div>
                  </details>
'@

if ($content.Contains($oldExpandedBlock)) {
  $content = $content.Replace($oldExpandedBlock, $nativeDetailsBlock)
} else {
  # Fallback: insert native details block after the title line if the old isExpanded block was already missing.
  $titleAnchor = @'
                  <h3
                    className={`mt-2 line-clamp-1 text-sm font-black leading-tight ${
                      surface === "regular" ? "text-slate-950" : "text-white"
                    }`}
                  >
                    {safeText(property.title) || "Property listing"}
                  </h3>
'@

  if (-not $content.Contains($titleAnchor)) {
    throw "Could not find Basic View title anchor. Stop before patching."
  }

  if ($content -notmatch '<details className="group mt-2">') {
    $content = $content.Replace($titleAnchor, $titleAnchor + "`r`n" + $nativeDetailsBlock)
  }
}

Set-Content -LiteralPath $file -Value $content -Encoding UTF8

cmd /c "npm run build > `"$buildOut`" 2>&1"
$code = $LASTEXITCODE

Write-Host ""
Write-Host "Backup:"
Write-Host $backup
Write-Host ""
Write-Host "Build output:"
Write-Host $buildOut
Write-Host ""

if ($code -ne 0) {
  Write-Host "Build failed. Open/send the build output file:"
  Write-Host $buildOut
  exit $code
}

Write-Host "Basic View native Details+ fixed. Build green."
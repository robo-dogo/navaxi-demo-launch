$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-property-detail-social-final-v7-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-property-detail-social-final-v7-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Add like state if missing.
$mediaIndexLine = '  const [propertyMediaIndex, setPropertyMediaIndex] = useState(0);'
if ($content.Contains($mediaIndexLine) -and $content -notmatch "propertyDetailLiked") {
  $content = $content.Replace(
    $mediaIndexLine,
    $mediaIndexLine + "`r`n" + '  const [propertyDetailLiked, setPropertyDetailLiked] = useState(false);'
  )
}

# 2) Add double-click / double-tap-to-like on the Detail hero section.
$oldHeroSection = '        <section className="relative h-[56svh] min-h-[22rem] overflow-hidden bg-slate-950">'
$newHeroSection = @'
        <section
          className="relative h-[56svh] min-h-[22rem] overflow-hidden bg-slate-950"
          onDoubleClick={() => setPropertyDetailLiked(true)}
        >
'@

if ($content.Contains($oldHeroSection)) {
  $content = $content.Replace($oldHeroSection, $newHeroSection)
} elseif ($content -notmatch "onDoubleClick=\{\(\) => setPropertyDetailLiked\(true\)\}") {
  throw "Could not find Detail hero section. Stop before patching."
}

# 3) Replace the green verified badge text/glyph with clean SVG checkmark.
$verifiedBadgePattern = '(?s)<span className="grid h-6 w-6 place-items-center rounded-full bg-emerald-400 text-\[12px\] font-black text-slate-950 shadow-md">\s*.*?\s*</span>'

$verifiedBadgeReplacement = @'
            <span
              className="grid h-6 w-6 place-items-center rounded-full bg-emerald-400 text-slate-950 shadow-md"
              title="Verified"
              aria-label="Verified"
            >
              <svg viewBox="0 0 24 24" className="h-3.5 w-3.5" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                <path d="M5 12.5 9.5 17 19 7" />
              </svg>
            </span>
'@

if (-not [regex]::IsMatch($content, $verifiedBadgePattern)) {
  throw "Could not find green verified badge block. Stop before patching."
}

$content = [regex]::Replace($content, $verifiedBadgePattern, $verifiedBadgeReplacement, 1)

# 4) Replace media arrow contents with clean SVG chevrons.
$previousButtonPattern = '(?s)(aria-label="Previous media"\s*>\s*).*?(\s*</button>)'
$nextButtonPattern = '(?s)(aria-label="Next media"\s*>\s*).*?(\s*</button>)'

$previousSvg = @'
            <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="2.6" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
              <path d="M15.5 4.5 8 12l7.5 7.5" />
            </svg>
'@

$nextSvg = @'
            <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="2.6" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
              <path d="M8.5 4.5 16 12l-7.5 7.5" />
            </svg>
'@

if (-not [regex]::IsMatch($content, $previousButtonPattern)) {
  throw "Could not find Previous media button. Stop before patching."
}
if (-not [regex]::IsMatch($content, $nextButtonPattern)) {
  throw "Could not find Next media button. Stop before patching."
}

$content = [regex]::Replace(
  $content,
  $previousButtonPattern,
  {
    param($m)
    $m.Groups[1].Value + $previousSvg + $m.Groups[2].Value
  },
  1
)

$content = [regex]::Replace(
  $content,
  $nextButtonPattern,
  {
    param($m)
    $m.Groups[1].Value + $nextSvg + $m.Groups[2].Value
  },
  1
)

# 5) Replace text Like/Share/Save block with compact Instagram-style SVG icon buttons.
$socialPattern = '(?s)\{\[\s*\["Like", "Like"\],\s*\["Share", "Share"\],\s*\["Save", "Save"\],\s*\]\.map\(\(\[icon, label\]\) => \(\s*<button.*?</button>\s*\)\)\}'

$socialReplacement = @'
            {[
              {
                label: "Like",
                onClick: () => setPropertyDetailLiked((current) => !current),
                icon: (
                  <svg viewBox="0 0 24 24" className="h-5 w-5" fill={propertyDetailLiked ? "currentColor" : "none"} stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                    <path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.6l-1-1a5.5 5.5 0 0 0-7.8 7.8l1 1L12 21l7.8-7.6 1-1a5.5 5.5 0 0 0 0-7.8Z" />
                  </svg>
                ),
              },
              {
                label: "Share",
                onClick: () => copyDemoListingLink(selectedProperty),
                icon: (
                  <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                    <path d="M22 2 11 13" />
                    <path d="M22 2 15 22l-4-9-9-4 20-7Z" />
                  </svg>
                ),
              },
              {
                label: "Save",
                onClick: undefined,
                icon: (
                  <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                    <path d="M6 3h12a1 1 0 0 1 1 1v17l-7-4-7 4V4a1 1 0 0 1 1-1Z" />
                  </svg>
                ),
              },
            ].map((item) => (
              <button
                key={item.label}
                type="button"
                onClick={item.onClick}
                className={`${dark ? "bg-white/8 text-white ring-white/10 hover:bg-white/12" : "bg-white text-slate-950 ring-slate-200 hover:bg-slate-50"} grid h-9 w-9 shrink-0 place-items-center rounded-full shadow-sm ring-1 transition active:scale-95 ${item.label === "Like" && propertyDetailLiked ? "text-red-400" : ""}`}
                title={item.label}
                aria-label={item.label}
              >
                {item.icon}
              </button>
            ))}
'@

if (-not [regex]::IsMatch($content, $socialPattern)) {
  throw "Could not find Like/Share/Save text button block. Stop before patching."
}

$content = [regex]::Replace($content, $socialPattern, $socialReplacement, 1)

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

Write-Host "Property Detail social icons, verified badge, chevrons, and double-tap like patched. Build green."
$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "patch-basic-arrows-organic-icons-$stamp.txt"
$file = Join-Path $root "app\demo-view\page.tsx"

"PATCH Basic View arrows + organic amenity icon grid" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing app\demo-view\page.tsx"
}

Copy-Item $file "$file.bak-basic-arrows-organic-icons-$stamp" -Force
"BACKUP: $file.bak-basic-arrows-organic-icons-$stamp" | Out-File $report -Append

$content = Get-Content -Raw -Path $file
$originalContent = $content

# -------------------------------------------------------------------
# 1. Ensure per-property Basic View media index state exists.
# -------------------------------------------------------------------

if ($content -notmatch "basicMediaIndexById") {
  $needle = '  const [savedIds, setSavedIds] = useState<Set<string>>(() => new Set());'
  $insert = @'
  const [savedIds, setSavedIds] = useState<Set<string>>(() => new Set());
  const [basicMediaIndexById, setBasicMediaIndexById] = useState<Record<string, number>>({});
'@

  if (!$content.Contains($needle)) {
    throw "Could not find savedIds state line for media-index insertion."
  }

  $content = $content.Replace($needle, $insert)
  "PATCHED: added basicMediaIndexById state." | Out-File $report -Append
} else {
  "SKIPPED: basicMediaIndexById state already exists." | Out-File $report -Append
}

# -------------------------------------------------------------------
# 2. Isolate only renderBasicCard().
# -------------------------------------------------------------------

$pattern = '(?s)(\r?\n\s*function\s+renderBasicCard\(property:\s*DemoProperty\)\s*\{.*?)(\r?\n\s*function\s+renderBasicView\(\)\s*\{)'

$match = [regex]::Match($content, $pattern)

if (!$match.Success) {
  "FAILED: Could not find renderBasicCard -> renderBasicView block." | Out-File $report -Append
  Select-String -Path $file -Pattern 'function renderBasicCard|function renderBasicView|Previous property image|Next property image|iconGridSize|gridTemplateColumns' -Context 3,8 |
    Out-File $report -Append

  throw "Could not find Basic Card function block. Send report."
}

$basicBlock = $match.Groups[1].Value
$renderBasicViewStart = $match.Groups[2].Value
$originalBlock = $basicBlock

# -------------------------------------------------------------------
# 3. Make media arrows actually useful.
#    If a listing has one image, use demo fallback property images so
#    the arrows still visibly cycle during the demo.
# -------------------------------------------------------------------

$mediaBlock = @'
    const demoFallbackImages = [
      property.image,
      ...property.images,
      "/property1.jpg",
      "/property2.jpg",
      "/property3.jpg",
      "/property4.jpg",
      "/property5.jpg",
      "/property6.jpg",
      "/property7.jpg",
      "/property8.jpg",
      "/property9.jpg",
    ];

    const mediaItems = Array.from(
      new Set(demoFallbackImages.map(safeText).filter(Boolean))
    );

    const activeMediaIndex =
'@

if ($basicBlock -match "const demoFallbackImages") {
  $basicBlock = [regex]::Replace(
    $basicBlock,
    '(?s)\s*const demoFallbackImages\s*=.*?\s*const activeMediaIndex\s*=',
    "`r`n$mediaBlock",
    1
  )
  "PATCHED: refreshed existing demoFallbackImages/mediaItems block." | Out-File $report -Append
} else {
  $basicBlock = [regex]::Replace(
    $basicBlock,
    '(?s)\s*const mediaItems\s*=.*?\s*const activeMediaIndex\s*=',
    "`r`n$mediaBlock",
    1
  )
  "PATCHED: replaced mediaItems block with fallback-enabled mediaItems." | Out-File $report -Append
}

# Always show arrows. Do not disable/hide them when only one uploaded image exists.
$basicBlock = $basicBlock -replace '\r?\n\s*disabled=\{mediaItems\.length <= 1\}', ''

# Make both arrow buttons more visible and above icon layers.
$basicBlock = $basicBlock.Replace(
  'className="absolute left-2 top-1/2 z-30 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/35 text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/55 active:scale-95 disabled:opacity-35"',
  'className="absolute left-2 top-1/2 z-40 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-white shadow-xl ring-1 ring-white/25 backdrop-blur transition hover:bg-slate-950/65 active:scale-95"'
)

$basicBlock = $basicBlock.Replace(
  'className="absolute right-2 top-1/2 z-30 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/35 text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/55 active:scale-95 disabled:opacity-35"',
  'className="absolute right-2 top-1/2 z-40 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-white shadow-xl ring-1 ring-white/25 backdrop-blur transition hover:bg-slate-950/65 active:scale-95"'
)

# Fallback if current arrows have slightly different class strings.
$basicBlock = $basicBlock -replace 'z-30 grid h-10 w-10', 'z-40 grid h-10 w-10'
$basicBlock = $basicBlock -replace 'bg-slate-950/35', 'bg-slate-950/45'
$basicBlock = $basicBlock -replace 'ring-white/20', 'ring-white/25'
$basicBlock = $basicBlock -replace 'hover:bg-slate-950/55', 'hover:bg-slate-950/65'
$basicBlock = $basicBlock -replace '\s*disabled:opacity-35', ''

# -------------------------------------------------------------------
# 4. Organic square grid: n icons => ceil(sqrt(n)) x ceil(sqrt(n)).
#    Examples: 4=>2x2, 9=>3x3, 16=>4x4, 18=>5x5, 25=>5x5.
# -------------------------------------------------------------------

$basicBlock = [regex]::Replace(
  $basicBlock,
  '(?s)const iconGridSize\s*=.*?;\s*\r?\n\s*const actionTextClass',
  'const iconGridSize = Math.max(1, Math.ceil(Math.sqrt(iconItems.length)));' + "`r`n`r`n    const actionTextClass",
  1
)

# Make icon grid spacing cleaner and allow dynamic columns from inline style.
$basicBlock = $basicBlock -replace 'className="pointer-events-none absolute bottom-2 right-1 z-20 grid grid-cols-2 gap-1"', 'className="pointer-events-none absolute bottom-2 right-1 z-20 grid gap-1.5"'
$basicBlock = $basicBlock -replace 'className="pointer-events-none absolute bottom-2 right-1 z-20 grid gap-1"', 'className="pointer-events-none absolute bottom-2 right-1 z-20 grid gap-1.5"'

# Make icon tiles at least ~20% larger than original h-8/w-8.
$basicBlock = $basicBlock -replace 'grid h-8 w-8 place-items-center rounded-xl', 'grid h-10 w-10 place-items-center rounded-2xl'
$basicBlock = $basicBlock -replace 'grid h-10 w-10 place-items-center rounded-xl', 'grid h-10 w-10 place-items-center rounded-2xl'

# Make SVGs inside the icon cluster larger.
# This is inside renderBasicCard only, so it will not affect Grid or Detail.
$basicBlock = $basicBlock -replace 'className="h-4 w-4"', 'className="h-5 w-5"'

# Make number badges larger.
$basicBlock = $basicBlock -replace 'grid h-4 min-w-4 place-items-center rounded-full bg-emerald-400 px-1 text-\[9px\]', 'grid h-5 min-w-5 place-items-center rounded-full bg-emerald-400 px-1 text-[10px]'

# Ensure dynamic CSS grid columns exist. If missing, add it to the icon grid div.
if ($basicBlock -notmatch 'gridTemplateColumns:\s*`repeat\(\$\{iconGridSize\}') {
  $basicBlock = [regex]::Replace(
    $basicBlock,
    '(className="pointer-events-none absolute bottom-2 right-1 z-20 grid gap-1\.5"\s*)>',
    '$1' + "`r`n            style={{`r`n              gridTemplateColumns: `repeat(`${iconGridSize}, minmax(0, 1fr))`,`r`n            }}`r`n          >",
    1
  )
}

if ($basicBlock -eq $originalBlock) {
  throw "No changes were made inside renderBasicCard. Current code may differ from expected shape."
}

# -------------------------------------------------------------------
# 5. Recompose file.
# -------------------------------------------------------------------

$content =
  $content.Substring(0, $match.Index) +
  $basicBlock +
  $renderBasicViewStart +
  $content.Substring($match.Index + $match.Length)

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $content, $utf8NoBom)

"PATCHED: Basic View arrows and organic icon grid updated only inside renderBasicCard." | Out-File $report -Append

"" | Out-File $report -Append
"Post-check:" | Out-File $report -Append
Select-String -Path $file -Pattern 'basicMediaIndexById|demoFallbackImages|cycleBasicMedia|Previous property image|Next property image|iconGridSize|gridTemplateColumns|h-10 w-10|h-5 w-5|function renderBasicCard|function renderBasicView' -Context 2,6 |
  Out-File $report -Append

Write-Host ""
Write-Host "Basic View arrows + organic icon grid patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-basic-arrows-organic-icons.txt"

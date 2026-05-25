$ErrorActionPreference = "Stop"

$root = Get-Location
$navFile = Join-Path $root "components\Navbar.tsx"
$cssFile = Join-Path $root "app\globals.css"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$navBackup = Join-Path $outDir "navbar-before-floating-transparent-$stamp.tsx"
$cssBackup = Join-Path $outDir "globals-before-floating-transparent-navbar-$stamp.css"
$buildOut = Join-Path $outDir "navbar-floating-transparent-build-$stamp.txt"

Copy-Item -LiteralPath $navFile -Destination $navBackup
Copy-Item -LiteralPath $cssFile -Destination $cssBackup

$nav = Get-Content -LiteralPath $navFile -Raw
$css = Get-Content -LiteralPath $cssFile -Raw

# 1) Add a marker class to the first header/nav wrapper in Navbar.tsx.
# This lets us control navbar surface visually without rewriting layout.
if ($nav -notmatch "stayfinder-floating-navbar") {
  $nav = [regex]::Replace(
    $nav,
    '<(header|nav)([^>]*?)className="([^"]*)"',
    '<$1$2className="stayfinder-floating-navbar $3"',
    1
  )
}

# 2) Add a marker to the colored business icon badge only.
# This keeps future icon/dock styling easy without changing shell geometry.
if ($nav -notmatch "stayfinder-business-icon-badge") {
  $nav = $nav.Replace(
    'className={`grid h-8 w-8',
    'className={`stayfinder-business-icon-badge grid h-8 w-8'
  )
}

Set-Content -LiteralPath $navFile -Value $nav -Encoding UTF8

# 3) CSS-only floating transparent navbar treatment.
# No shellpage geometry, promptbar, chatbot screen, or breakpoint values touched.
$block = @'

/* StayFinder floating transparent navbar.
   Removes hard navbar lines/slabs while keeping icons readable. */
.stayfinder-floating-navbar {
  background: transparent !important;
  border-bottom-width: 0 !important;
  border-color: transparent !important;
  box-shadow: none !important;
}

.stayfinder-floating-navbar::before,
.stayfinder-floating-navbar::after {
  border: 0 !important;
  box-shadow: none !important;
}

.stayfinder-floating-navbar > * {
  border-color: transparent !important;
}

.stayfinder-floating-navbar [class*="border-b"],
.stayfinder-floating-navbar [class*="border-t"] {
  border-color: transparent !important;
}

.stayfinder-floating-navbar [class*="bg-white"],
.stayfinder-floating-navbar [class*="bg-slate"],
.stayfinder-floating-navbar [class*="bg-black"] {
  background-color: transparent !important;
}

.stayfinder-business-icon-badge {
  will-change: transform, box-shadow;
}

/* Keep business icons CTA-like on desktop while allowing responsive flow elsewhere. */
@media (min-width: 1024px) {
  .stayfinder-business-icon-badge {
    transform-origin: center;
  }
}
'@

if ($css -notmatch "StayFinder floating transparent navbar") {
  $css = $css.TrimEnd() + "`r`n" + $block + "`r`n"
}

Set-Content -LiteralPath $cssFile -Value $css -Encoding UTF8

npm run build *> $buildOut
$code = $LASTEXITCODE

Write-Host ""
Write-Host "Navbar backup:"
Write-Host $navBackup
Write-Host ""
Write-Host "CSS backup:"
Write-Host $cssBackup
Write-Host ""
Write-Host "Build output:"
Write-Host $buildOut
Write-Host ""

if ($code -ne 0) {
  Write-Host "Build failed. Send the build output file."
  exit $code
}

Write-Host "Floating transparent navbar applied. Build green."
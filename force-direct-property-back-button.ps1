$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "force-direct-property-back-button-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path -LiteralPath $Path) {
    Copy-Item -LiteralPath $Path -Destination "$Path.bak-force-direct-back-button-$stamp" -Force
    Log "BACKUP: $Path.bak-force-direct-back-button-$stamp"
  }
}

function Write-Utf8NoBom {
  param(
    [string]$Path,
    [string]$Content
  )

  $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
}

"FORCE DIRECT PROPERTY BACK BUTTON" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$propertyFiles = @(
  (Join-Path $root "app\property\[id]\page.tsx"),
  (Join-Path $root "app\properties\[id]\page.tsx")
)

$buttonBlock = @'
      <button
        type="button"
        onClick={() => {
          try {
            window.sessionStorage.setItem("navaxi.demoView.shouldRestore.v3", "yes");
          } catch {
            // Demo-only restore flag.
          }

          if (window.history.length > 1) {
            window.history.back();
          } else {
            window.location.href = "/demo-view";
          }
        }}
        className="navaxi-direct-property-back-button fixed left-3 top-[4.35rem] z-[2147483647] inline-flex items-center justify-center rounded-full border border-white/25 bg-slate-950 px-3 py-2 text-[11px] font-black uppercase tracking-[0.12em] text-white shadow-2xl shadow-slate-950/60 backdrop-blur active:scale-95 md:left-4 md:top-[4.65rem]"
        aria-label="Back to Listings"
      >
        ← Back to Listings
      </button>

'@

foreach ($file in $propertyFiles) {
  if (!(Test-Path -LiteralPath $file)) {
    Log "SKIPPED missing: $file"
    continue
  }

  Backup-File $file

  $content = [System.IO.File]::ReadAllText($file)
  $original = $content

  # Remove BOM/mojibake before use client.
  $content = $content.TrimStart([char]0xFEFF)
  $content = $content -replace '^∩╗┐', ''

  # Remove broken old direct imports/JSX, if any.
  $content = [regex]::Replace(
    $content,
    '^\s*import\s+PropertyBackToBrowseButton\s+from\s+["'']@/components/PropertyBackToBrowseButton["''];\s*\r?\n',
    '',
    [System.Text.RegularExpressions.RegexOptions]::Multiline
  )

  $content = [regex]::Replace(
    $content,
    '\s*<PropertyBackToBrowseButton\s*/>',
    ''
  )

  # Ensure "use client" stays first.
  if ($content -match '"use client";') {
    $content = [regex]::Replace(
      $content,
      '(?s)^\s*.*?("use client";)',
      '$1',
      1
    )
  } else {
    $content = '"use client";' + "`r`n`r`n" + $content
  }

  # Insert direct button once, immediately inside first <main>.
  if ($content -notmatch "navaxi-direct-property-back-button") {
    if ($content -match '<main\b') {
      $content = [regex]::Replace(
        $content,
        '(<main\b[^>]*>)',
        "`$1`r`n$buttonBlock",
        1
      )

      Log "PATCHED: inserted direct fixed back button inside first <main> in $file"
    } else {
      Log "WARNING: no <main> found in $file; button not inserted"
    }
  } else {
    Log "SKIPPED: direct back button already present in $file"
  }

  if ($content -ne $original) {
    Write-Utf8NoBom -Path $file -Content $content
    Log "SAVED: $file"
  } else {
    Log "NO CHANGE: $file"
  }
}

# Add force-visible CSS.
$globalsFile = Join-Path $root "app\globals.css"

if (Test-Path $globalsFile) {
  Copy-Item $globalsFile "$globalsFile.bak-force-direct-back-button-$stamp" -Force
  $globals = Get-Content -Raw -Path $globalsFile

  $cssBlock = @'

/* =========================================================
   Navaxi Direct Property Back Button
   Force visible fixed button on property detail pages.
   ========================================================= */
.navaxi-direct-property-back-button {
  display: inline-flex !important;
  visibility: visible !important;
  opacity: 1 !important;
  pointer-events: auto !important;
  position: fixed !important;
  z-index: 2147483647 !important;
}
'@

  if ($globals -notmatch "Navaxi Direct Property Back Button") {
    Add-Content -Path $globalsFile -Value $cssBlock -Encoding UTF8
    Log "PATCHED: added force-visible CSS"
  } else {
    Log "SKIPPED: force-visible CSS already exists"
  }
}

Log ""
Log "SUMMARY"
Log "Direct fixed back button inserted into property page <main>."
Log "No imports inserted above use client."
Log "Button sets restore flag, then history.back(), fallback /demo-view."

Write-Host ""
Write-Host "Direct property back button patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-direct-back-button.txt"
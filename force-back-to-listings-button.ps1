$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "force-back-to-listings-button-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-force-back-button-$stamp" -Force
    Log "BACKUP: $Path.bak-force-back-button-$stamp"
  }
}

"FORCE BACK TO LISTINGS BUTTON" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$componentsDir = Join-Path $root "components"
if (!(Test-Path $componentsDir)) {
  New-Item -ItemType Directory -Path $componentsDir | Out-Null
}

$buttonFile = Join-Path $componentsDir "PropertyBackToBrowseButton.tsx"
$layoutFile = Join-Path $root "app\layout.tsx"
$globalsFile = Join-Path $root "app\globals.css"

if (!(Test-Path $layoutFile)) {
  throw "Missing app\layout.tsx"
}

if (!(Test-Path $globalsFile)) {
  throw "Missing app\globals.css"
}

# -------------------------------------------------------------------
# 1. Strong client button: supports /property and /properties.
# -------------------------------------------------------------------

Backup-File $buttonFile

$buttonCode = @'
"use client";

import { usePathname, useRouter } from "next/navigation";

const RESTORE_FLAG_KEY = "navaxi.demoView.shouldRestore.v3";

function isPropertyRoute(pathname: string) {
  return (
    pathname === "/property" ||
    pathname.startsWith("/property/") ||
    pathname === "/properties" ||
    pathname.startsWith("/properties/")
  );
}

export default function PropertyBackToBrowseButton() {
  const pathname = usePathname() || "/";
  const router = useRouter();

  if (!isPropertyRoute(pathname)) return null;

  function goBackToListings() {
    try {
      window.sessionStorage.setItem(RESTORE_FLAG_KEY, "yes");
    } catch {
      // Demo only.
    }

    if (typeof window !== "undefined" && window.history.length > 1) {
      window.history.back();
      return;
    }

    router.push("/demo-view");
  }

  return (
    <button
      type="button"
      onClick={goBackToListings}
      className="navaxi-property-back-to-listings fixed left-3 top-[4.35rem] z-[2147483647] rounded-full border border-white/25 bg-slate-950 px-3 py-2 text-[11px] font-black uppercase tracking-[0.12em] text-white shadow-2xl shadow-slate-950/60 backdrop-blur active:scale-95 md:left-4 md:top-[4.65rem]"
      aria-label="Back to Listings"
    >
      ← Back to Listings
    </button>
  );
}
'@

Set-Content -Path $buttonFile -Value $buttonCode -Encoding UTF8
Log "REPLACED: components\PropertyBackToBrowseButton.tsx"

# -------------------------------------------------------------------
# 2. Force import and mount in app/layout.tsx.
# Previous scripts may have skipped if import existed but mount was missing.
# -------------------------------------------------------------------

Backup-File $layoutFile
$layout = Get-Content -Raw -Path $layoutFile
$originalLayout = $layout

$importLine = 'import PropertyBackToBrowseButton from "@/components/PropertyBackToBrowseButton";'

if ($layout -notmatch 'PropertyBackToBrowseButton\s+from') {
  $lines = $layout -split "`r?`n"
  $lastImportIndex = -1

  for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -match '^\s*import\s+') {
      $lastImportIndex = $i
    }
  }

  if ($lastImportIndex -ge 0) {
    $before = $lines[0..$lastImportIndex]
    $after = @()
    if ($lastImportIndex + 1 -lt $lines.Count) {
      $after = $lines[($lastImportIndex + 1)..($lines.Count - 1)]
    }
    $lines = @($before + $importLine + $after)
    $layout = $lines -join "`r`n"
  } else {
    $layout = $importLine + "`r`n" + $layout
  }

  Log "PATCHED: added PropertyBackToBrowseButton import to layout"
}

if ($layout -notmatch '<PropertyBackToBrowseButton\s*/>') {
  $layout = [regex]::Replace(
    $layout,
    '(<body\b[^>]*>)',
    "`$1`r`n        <PropertyBackToBrowseButton />",
    1
  )

  Log "PATCHED: mounted PropertyBackToBrowseButton inside body"
}

if ($layout -ne $originalLayout) {
  Set-Content -Path $layoutFile -Value $layout -Encoding UTF8
} else {
  Log "OK: layout already had import and mount"
}

# -------------------------------------------------------------------
# 3. Also insert directly into property detail page files if present.
# This is backup visibility even if layout mount fails.
# -------------------------------------------------------------------

$propertyFiles = @(
  (Join-Path $root "app\property\[id]\page.tsx"),
  (Join-Path $root "app\properties\[id]\page.tsx")
)

foreach ($file in $propertyFiles) {
  if (!(Test-Path -LiteralPath $file)) {
    Log "SKIPPED missing property file: $file"
    continue
  }

  Backup-File $file
  $content = Get-Content -Raw -LiteralPath $file
  $original = $content

  if ($content -notmatch '@/components/PropertyBackToBrowseButton') {
    $content = $importLine + "`r`n" + $content
    Log "PATCHED: added PropertyBackToBrowseButton import to $file"
  }

  if ($content -notmatch '<PropertyBackToBrowseButton\s*/>') {
    # Insert just after the first opening main/section/div in the returned JSX.
    if ($content -match '<main\b') {
      $content = [regex]::Replace(
        $content,
        '(<main\b[^>]*>)',
        "`$1`r`n      <PropertyBackToBrowseButton />",
        1
      )
    } else {
      $content = [regex]::Replace(
        $content,
        '(return\s*\(\s*)',
        "`$1`r`n    <>`r`n      <PropertyBackToBrowseButton />`r`n",
        1
      )

      $content = [regex]::Replace(
        $content,
        '(\s*\);\s*\}\s*)$',
        "`r`n    </>`r`n  );`r`n}",
        1
      )
    }

    Log "PATCHED: inserted PropertyBackToBrowseButton JSX into $file"
  }

  if ($content -ne $original) {
    Set-Content -LiteralPath $file -Value $content -Encoding UTF8
  } else {
    Log "NO CHANGE: $file"
  }
}

# -------------------------------------------------------------------
# 4. CSS nuclear visibility for the button.
# -------------------------------------------------------------------

Backup-File $globalsFile
$globals = Get-Content -Raw -Path $globalsFile

$cssBlock = @'

/* =========================================================
   Navaxi Property Back To Listings Button
   Force visible above property image/detail pages.
   ========================================================= */
.navaxi-property-back-to-listings {
  display: inline-flex !important;
  align-items: center !important;
  justify-content: center !important;
  pointer-events: auto !important;
  visibility: visible !important;
  opacity: 1 !important;
  position: fixed !important;
  z-index: 2147483647 !important;
}
'@

if ($globals -notmatch "Navaxi Property Back To Listings Button") {
  Add-Content -Path $globalsFile -Value $cssBlock -Encoding UTF8
  Log "PATCHED: added force-visible CSS for back button"
} else {
  Log "SKIPPED: force-visible CSS already exists"
}

Log ""
Log "SUMMARY"
Log "Back button supports /property/* and /properties/*."
Log "Forced import + mount in app/layout.tsx."
Log "Inserted directly into property detail page files if present."
Log "Added force-visible CSS."
Log "No demo-view styling changes."

Write-Host ""
Write-Host "Force back button patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-force-back-button.txt"
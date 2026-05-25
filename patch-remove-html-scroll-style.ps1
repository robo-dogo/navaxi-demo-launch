$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "remove-html-scroll-style-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-remove-html-scroll-style-$stamp" -Force
    Log "BACKUP: $Path.bak-remove-html-scroll-style-$stamp"
  }
}

function Add-LayoutComponent {
  param(
    [string]$LayoutFile,
    [string]$ComponentName,
    [string]$ImportLine
  )

  $layout = Get-Content -Raw -Path $LayoutFile

  if ($layout -notmatch $ComponentName) {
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

      $lines = @($before + $ImportLine + $after)
      $layout = $lines -join "`r`n"
    } else {
      $layout = $ImportLine + "`r`n" + $layout
    }

    $layout = [regex]::Replace(
      $layout,
      '(<body\b[^>]*>)',
      "`$1`r`n        <$ComponentName />",
      1
    )

    Set-Content -Path $LayoutFile -Value $layout -Encoding UTF8
    Log "PATCHED: mounted $ComponentName in app\layout.tsx"
  } else {
    Log "SKIPPED: $ComponentName already mounted"
  }
}

"PATCH: REMOVE ROOT HTML SCROLL STYLE" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$layoutFile = Join-Path $root "app\layout.tsx"
$componentsDir = Join-Path $root "components"

if (!(Test-Path $layoutFile)) {
  throw "Missing app\layout.tsx"
}

if (!(Test-Path $componentsDir)) {
  New-Item -ItemType Directory -Path $componentsDir | Out-Null
}

# -------------------------------------------------------------------
# 1. Remove any source-level style prop from <html ...>.
# Desired output: <html lang="en">
# -------------------------------------------------------------------

Backup-File $layoutFile
$layout = Get-Content -Raw -Path $layoutFile
$originalLayout = $layout

# Remove JSX style prop on html tag.
$layout = [regex]::Replace(
  $layout,
  '(<html\b[^>]*?)\s+style=\{\{[^>]*?\}\}',
  '$1'
)

# Remove string style attr on html tag, if any.
$layout = [regex]::Replace(
  $layout,
  '(<html\b[^>]*?)\s+style="[^"]*"',
  '$1'
)

# Clean the exact bad form if it exists.
$layout = $layout.Replace(
  '<html lang="en" style="overflow: hidden; overscroll-behavior: none;">',
  '<html lang="en">'
)

if ($layout -ne $originalLayout) {
  Set-Content -Path $layoutFile -Value $layout -Encoding UTF8
  Log "PATCHED: removed style attribute/prop from <html> in app\layout.tsx"
} else {
  Log "NO CHANGE: no source-level html style found in app\layout.tsx"
}

# -------------------------------------------------------------------
# 2. Runtime cleaner for /demo-view only.
# It clears the bad inline html style if copied shell code sets it later.
# No observer loop. No scroll manipulation beyond clearing root locks.
# -------------------------------------------------------------------

$cleanerFile = Join-Path $componentsDir "DemoViewHtmlStyleCleaner.tsx"
Backup-File $cleanerFile

$cleanerCode = @'
"use client";

import { useEffect } from "react";
import { usePathname } from "next/navigation";

function isDemoView(pathname: string) {
  return pathname === "/demo-view" || pathname.startsWith("/demo-view/");
}

function clearHtmlScrollLocks() {
  const html = document.documentElement;

  html.style.removeProperty("overflow");
  html.style.removeProperty("overflow-y");
  html.style.removeProperty("overscroll-behavior");
  html.style.removeProperty("overscroll-behavior-y");
  html.style.removeProperty("height");
  html.style.removeProperty("position");
  html.style.removeProperty("touch-action");

  // If no inline styles remain, remove the empty style attribute completely.
  if ((html.getAttribute("style") || "").trim() === "") {
    html.removeAttribute("style");
  }
}

export default function DemoViewHtmlStyleCleaner() {
  const pathname = usePathname() || "/";

  useEffect(() => {
    if (!isDemoView(pathname)) return;

    clearHtmlScrollLocks();

    const timers = [
      window.setTimeout(clearHtmlScrollLocks, 100),
      window.setTimeout(clearHtmlScrollLocks, 500),
      window.setTimeout(clearHtmlScrollLocks, 1200),
    ];

    return () => {
      timers.forEach((timer) => window.clearTimeout(timer));
    };
  }, [pathname]);

  return null;
}
'@

Set-Content -Path $cleanerFile -Value $cleanerCode -Encoding UTF8
Log "CREATED/UPDATED: components\DemoViewHtmlStyleCleaner.tsx"

# -------------------------------------------------------------------
# 3. Mount cleaner.
# -------------------------------------------------------------------

Backup-File $layoutFile
Add-LayoutComponent `
  -LayoutFile $layoutFile `
  -ComponentName "DemoViewHtmlStyleCleaner" `
  -ImportLine 'import DemoViewHtmlStyleCleaner from "@/components/DemoViewHtmlStyleCleaner";'

Log ""
Log "SUMMARY"
Log "Removed source-level html style if present."
Log "Added /demo-view-only runtime cleaner for bad html inline scroll style."
Log "No shellpage edits."
Log "No visual styling edits."

Write-Host ""
Write-Host "Root html scroll style removal patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-html-style-cleaner.txt"
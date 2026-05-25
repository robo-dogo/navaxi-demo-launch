$ErrorActionPreference = "Stop"

$root = Get-Location
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupDir = Join-Path $outDir "backup-shellpage-panel-edge-and-scrolllock-v3-$stamp"
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null

$shellPageFile = Join-Path $root "app\shellpage\page.tsx"
$buildOut = Join-Path $outDir "shellpage-panel-edge-and-scrolllock-v3-build-$stamp.txt"

if (-not (Test-Path $shellPageFile)) {
  throw "Missing app\shellpage\page.tsx"
}

Copy-Item -LiteralPath $shellPageFile -Destination (Join-Path $backupDir "shellpage-before-v3.tsx")

$content = Get-Content -LiteralPath $shellPageFile -Raw

# ------------------------------------------------------------
# 1) Add useEffect for scroll lock.
# ------------------------------------------------------------
$content = $content.Replace(
  'import { FormEvent, useState } from "react";',
  'import { FormEvent, useEffect, useState } from "react";'
)

$scrollLockAnchor = @'
  const selectedProperty =
'@

$scrollLockBlock = @'
  useEffect(() => {
    const previousBodyOverflow = document.body.style.overflow;
    const previousHtmlOverscroll = document.documentElement.style.overscrollBehavior;
    const previousBodyOverscroll = document.body.style.overscrollBehavior;

    if (isOpen) {
      document.body.style.overflow = "hidden";
      document.documentElement.style.overscrollBehavior = "none";
      document.body.style.overscrollBehavior = "none";
    }

    return () => {
      document.body.style.overflow = previousBodyOverflow;
      document.documentElement.style.overscrollBehavior = previousHtmlOverscroll;
      document.body.style.overscrollBehavior = previousBodyOverscroll;
    };
  }, [isOpen]);

  const selectedProperty =
'@

if (-not $content.Contains($scrollLockAnchor)) {
  throw "Could not find selectedProperty anchor for scroll lock insert."
}

if (-not $content.Contains('document.body.style.overflow = "hidden";')) {
  $content = $content.Replace($scrollLockAnchor, $scrollLockBlock)
}

# ------------------------------------------------------------
# 2) Make the opened shell panel expand to the opposite edge of promptbar.
#    Promptbar remains untouched/fixed.
# ------------------------------------------------------------
$oldPanelClass = 'className="fixed inset-x-0 bottom-[3.65rem] top-[8.15rem] z-40 mx-auto w-full px-3 md:bottom-[3.85rem] md:top-[8.35rem] lg:bottom-[5.6rem] lg:top-[4.75rem] lg:px-6"'

$newPanelClass = 'className="fixed inset-x-0 bottom-[3.35rem] top-[7.65rem] z-40 mx-auto w-full px-3 md:bottom-[3.45rem] md:top-[7.85rem] lg:bottom-[5.05rem] lg:top-[4.15rem] lg:px-6"'

if (-not $content.Contains($oldPanelClass)) {
  throw "Could not find current open panel class. Stop before patching."
}

$content = $content.Replace($oldPanelClass, $newPanelClass)

Set-Content -LiteralPath $shellPageFile -Value $content -Encoding UTF8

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

Write-Host "Shellpage panel edge + scroll lock v3 complete. Build green."
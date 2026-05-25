$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "demo-view-source-back-button-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-source-back-button-$stamp" -Force
    Log "BACKUP: $Path.bak-source-back-button-$stamp"
  }
}

function Force-MountComponent {
  param(
    [string]$LayoutFile,
    [string]$ComponentName,
    [string]$ImportLine
  )

  $layout = Get-Content -Raw -Path $LayoutFile

  $layout = [regex]::Replace(
    $layout,
    "import\s+$ComponentName\s+from\s+[""']@/components/$ComponentName[""'];\s*",
    ""
  )

  $layout = [regex]::Replace(
    $layout,
    "\s*<$ComponentName\s*/>",
    ""
  )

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
  Log "FORCED: mounted $ComponentName exactly once"
}

"PATCH: DEMO VIEW SOURCE BACK BUTTON" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$demoViewFile = Join-Path $root "app\demo-view\page.tsx"
$layoutFile = Join-Path $root "app\layout.tsx"
$globalsFile = Join-Path $root "app\globals.css"
$componentsDir = Join-Path $root "components"

if (!(Test-Path $demoViewFile)) {
  throw "Missing app\demo-view\page.tsx"
}

if (!(Test-Path $layoutFile)) {
  throw "Missing app\layout.tsx"
}

if (!(Test-Path $globalsFile)) {
  throw "Missing app\globals.css"
}

if (!(Test-Path $componentsDir)) {
  New-Item -ItemType Directory -Path $componentsDir | Out-Null
}

# -------------------------------------------------------------------
# 1. Make older duplicate internal back systems inert.
# -------------------------------------------------------------------

$oldComponents = @(
  "DemoViewInternalBackButton.tsx",
  "DemoViewInternalBackOverlay.tsx"
)

foreach ($fileName in $oldComponents) {
  $path = Join-Path $componentsDir $fileName

  if (Test-Path $path) {
    Backup-File $path
    $componentName = [System.IO.Path]::GetFileNameWithoutExtension($fileName)

@"
"use client";

export default function $componentName() {
  return null;
}
"@ | Set-Content -Path $path -Encoding UTF8

    Log "PATCHED: made inert components\$fileName"
  }
}

Backup-File $layoutFile
$layout = Get-Content -Raw -Path $layoutFile

foreach ($component in @("DemoViewInternalBackButton", "DemoViewInternalBackOverlay")) {
  $layout = [regex]::Replace(
    $layout,
    "import\s+$component\s+from\s+[""']@/components/$component[""'];\s*",
    ""
  )

  $layout = [regex]::Replace(
    $layout,
    "\s*<$component\s*/>",
    ""
  )
}

Set-Content -Path $layoutFile -Value $layout -Encoding UTF8
Log "PATCHED: removed older internal back imports/mounts from layout"

# -------------------------------------------------------------------
# 2. Insert the actual button directly into app/demo-view/page.tsx
# before the internal detail hero section.
# -------------------------------------------------------------------

Backup-File $demoViewFile
$content = Get-Content -Raw -Path $demoViewFile
$originalContent = $content

$buttonBlock = @'
      <div className="navaxi-demo-detail-source-back-slot">
        <button
          type="button"
          onClick={() => {
            let mode: "grid" | "basic" = "grid";
            let scrollY = 0;

            try {
              const raw = window.sessionStorage.getItem("navaxi.demoView.sourceReturn.v1");

              if (raw) {
                const parsed = JSON.parse(raw) as {
                  mode?: string;
                  scrollY?: number;
                };

                mode = parsed.mode === "basic" ? "basic" : "grid";
                scrollY = typeof parsed.scrollY === "number" ? parsed.scrollY : 0;
              }
            } catch {
              // Demo-only restore fallback.
            }

            const selector =
              mode === "basic"
                ? ".navaxi-demo-view-five-slot-navbar button[aria-label='List view']"
                : ".navaxi-demo-view-five-slot-navbar button[aria-label='Grid view']";

            const modeButton = document.querySelector(selector) as HTMLButtonElement | null;

            if (modeButton) {
              modeButton.click();
            }

            window.setTimeout(() => {
              window.scrollTo({
                top: scrollY,
                behavior: "auto",
              });
            }, 240);
          }}
          className="navaxi-demo-detail-source-back-button"
          aria-label="Back to Listings"
        >
          ← Back to Listings
        </button>
      </div>

'@

if ($content -notmatch "navaxi-demo-detail-source-back-button") {
  $pattern = '(\s*)<section\s+className="relative\s+h-\[56svh\][^"]*"'

  if ([regex]::IsMatch($content, $pattern)) {
    $content = [regex]::Replace(
      $content,
      $pattern,
      "`$1$buttonBlock`$1<section className=`"relative h-[56svh]",
      1
    )

    Log "PATCHED: inserted source-level back button before h-[56svh] detail hero"
  } else {
    # Fallback: insert before first detail hero-like section containing relative + image layout.
    $fallbackPattern = '(\s*)<section\s+className="relative[^"]*"'

    if ([regex]::IsMatch($content, $fallbackPattern)) {
      $content = [regex]::Replace(
        $content,
        $fallbackPattern,
        "`$1$buttonBlock`$1<section className=`"relative",
        1
      )

      Log "PATCHED: inserted source-level back button before first relative section fallback"
    } else {
      Log "WARNING: could not find internal detail hero section in app\demo-view\page.tsx"
    }
  }
} else {
  Log "SKIPPED: source-level back button already present"
}

if ($content -ne $originalContent) {
  Set-Content -Path $demoViewFile -Value $content -Encoding UTF8
  Log "SAVED: app\demo-view\page.tsx"
}

# -------------------------------------------------------------------
# 3. Create one non-visual memory component.
# It only saves mode/scroll before opening internal detail.
# -------------------------------------------------------------------

$memoryFile = Join-Path $componentsDir "DemoViewSourceReturnMemory.tsx"
Backup-File $memoryFile

$memoryCode = @'
"use client";

import { useEffect } from "react";
import { usePathname } from "next/navigation";

const STORAGE_KEY = "navaxi.demoView.sourceReturn.v1";

function isDemoView(pathname: string) {
  return pathname === "/demo-view" || pathname.startsWith("/demo-view/");
}

function textOf(element: Element | null) {
  return element?.textContent?.trim().toLowerCase() || "";
}

function isInternalDetailVisible() {
  const bodyText = document.body.textContent?.toLowerCase() || "";

  return (
    bodyText.includes("description") &&
    bodyText.includes("details") &&
    (bodyText.includes("contact owner") ||
      bodyText.includes("report listing") ||
      bodyText.includes("ai property intelligence"))
  );
}

function detectMode(target: HTMLElement | null): "grid" | "basic" {
  if (target?.closest(".navaxi-demo-basic-card")) return "basic";

  const basicButton = document.querySelector(
    ".navaxi-demo-view-five-slot-navbar button[aria-label='List view']"
  ) as HTMLElement | null;

  if (basicButton) {
    const cls = String(basicButton.getAttribute("class") || "").toLowerCase();
    if (cls.includes("emerald")) return "basic";
  }

  return "grid";
}

function saveReturnState(target: HTMLElement | null) {
  try {
    window.sessionStorage.setItem(
      STORAGE_KEY,
      JSON.stringify({
        mode: detectMode(target),
        scrollY: window.scrollY || document.documentElement.scrollTop || 0,
        savedAt: Date.now(),
      })
    );
  } catch {
    // Demo only.
  }
}

export default function DemoViewSourceReturnMemory() {
  const pathname = usePathname() || "/";

  useEffect(() => {
    if (!isDemoView(pathname)) return;

    function handleClick(event: MouseEvent) {
      const target = event.target as HTMLElement | null;
      if (!target) return;

      // Do not overwrite return position while already in internal detail.
      if (isInternalDetailVisible()) return;

      const clickable = target.closest("button,a") as HTMLElement | null;
      const label = textOf(clickable);
      const article = target.closest("article");

      const ignored =
        label.includes("like") ||
        label.includes("save") ||
        label.includes("share") ||
        label.includes("contact") ||
        label.includes("report") ||
        label.includes("map") ||
        label.includes("use ai") ||
        label.includes("back") ||
        label.includes("list");

      const opensDetail =
        label.includes("detail") ||
        label.includes("details") ||
        label.includes("open") ||
        Boolean(article);

      if (opensDetail && !ignored) {
        saveReturnState(target);
      }
    }

    document.addEventListener("click", handleClick, true);

    return () => {
      document.removeEventListener("click", handleClick, true);
    };
  }, [pathname]);

  return null;
}
'@

Set-Content -Path $memoryFile -Value $memoryCode -Encoding UTF8
Log "CREATED/UPDATED: components\DemoViewSourceReturnMemory.tsx"

# Force mount source memory once.
Backup-File $layoutFile
Force-MountComponent `
  -LayoutFile $layoutFile `
  -ComponentName "DemoViewSourceReturnMemory" `
  -ImportLine 'import DemoViewSourceReturnMemory from "@/components/DemoViewSourceReturnMemory";'

# -------------------------------------------------------------------
# 4. CSS for source-level button.
# -------------------------------------------------------------------

Backup-File $globalsFile
$globals = Get-Content -Raw -Path $globalsFile

$cssBlock = @'

/* =========================================================
   Navaxi Demo View Source-Level Back Button
   This is inserted directly into app/demo-view/page.tsx internal
   detail markup, before the hero image section.
   ========================================================= */
.navaxi-demo-detail-source-back-slot {
  position: sticky;
  top: 3.35rem;
  z-index: 2147483646;
  display: flex !important;
  justify-content: flex-start;
  padding: 0.55rem 0.75rem;
  background: rgba(248, 250, 252, 0.96);
  border-bottom: 1px solid rgba(148, 163, 184, 0.25);
  backdrop-filter: blur(10px);
  pointer-events: auto !important;
}

.navaxi-demo-detail-source-back-button {
  display: inline-flex !important;
  align-items: center;
  justify-content: center;
  border-radius: 9999px;
  border: 1px solid rgba(15, 23, 42, 0.12);
  background: rgb(15, 23, 42);
  color: white;
  padding: 0.65rem 0.9rem;
  font-size: 11px;
  font-weight: 900;
  letter-spacing: 0.12em;
  text-transform: uppercase;
  box-shadow: 0 14px 35px rgba(15, 23, 42, 0.22);
  pointer-events: auto !important;
}
'@

if ($globals -notmatch "Navaxi Demo View Source-Level Back Button") {
  Add-Content -Path $globalsFile -Value $cssBlock -Encoding UTF8
  Log "PATCHED: added source-level back button CSS"
} else {
  Log "SKIPPED: source-level back button CSS already exists"
}

Log ""
Log "SUMMARY"
Log "Stopped using route/property overlays."
Log "Made old internal back overlay systems inert."
Log "Inserted button directly into app/demo-view/page.tsx before internal detail hero."
Log "Added simple source return memory for grid/basic + scroll."
Log "No /property route reliance."
Log "No /shellpage edits."

Write-Host ""
Write-Host "Source-level demo-view back button patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-source-back-button.txt"
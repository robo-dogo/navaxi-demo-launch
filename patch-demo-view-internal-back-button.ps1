$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "demo-view-internal-back-button-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-demo-view-internal-back-button-$stamp" -Force
    Log "BACKUP: $Path.bak-demo-view-internal-back-button-$stamp"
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

"PATCH: DEMO VIEW INTERNAL BACK BUTTON" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$componentsDir = Join-Path $root "components"
if (!(Test-Path $componentsDir)) {
  New-Item -ItemType Directory -Path $componentsDir | Out-Null
}

$layoutFile = Join-Path $root "app\layout.tsx"
$globalsFile = Join-Path $root "app\globals.css"

if (!(Test-Path $layoutFile)) {
  throw "Missing app\layout.tsx"
}

if (!(Test-Path $globalsFile)) {
  throw "Missing app\globals.css"
}

$componentFile = Join-Path $componentsDir "DemoViewInternalBackButton.tsx"
Backup-File $componentFile

$componentCode = @'
"use client";

import { useEffect } from "react";
import { usePathname } from "next/navigation";

const STORAGE_KEY = "navaxi.demoView.internalReturn.v1";

type ReturnState = {
  mode: "grid" | "basic";
  scrollY: number;
  savedAt: number;
};

function isDemoView(pathname: string) {
  return pathname === "/demo-view" || pathname.startsWith("/demo-view/");
}

function textOf(element: Element | null) {
  return element?.textContent?.trim().toLowerCase() || "";
}

function detectMode(target?: HTMLElement | null): "grid" | "basic" {
  if (target?.closest(".navaxi-demo-basic-card")) return "basic";

  const basicCards = document.querySelectorAll(".navaxi-demo-basic-card");
  if (basicCards.length > 0) return "basic";

  const buttons = Array.from(document.querySelectorAll("button,a")) as HTMLElement[];

  const activeBasic = buttons.find((button) => {
    const text = textOf(button);
    const cls = String(button.getAttribute("class") || "").toLowerCase();

    return (
      text.includes("basic") &&
      (cls.includes("emerald") ||
        cls.includes("active") ||
        button.getAttribute("aria-pressed") === "true")
    );
  });

  return activeBasic ? "basic" : "grid";
}

function saveReturnState(target?: HTMLElement | null) {
  try {
    const state: ReturnState = {
      mode: detectMode(target),
      scrollY: window.scrollY || document.documentElement.scrollTop || 0,
      savedAt: Date.now(),
    };

    window.sessionStorage.setItem(STORAGE_KEY, JSON.stringify(state));
  } catch {
    // Demo only.
  }
}

function readReturnState(): ReturnState {
  try {
    const raw = window.sessionStorage.getItem(STORAGE_KEY);
    if (!raw) {
      return { mode: "grid", scrollY: 0, savedAt: Date.now() };
    }

    const parsed = JSON.parse(raw) as Partial<ReturnState>;

    return {
      mode: parsed.mode === "basic" ? "basic" : "grid",
      scrollY: typeof parsed.scrollY === "number" ? parsed.scrollY : 0,
      savedAt: typeof parsed.savedAt === "number" ? parsed.savedAt : Date.now(),
    };
  } catch {
    return { mode: "grid", scrollY: 0, savedAt: Date.now() };
  }
}

function clickMode(mode: "grid" | "basic") {
  const navbarButton =
    mode === "basic"
      ? (document.querySelector(".navaxi-demo-view-five-slot-navbar button[aria-label='List view']") as HTMLButtonElement | null)
      : (document.querySelector(".navaxi-demo-view-five-slot-navbar button[aria-label='Grid view']") as HTMLButtonElement | null);

  if (navbarButton) {
    navbarButton.click();
    return;
  }

  const buttons = Array.from(document.querySelectorAll("button,a")) as HTMLElement[];

  const fallback = buttons.find((button) => {
    const text = textOf(button);

    if (mode === "basic") {
      return text.includes("basic");
    }

    return text.includes("grid") || text.includes("browse") || text.includes("photo");
  });

  fallback?.click();
}

function looksLikeInternalDetail() {
  if (!isDemoView(window.location.pathname)) return false;

  const pageText = document.body.textContent?.toLowerCase() || "";

  const hasDetailWords =
    pageText.includes("description") &&
    pageText.includes("details") &&
    (pageText.includes("contact owner") || pageText.includes("report listing"));

  const hasHero =
    Boolean(document.querySelector("section.relative img")) ||
    Boolean(document.querySelector("section img"));

  return hasDetailWords && hasHero;
}

function findHeroSection() {
  const sections = Array.from(document.querySelectorAll<HTMLElement>("section"));

  return sections.find((section) => {
    const hasImage = Boolean(section.querySelector("img"));
    const cls = String(section.getAttribute("class") || "");

    return hasImage && (cls.includes("relative") || cls.includes("h-[56svh]"));
  }) || null;
}

function removeExistingButton() {
  document
    .querySelectorAll(".navaxi-demo-internal-back-slot")
    .forEach((element) => element.remove());
}

function injectButton() {
  if (!looksLikeInternalDetail()) {
    removeExistingButton();
    return;
  }

  if (document.querySelector(".navaxi-demo-internal-back-slot")) return;

  const hero = findHeroSection();
  if (!hero || !hero.parentElement) return;

  const slot = document.createElement("div");
  slot.className = "navaxi-demo-internal-back-slot";

  const button = document.createElement("button");
  button.type = "button";
  button.className = "navaxi-demo-internal-back-button";
  button.textContent = "← Back to Listings";

  button.addEventListener("click", () => {
    const state = readReturnState();

    clickMode(state.mode);

    window.setTimeout(() => {
      window.scrollTo({
        top: state.scrollY,
        behavior: "auto",
      });
    }, 180);
  });

  slot.appendChild(button);
  hero.parentElement.insertBefore(slot, hero);
}

export default function DemoViewInternalBackButton() {
  const pathname = usePathname() || "/";

  useEffect(() => {
    if (!isDemoView(pathname)) return;

    function handleClick(event: MouseEvent) {
      const target = event.target as HTMLElement | null;
      if (!target) return;

      const button = target.closest("button,a") as HTMLElement | null;
      const label = textOf(button);
      const article = target.closest("article");

      const action =
        label.includes("like") ||
        label.includes("save") ||
        label.includes("share") ||
        label.includes("contact") ||
        label.includes("report") ||
        label.includes("map") ||
        label.includes("use ai");

      const opensDetail =
        label.includes("detail") ||
        label.includes("details") ||
        label.includes("open") ||
        Boolean(article);

      if (opensDetail && !action) {
        saveReturnState(target);
      }
    }

    function run() {
      injectButton();
    }

    run();

    const timers = [
      window.setTimeout(run, 120),
      window.setTimeout(run, 400),
      window.setTimeout(run, 900),
      window.setTimeout(run, 1500),
    ];

    document.addEventListener("click", handleClick, true);

    return () => {
      timers.forEach((timer) => window.clearTimeout(timer));
      document.removeEventListener("click", handleClick, true);
      removeExistingButton();
    };
  }, [pathname]);

  return null;
}
'@

Set-Content -Path $componentFile -Value $componentCode -Encoding UTF8
Log "CREATED/UPDATED: components\DemoViewInternalBackButton.tsx"

Backup-File $layoutFile
Add-LayoutComponent `
  -LayoutFile $layoutFile `
  -ComponentName "DemoViewInternalBackButton" `
  -ImportLine 'import DemoViewInternalBackButton from "@/components/DemoViewInternalBackButton";'

Backup-File $globalsFile
$globals = Get-Content -Raw -Path $globalsFile

$cssBlock = @'

/* =========================================================
   Navaxi Demo View Internal Detail Back Button
   This button appears inside /demo-view's internal property detail,
   directly above the image hero section.
   ========================================================= */
.navaxi-demo-internal-back-slot {
  position: sticky;
  top: 3.25rem;
  z-index: 2147483646;
  display: flex;
  justify-content: flex-start;
  padding: 0.55rem 0.75rem;
  background: rgba(248, 250, 252, 0.96);
  backdrop-filter: blur(10px);
  border-bottom: 1px solid rgba(148, 163, 184, 0.25);
}

.navaxi-demo-internal-back-button {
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

if ($globals -notmatch "Navaxi Demo View Internal Detail Back Button") {
  Add-Content -Path $globalsFile -Value $cssBlock -Encoding UTF8
  Log "PATCHED: added internal detail back button CSS"
} else {
  Log "SKIPPED: internal detail back button CSS already exists"
}

Log ""
Log "SUMMARY"
Log "Confirmed target: /demo-view internal detail, not /property route."
Log "Added DOM-level button directly above internal detail hero image."
Log "Stores mode/scroll before opening detail."
Log "Back button returns to grid/basic and restores scroll."
Log "No /property route patches. No /shellpage edits."

Write-Host ""
Write-Host "Demo-view internal back button patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-internal-back-button.txt"
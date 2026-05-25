$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "back-to-listings-restore-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-back-to-listings-restore-$stamp" -Force
    Log "BACKUP: $Path.bak-back-to-listings-restore-$stamp"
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

"PATCH: BACK TO LISTINGS + RESTORE BROWSE POSITION" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$componentsDir = Join-Path $root "components"
if (!(Test-Path $componentsDir)) {
  New-Item -ItemType Directory -Path $componentsDir | Out-Null
}

$layoutFile = Join-Path $root "app\layout.tsx"

if (!(Test-Path $layoutFile)) {
  throw "Missing app\layout.tsx"
}

# -------------------------------------------------------------------
# 1. DemoViewReturnMemory:
# Store /demo-view mode + scroll before property detail opens.
# Restore mode + scroll when user returns.
# -------------------------------------------------------------------

$returnMemoryFile = Join-Path $componentsDir "DemoViewReturnMemory.tsx"
Backup-File $returnMemoryFile

$returnMemoryCode = @'
"use client";

import { useEffect } from "react";
import { usePathname } from "next/navigation";

const STORAGE_KEY = "navaxi.demoView.returnState.v3";
const RESTORE_FLAG_KEY = "navaxi.demoView.shouldRestore.v3";

type DemoMode = "grid" | "basic";

type ReturnState = {
  route: "/demo-view";
  mode: DemoMode;
  scrollY: number;
  propertyId?: string;
  savedAt: number;
};

function isDemoView(pathname: string) {
  return pathname === "/demo-view" || pathname.startsWith("/demo-view/");
}

function textOf(element: Element | null) {
  return element?.textContent?.trim().toLowerCase() || "";
}

function getCurrentMode(target: HTMLElement | null): DemoMode {
  if (target?.closest(".navaxi-demo-basic-card")) return "basic";

  const activeBasicButtons = Array.from(document.querySelectorAll("button,a")).filter((item) => {
    const element = item as HTMLElement;
    const text = textOf(element);
    const cls = String(element.getAttribute("class") || "").toLowerCase();

    return (
      text.includes("basic") &&
      (cls.includes("emerald") ||
        cls.includes("active") ||
        element.getAttribute("aria-pressed") === "true")
    );
  });

  if (activeBasicButtons.length > 0) return "basic";

  const basicCards = document.querySelectorAll(".navaxi-demo-basic-card");
  if (basicCards.length > 0) return "basic";

  return "grid";
}

function getPropertyId(target: HTMLElement | null) {
  if (!target) return undefined;

  const link = target.closest('a[href*="/property/"]') as HTMLAnchorElement | null;
  const href = link?.getAttribute("href") || "";
  const match = href.match(/\/property\/([^/?#]+)/);

  if (match?.[1]) return decodeURIComponent(match[1]);

  const carrier = target.closest("[data-property-id], [data-id], [id]") as HTMLElement | null;

  return (
    carrier?.getAttribute("data-property-id") ||
    carrier?.getAttribute("data-id") ||
    carrier?.id ||
    undefined
  );
}

function saveReturnState(target: HTMLElement | null) {
  try {
    const state: ReturnState = {
      route: "/demo-view",
      mode: getCurrentMode(target),
      scrollY: window.scrollY || document.documentElement.scrollTop || 0,
      propertyId: getPropertyId(target),
      savedAt: Date.now(),
    };

    window.sessionStorage.setItem(STORAGE_KEY, JSON.stringify(state));
  } catch {
    // Demo only.
  }
}

function readReturnState(): ReturnState | null {
  try {
    const raw = window.sessionStorage.getItem(STORAGE_KEY);
    if (!raw) return null;

    const parsed = JSON.parse(raw) as Partial<ReturnState>;

    if (parsed.route !== "/demo-view") return null;

    const savedAt = typeof parsed.savedAt === "number" ? parsed.savedAt : 0;
    if (!savedAt || Date.now() - savedAt > 1000 * 60 * 60 * 8) return null;

    return {
      route: "/demo-view",
      mode: parsed.mode === "basic" ? "basic" : "grid",
      scrollY: typeof parsed.scrollY === "number" ? parsed.scrollY : 0,
      propertyId: typeof parsed.propertyId === "string" ? parsed.propertyId : undefined,
      savedAt,
    };
  } catch {
    return null;
  }
}

function clickMode(mode: DemoMode) {
  const buttons = Array.from(document.querySelectorAll("button,a")) as HTMLElement[];

  const targetButton = buttons.find((button) => {
    if (button.closest(".navaxi-demo-view-five-slot-navbar")) return false;

    const text = textOf(button);

    if (mode === "basic") {
      return text === "basic" || text.includes("basic view") || text.includes("basic");
    }

    return (
      text === "grid" ||
      text.includes("grid view") ||
      text.includes("photo grid") ||
      text.includes("browse")
    );
  });

  targetButton?.click();
}

function restoreReturnState() {
  const shouldRestore = window.sessionStorage.getItem(RESTORE_FLAG_KEY) === "yes";
  const state = readReturnState();

  if (!state && !shouldRestore) return;

  if (state?.mode) {
    window.setTimeout(() => {
      clickMode(state.mode);

      window.setTimeout(() => {
        window.scrollTo({
          top: state.scrollY,
          behavior: "auto",
        });
      }, 180);
    }, 180);
  }

  window.sessionStorage.removeItem(RESTORE_FLAG_KEY);
}

export default function DemoViewReturnMemory() {
  const pathname = usePathname() || "/";

  useEffect(() => {
    if (!isDemoView(pathname)) return;

    restoreReturnState();

    function handleClick(event: MouseEvent) {
      const target = event.target as HTMLElement | null;
      if (!target) return;

      const link = target.closest('a[href*="/property/"]');
      const clickable = target.closest("button,a") as HTMLElement | null;
      const label = textOf(clickable);
      const article = target.closest("article");

      const safeAction =
        label.includes("like") ||
        label.includes("save") ||
        label.includes("share") ||
        label.includes("workspace") ||
        label.includes("build") ||
        label.includes("support") ||
        label.includes("list");

      const opensProperty =
        Boolean(link) ||
        label.includes("detail") ||
        label.includes("details") ||
        label.includes("open property") ||
        (Boolean(article) && !safeAction);

      if (opensProperty) {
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

Set-Content -Path $returnMemoryFile -Value $returnMemoryCode -Encoding UTF8
Log "CREATED/UPDATED: components\DemoViewReturnMemory.tsx"

# -------------------------------------------------------------------
# 2. PropertyBackToBrowseButton:
# Fixed clear button on /property/[id].
# It sets restore flag, then uses browser history first.
# -------------------------------------------------------------------

$backButtonFile = Join-Path $componentsDir "PropertyBackToBrowseButton.tsx"
Backup-File $backButtonFile

$backButtonCode = @'
"use client";

import { usePathname, useRouter } from "next/navigation";

const RESTORE_FLAG_KEY = "navaxi.demoView.shouldRestore.v3";

function isPropertyRoute(pathname: string) {
  return pathname === "/property" || pathname.startsWith("/property/");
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
      className="fixed left-3 top-[4.35rem] z-[999] rounded-full border border-white/20 bg-slate-950/95 px-3 py-2 text-[11px] font-black uppercase tracking-[0.12em] text-white shadow-2xl shadow-slate-950/40 backdrop-blur active:scale-95 md:left-4 md:top-[4.6rem]"
      aria-label="Back to Listings"
    >
      ← Back to Listings
    </button>
  );
}
'@

Set-Content -Path $backButtonFile -Value $backButtonCode -Encoding UTF8
Log "CREATED/UPDATED: components\PropertyBackToBrowseButton.tsx"

# -------------------------------------------------------------------
# 3. Mount both components if missing.
# -------------------------------------------------------------------

Backup-File $layoutFile

Add-LayoutComponent `
  -LayoutFile $layoutFile `
  -ComponentName "DemoViewReturnMemory" `
  -ImportLine 'import DemoViewReturnMemory from "@/components/DemoViewReturnMemory";'

Add-LayoutComponent `
  -LayoutFile $layoutFile `
  -ComponentName "PropertyBackToBrowseButton" `
  -ImportLine 'import PropertyBackToBrowseButton from "@/components/PropertyBackToBrowseButton";'

Log ""
Log "SUMMARY"
Log "Stored /demo-view mode + scroll before property detail navigation."
Log "Added visible fixed ← Back to Listings button on /property/*."
Log "Back button uses browser history first, fallback /demo-view."
Log "On return, /demo-view restores Basic/Grid mode and scroll position."
Log "No scroll patches. No shellpage edits. No styling redesign."

Write-Host ""
Write-Host "Back to Listings restore patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-back-to-listings.txt"
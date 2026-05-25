$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "demo-view-promptbar-navbar-back-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-demo-view-promptbar-navbar-back-$stamp" -Force
    Log "BACKUP: $Path.bak-demo-view-promptbar-navbar-back-$stamp"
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

"PATCH: DEMO VIEW PROMPTBAR + NAVBAR ICONS + BACK BUTTON" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$componentsDir = Join-Path $root "components"
if (!(Test-Path $componentsDir)) {
  New-Item -ItemType Directory -Path $componentsDir | Out-Null
}

$layoutFile = Join-Path $root "app\layout.tsx"
$globalsFile = Join-Path $root "app\globals.css"
$mountFile = Join-Path $root "components\ExistingPromptbarDemoMount.tsx"

if (!(Test-Path $layoutFile)) {
  throw "Missing app\layout.tsx"
}

if (!(Test-Path $globalsFile)) {
  throw "Missing app\globals.css"
}

# -------------------------------------------------------------------
# 1. Keep /demo-view OUT of the global promptbar mount.
# This avoids the capture guard blocking View/Grid/Basic buttons.
# -------------------------------------------------------------------

if (Test-Path $mountFile) {
  Backup-File $mountFile
  $mount = Get-Content -Raw -Path $mountFile
  $originalMount = $mount

  $mount = $mount.Replace('  "/demo-view",', '')
  $mount = $mount.Replace('"/demo-view",', '')
  $mount = $mount.Replace('  `"/demo-view`",', '')

  if ($mount -ne $originalMount) {
    Set-Content -Path $mountFile -Value $mount -Encoding UTF8
    Log "PATCHED: ensured /demo-view is not in ExistingPromptbarDemoMount allowlist"
  } else {
    Log "OK: /demo-view not found in ExistingPromptbarDemoMount allowlist"
  }
}

# -------------------------------------------------------------------
# 2. DemoViewLocalPromptbar: top shell-style searchbar, no chatbot.
# Route-scoped to /demo-view only.
# -------------------------------------------------------------------

$promptbarFile = Join-Path $componentsDir "DemoViewLocalPromptbar.tsx"
Backup-File $promptbarFile

$promptbarCode = @'
"use client";

import { FormEvent, useEffect, useMemo, useState } from "react";
import { usePathname } from "next/navigation";

function isDemoView(pathname: string) {
  return pathname === "/demo-view" || pathname.startsWith("/demo-view/");
}

function normalize(value: string) {
  return value.trim().toLowerCase();
}

function findSearchableCards() {
  return Array.from(
    document.querySelectorAll<HTMLElement>(
      "main article, main button, main a, main [data-property-id], main [data-id]"
    )
  ).filter((element) => {
    const text = element.textContent?.trim() || "";
    const hasImage = Boolean(element.querySelector("img"));
    return text.length > 12 || hasImage;
  });
}

function applyDemoSearch(query: string) {
  const clean = normalize(query);
  const cards = findSearchableCards();

  for (const card of cards) {
    if (!clean) {
      card.style.removeProperty("display");
      card.style.removeProperty("opacity");
      card.style.removeProperty("filter");
      continue;
    }

    const haystack = normalize(
      [
        card.textContent || "",
        card.getAttribute("aria-label") || "",
        card.getAttribute("title") || "",
        card.querySelector("img")?.getAttribute("alt") || "",
      ].join(" ")
    );

    const matches = haystack.includes(clean);

    if (matches) {
      card.style.removeProperty("display");
      card.style.removeProperty("opacity");
      card.style.removeProperty("filter");
    } else {
      card.style.opacity = "0.32";
      card.style.filter = "grayscale(0.35)";
    }
  }
}

export default function DemoViewLocalPromptbar() {
  const pathname = usePathname() || "/";
  const [query, setQuery] = useState("");

  const visible = useMemo(() => isDemoView(pathname), [pathname]);

  useEffect(() => {
    if (!visible) return;
    applyDemoSearch(query);
  }, [visible, query]);

  if (!visible) return null;

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    applyDemoSearch(query);

    const firstMatch = findSearchableCards().find((card) => {
      if (!query.trim()) return false;
      const text = normalize(card.textContent || "");
      return text.includes(normalize(query));
    });

    firstMatch?.scrollIntoView({
      behavior: "smooth",
      block: "center",
    });
  }

  return (
    <section className="navaxi-demo-view-local-promptbar fixed inset-x-0 top-[3.55rem] z-[88] mx-auto w-full px-3 md:top-[3.75rem] lg:top-[3.85rem] lg:px-6">
      <div className="mx-auto w-full max-w-5xl">
        <form
          onSubmit={handleSubmit}
          className="mx-auto flex w-full max-w-3xl items-center gap-2 rounded-[2rem] p-[2px] shadow-2xl"
          style={{
            background:
              "linear-gradient(135deg, rgb(56, 189, 248) 0%, rgb(96, 165, 250) 18%, rgb(59, 130, 246) 36%, rgb(99, 102, 241) 54%, rgb(139, 92, 246) 72%, rgb(168, 85, 247) 88%, rgb(56, 189, 248) 100%)",
          }}
        >
          <div className="flex w-full items-center gap-2 rounded-[1.85rem] bg-white/95 px-2 py-1.5 shadow-inner backdrop-blur">
            <div
              aria-hidden="true"
              className="grid h-8 w-8 shrink-0 place-items-center rounded-full bg-slate-950 text-[10px] font-black text-white"
              title="Search ready"
            >
              AI
            </div>

            <input
              value={query}
              onChange={(event) => setQuery(event.target.value)}
              placeholder="Search listings: 2BHK, Sakchi, land, rent, Mango..."
              className="min-h-9 min-w-0 flex-1 bg-transparent px-1 text-sm font-bold text-slate-950 outline-none placeholder:text-slate-400"
            />

            {query ? (
              <button
                type="button"
                onClick={() => setQuery("")}
                className="grid h-8 w-8 shrink-0 place-items-center rounded-full bg-slate-100 text-xs font-black text-slate-600 active:scale-95"
                aria-label="Clear search"
              >
                ×
              </button>
            ) : null}

            <button
              type="submit"
              className="shrink-0 rounded-full bg-emerald-300 px-3 py-2 text-[10px] font-black uppercase tracking-[0.12em] text-slate-950 active:scale-95"
            >
              Search
            </button>
          </div>
        </form>
      </div>
    </section>
  );
}
'@

Set-Content -Path $promptbarFile -Value $promptbarCode -Encoding UTF8
Log "CREATED/UPDATED: components\DemoViewLocalPromptbar.tsx"

# -------------------------------------------------------------------
# 3. DemoViewTopViewControls: icon-only controls near navbar.
# They click the copied shellpage's actual Grid/Basic buttons.
# -------------------------------------------------------------------

$topControlsFile = Join-Path $componentsDir "DemoViewTopViewControls.tsx"
Backup-File $topControlsFile

$topControlsCode = @'
"use client";

import { useEffect, useMemo, useState } from "react";
import { usePathname } from "next/navigation";

type DemoMode = "grid" | "basic";

function isDemoView(pathname: string) {
  return pathname === "/demo-view" || pathname.startsWith("/demo-view/");
}

function textOf(element: Element | null) {
  return element?.textContent?.trim().toLowerCase() || "";
}

function clickExistingModeButton(mode: DemoMode) {
  const buttons = Array.from(document.querySelectorAll("button,a")) as HTMLElement[];

  const match = buttons.find((button) => {
    if (button.closest(".navaxi-demo-view-top-controls")) return false;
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

  if (match) {
    match.click();
    return true;
  }

  return false;
}

function hideOldPromptViewButtons() {
  const promptSections = Array.from(
    document.querySelectorAll<HTMLElement>("section.fixed, div.fixed")
  );

  for (const section of promptSections) {
    const text = textOf(section);
    const hasForm = Boolean(section.querySelector("form,input"));
    if (!hasForm) continue;

    const buttons = Array.from(section.querySelectorAll<HTMLElement>("button,a"));

    for (const button of buttons) {
      const label = textOf(button);

      if (
        label === "view" ||
        label === "grid" ||
        label === "basic" ||
        label.includes("basic view") ||
        label.includes("grid view") ||
        label.includes("photo grid")
      ) {
        button.style.display = "none";
        button.style.pointerEvents = "none";
      }
    }
  }
}

function detectMode(): DemoMode {
  const basicCards = document.querySelectorAll(".navaxi-demo-basic-card");
  if (basicCards.length > 0) return "basic";

  const buttons = Array.from(document.querySelectorAll("button,a")) as HTMLElement[];
  const activeBasic = buttons.find((button) => {
    if (button.closest(".navaxi-demo-view-top-controls")) return false;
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

export default function DemoViewTopViewControls() {
  const pathname = usePathname() || "/";
  const [mode, setMode] = useState<DemoMode>("grid");

  const visible = useMemo(() => isDemoView(pathname), [pathname]);

  useEffect(() => {
    if (!visible) return;

    hideOldPromptViewButtons();
    const timer = window.setTimeout(() => {
      hideOldPromptViewButtons();
      setMode(detectMode());
    }, 300);

    return () => window.clearTimeout(timer);
  }, [visible]);

  if (!visible) return null;

  function switchMode(nextMode: DemoMode) {
    setMode(nextMode);
    clickExistingModeButton(nextMode);

    window.setTimeout(() => {
      hideOldPromptViewButtons();
      setMode(detectMode());
    }, 150);
  }

  return (
    <div className="navaxi-demo-view-top-controls fixed right-3 top-3 z-[96] flex items-center gap-1.5 md:right-4 md:top-3">
      <button
        type="button"
        onClick={() => switchMode("grid")}
        className={`grid h-9 w-9 place-items-center rounded-full border text-base font-black shadow-xl backdrop-blur active:scale-95 ${
          mode === "grid"
            ? "border-emerald-300 bg-emerald-300 text-slate-950"
            : "border-white/20 bg-slate-950/80 text-white"
        }`}
        aria-label="Photo grid view"
        title="Photo grid"
      >
        ▦
      </button>

      <button
        type="button"
        onClick={() => switchMode("basic")}
        className={`grid h-9 w-9 place-items-center rounded-full border text-base font-black shadow-xl backdrop-blur active:scale-95 ${
          mode === "basic"
            ? "border-emerald-300 bg-emerald-300 text-slate-950"
            : "border-white/20 bg-slate-950/80 text-white"
        }`}
        aria-label="Basic view"
        title="Basic view"
      >
        ▤
      </button>
    </div>
  );
}
'@

Set-Content -Path $topControlsFile -Value $topControlsCode -Encoding UTF8
Log "CREATED/UPDATED: components\DemoViewTopViewControls.tsx"

# -------------------------------------------------------------------
# 4. PropertyBackToBrowseButton: visible direct back button on /property/*
# -------------------------------------------------------------------

$backButtonFile = Join-Path $componentsDir "PropertyBackToBrowseButton.tsx"
Backup-File $backButtonFile

$backButtonCode = @'
"use client";

import { usePathname, useRouter } from "next/navigation";

function isPropertyRoute(pathname: string) {
  return pathname === "/property" || pathname.startsWith("/property/");
}

export default function PropertyBackToBrowseButton() {
  const pathname = usePathname() || "/";
  const router = useRouter();

  if (!isPropertyRoute(pathname)) return null;

  function goBack() {
    if (typeof window !== "undefined" && window.history.length > 1) {
      window.history.back();
      return;
    }

    router.push("/demo-view");
  }

  return (
    <button
      type="button"
      onClick={goBack}
      className="fixed left-3 top-[4.1rem] z-[999] rounded-full border border-white/20 bg-slate-950/95 px-3 py-2 text-[11px] font-black uppercase tracking-[0.12em] text-white shadow-2xl shadow-slate-950/40 backdrop-blur active:scale-95 md:left-4 md:top-[4.4rem]"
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
# 5. DemoViewReturnMemory: store browse position before property click.
# No scroll locks, no observers.
# -------------------------------------------------------------------

$returnMemoryFile = Join-Path $componentsDir "DemoViewReturnMemory.tsx"
Backup-File $returnMemoryFile

$returnMemoryCode = @'
"use client";

import { useEffect } from "react";
import { usePathname } from "next/navigation";

const STORAGE_KEY = "navaxi.demoView.returnState.simple.v1";

function isDemoView(pathname: string) {
  return pathname === "/demo-view" || pathname.startsWith("/demo-view/");
}

function textOf(element: Element | null) {
  return element?.textContent?.trim().toLowerCase() || "";
}

function detectMode(target: HTMLElement | null) {
  if (target?.closest(".navaxi-demo-basic-card")) return "basic";

  const buttons = Array.from(document.querySelectorAll("button,a")) as HTMLElement[];
  const activeBasic = buttons.find((button) => {
    const text = textOf(button);
    const cls = String(button.getAttribute("class") || "").toLowerCase();
    return text.includes("basic") && (cls.includes("emerald") || cls.includes("active"));
  });

  return activeBasic ? "basic" : "grid";
}

function saveReturnState(target: HTMLElement | null) {
  try {
    window.sessionStorage.setItem(
      STORAGE_KEY,
      JSON.stringify({
        route: "/demo-view",
        mode: detectMode(target),
        scrollY: window.scrollY || document.documentElement.scrollTop || 0,
        savedAt: Date.now(),
      })
    );
  } catch {
    // Demo only.
  }
}

function restoreReturnState() {
  try {
    const raw = window.sessionStorage.getItem(STORAGE_KEY);
    if (!raw) return;

    const parsed = JSON.parse(raw) as {
      mode?: string;
      scrollY?: number;
      savedAt?: number;
    };

    if (!parsed.savedAt || Date.now() - parsed.savedAt > 1000 * 60 * 60 * 8) return;

    window.setTimeout(() => {
      if (parsed.mode === "basic") {
        const basicButton = Array.from(document.querySelectorAll("button,a")).find((item) =>
          textOf(item).includes("basic")
        ) as HTMLElement | undefined;

        basicButton?.click();
      }

      window.setTimeout(() => {
        window.scrollTo({
          top: typeof parsed.scrollY === "number" ? parsed.scrollY : 0,
          behavior: "auto",
        });
      }, 120);
    }, 160);
  } catch {
    // Demo only.
  }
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
      const button = target.closest("button,a") as HTMLElement | null;
      const label = textOf(button);

      const opensProperty =
        Boolean(link) ||
        label.includes("detail") ||
        label.includes("details") ||
        (Boolean(target.closest("article")) &&
          !label.includes("like") &&
          !label.includes("save") &&
          !label.includes("share"));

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
# 6. Mount route-scoped components.
# -------------------------------------------------------------------

Backup-File $layoutFile

Add-LayoutComponent -LayoutFile $layoutFile -ComponentName "DemoViewLocalPromptbar" -ImportLine 'import DemoViewLocalPromptbar from "@/components/DemoViewLocalPromptbar";'
Add-LayoutComponent -LayoutFile $layoutFile -ComponentName "DemoViewTopViewControls" -ImportLine 'import DemoViewTopViewControls from "@/components/DemoViewTopViewControls";'
Add-LayoutComponent -LayoutFile $layoutFile -ComponentName "PropertyBackToBrowseButton" -ImportLine 'import PropertyBackToBrowseButton from "@/components/PropertyBackToBrowseButton";'
Add-LayoutComponent -LayoutFile $layoutFile -ComponentName "DemoViewReturnMemory" -ImportLine 'import DemoViewReturnMemory from "@/components/DemoViewReturnMemory";'

# -------------------------------------------------------------------
# 7. CSS: small route-scoped cleanup.
# -------------------------------------------------------------------

Backup-File $globalsFile
$globals = Get-Content -Raw -Path $globalsFile

$cssBlock = @'

/* =========================================================
   Navaxi Demo View Promptbar + Navbar Icons
   Route-scoped. Keeps /shellpage untouched.
   ========================================================= */

body.navaxi-demo-view-route .navaxi-existing-promptbar-demo-mount {
  display: none !important;
  pointer-events: none !important;
}

body.navaxi-demo-view-route .navaxi-demo-view-local-promptbar {
  pointer-events: auto !important;
}

body.navaxi-demo-view-route .navaxi-demo-view-top-controls {
  pointer-events: auto !important;
}

body.navaxi-demo-view-route {
  overflow-y: auto !important;
  overflow-x: hidden !important;
  touch-action: pan-y !important;
}
'@

if ($globals -notmatch "Navaxi Demo View Promptbar \+ Navbar Icons") {
  Add-Content -Path $globalsFile -Value $cssBlock -Encoding UTF8
  Log "PATCHED: app\globals.css added demo-view promptbar/navbar icon CSS"
} else {
  Log "SKIPPED: globals already has demo-view promptbar/navbar icon CSS"
}

Log ""
Log "SUMMARY"
Log "Restored /demo-view top promptbar as route-local shell-style searchbar."
Log "Kept /demo-view out of global promptbar mount."
Log "Added icon-only Grid/Basic controls near navbar."
Log "Added visible ← Back to Listings on /property/*."
Log "Added simple return memory before property navigation."
Log "No /shellpage edits."

Write-Host ""
Write-Host "Demo view promptbar/navbar/back patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-promptbar-navbar-back.txt"
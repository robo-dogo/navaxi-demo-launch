$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "demo-view-navbar-city-switch-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-demo-view-navbar-city-switch-$stamp" -Force
    Log "BACKUP: $Path.bak-demo-view-navbar-city-switch-$stamp"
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

"PATCH: DEMO VIEW NAVBAR CITY + SWITCH" | Out-File $report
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

# -------------------------------------------------------------------
# 1. Replace DemoViewTopViewControls with clean SVG switch + city wiring.
# -------------------------------------------------------------------

$topControlsFile = Join-Path $componentsDir "DemoViewTopViewControls.tsx"
Backup-File $topControlsFile

$topControlsCode = @'
"use client";

import { useEffect, useMemo, useState } from "react";
import { usePathname } from "next/navigation";

type DemoMode = "grid" | "basic";

const cityOptions = [
  "All",
  "Goa",
  "Panaji",
  "Jamshedpur",
  "Sakchi",
  "Bistupur",
  "Mango",
];

function isDemoView(pathname: string) {
  return pathname === "/demo-view" || pathname.startsWith("/demo-view/");
}

function textOf(element: Element | null) {
  return element?.textContent?.trim().toLowerCase() || "";
}

function findBrandElement() {
  const candidates = Array.from(
    document.querySelectorAll<HTMLElement>("a,div,span,p,h1,h2,button")
  );

  return candidates
    .filter((element) => {
      const text = element.textContent?.trim() || "";
      const rect = element.getBoundingClientRect();

      return (
        /navaxi/i.test(text) &&
        rect.top >= 0 &&
        rect.top < 92 &&
        rect.width > 36 &&
        rect.height > 10 &&
        !element.closest(".navaxi-demo-view-top-controls") &&
        !element.closest(".navaxi-demo-city-dropdown")
      );
    })
    .sort((a, b) => {
      const ar = a.getBoundingClientRect();
      const br = b.getBoundingClientRect();
      return ar.width - br.width;
    })[0];
}

function hideLogoMarkNearBrand() {
  const brand = findBrandElement();
  if (!brand) return;

  const container = brand.closest("a,div") as HTMLElement | null;
  if (!container) return;

  const possibleMarks = Array.from(
    container.querySelectorAll<HTMLElement>("svg,img,span,div")
  );

  for (const item of possibleMarks) {
    if (item === brand || item.contains(brand)) continue;

    const rect = item.getBoundingClientRect();
    const text = item.textContent?.trim() || "";

    const smallSquare =
      rect.width >= 8 &&
      rect.width <= 52 &&
      rect.height >= 8 &&
      rect.height <= 52;

    const looksLikeIcon = smallSquare && text.length <= 2;

    if (looksLikeIcon) {
      item.classList.add("navaxi-demo-view-hidden-logo-mark");
    }
  }
}

function findSwitchPosition() {
  const brand = findBrandElement();

  if (!brand) {
    return { left: 116, top: 12 };
  }

  const rect = brand.getBoundingClientRect();

  return {
    left: Math.min(rect.right + 8, window.innerWidth - 118),
    top: Math.max(8, rect.top + rect.height / 2 - 18),
  };
}

function findCityElement() {
  const candidates = Array.from(
    document.querySelectorAll<HTMLElement>("button,a,div,span")
  );

  return candidates
    .filter((element) => {
      if (element.closest(".navaxi-demo-view-city-control")) return false;
      if (element.closest(".navaxi-demo-city-dropdown")) return false;

      const text = element.textContent?.trim() || "";
      const rect = element.getBoundingClientRect();

      return (
        rect.top >= 0 &&
        rect.top < 96 &&
        rect.width >= 34 &&
        rect.width < 180 &&
        rect.height >= 18 &&
        rect.height < 64 &&
        (/goa/i.test(text) || /choose city/i.test(text) || /city/i.test(text))
      );
    })
    .sort((a, b) => {
      const ar = a.getBoundingClientRect();
      const br = b.getBoundingClientRect();
      return ar.width - br.width;
    })[0];
}

function findCityPosition() {
  const cityElement = findCityElement();

  if (!cityElement) {
    return {
      left: Math.max(12, window.innerWidth - 96),
      top: 12,
      width: 76,
      height: 36,
    };
  }

  cityElement.classList.add("navaxi-demo-view-hidden-city-source");

  const rect = cityElement.getBoundingClientRect();

  return {
    left: rect.left,
    top: rect.top,
    width: Math.max(72, rect.width),
    height: Math.max(34, rect.height),
  };
}

function clickExistingModeButton(mode: DemoMode) {
  const buttons = Array.from(document.querySelectorAll("button,a")) as HTMLElement[];

  const match = buttons.find((button) => {
    if (button.closest(".navaxi-demo-view-top-controls")) return false;
    if (button.closest(".navaxi-demo-view-city-control")) return false;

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
  const fixedSections = Array.from(
    document.querySelectorAll<HTMLElement>("section.fixed, div.fixed")
  );

  for (const section of fixedSections) {
    if (section.closest(".navaxi-demo-view-top-controls")) continue;
    if (section.closest(".navaxi-demo-view-city-control")) continue;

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
        button.classList.add("navaxi-demo-view-hide-old-view-button");
      }
    }
  }
}

function markBasicCards() {
  const articles = Array.from(document.querySelectorAll<HTMLElement>("main article"));

  for (const article of articles) {
    const text = textOf(article);

    const looksBasic =
      text.includes("like") &&
      text.includes("share") &&
      text.includes("save") &&
      (text.includes("detail") || text.includes("details"));

    if (looksBasic) {
      article.classList.add("navaxi-demo-basic-card");
    }
  }
}

function detectMode(): DemoMode {
  markBasicCards();

  const basicCards = document.querySelectorAll(".navaxi-demo-basic-card");
  if (basicCards.length > 0) return "basic";

  return "grid";
}

function applyCityFilter(city: string) {
  const clean = city.trim().toLowerCase();

  const candidates = Array.from(
    document.querySelectorAll<HTMLElement>("main article, main button, main a")
  ).filter((element) => {
    const text = element.textContent?.trim() || "";
    const hasImage = Boolean(element.querySelector("img"));
    return text.length > 12 || hasImage;
  });

  for (const card of candidates) {
    if (clean === "all" || !clean) {
      card.style.removeProperty("opacity");
      card.style.removeProperty("filter");
      card.style.removeProperty("pointer-events");
      continue;
    }

    const haystack = [
      card.textContent || "",
      card.getAttribute("aria-label") || "",
      card.getAttribute("title") || "",
      card.querySelector("img")?.getAttribute("alt") || "",
    ]
      .join(" ")
      .toLowerCase();

    const matched = haystack.includes(clean);

    if (matched) {
      card.style.removeProperty("opacity");
      card.style.removeProperty("filter");
      card.style.removeProperty("pointer-events");
    } else {
      card.style.opacity = "0.28";
      card.style.filter = "grayscale(0.35)";
      card.style.pointerEvents = "none";
    }
  }
}

function GridIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-4 w-4" aria-hidden="true">
      <path
        fill="currentColor"
        d="M4 4h7v7H4V4Zm9 0h7v7h-7V4ZM4 13h7v7H4v-7Zm9 0h7v7h-7v-7Z"
      />
    </svg>
  );
}

function ListIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-4 w-4" aria-hidden="true">
      <path
        fill="currentColor"
        d="M4 6.25C4 5.56 4.56 5 5.25 5h13.5a1.25 1.25 0 1 1 0 2.5H5.25C4.56 7.5 4 6.94 4 6.25Zm0 5.75c0-.69.56-1.25 1.25-1.25h13.5a1.25 1.25 0 1 1 0 2.5H5.25C4.56 13.25 4 12.69 4 12Zm0 5.75c0-.69.56-1.25 1.25-1.25h13.5a1.25 1.25 0 1 1 0 2.5H5.25C4.56 19 4 18.44 4 17.75Z"
      />
    </svg>
  );
}

export default function DemoViewTopViewControls() {
  const pathname = usePathname() || "/";
  const [mode, setMode] = useState<DemoMode>("grid");
  const [switchPosition, setSwitchPosition] = useState({ left: 116, top: 12 });
  const [cityPosition, setCityPosition] = useState({
    left: 260,
    top: 12,
    width: 76,
    height: 36,
  });
  const [selectedCity, setSelectedCity] = useState("Goa");
  const [filterActive, setFilterActive] = useState(false);
  const [cityOpen, setCityOpen] = useState(false);

  const visible = useMemo(() => isDemoView(pathname), [pathname]);

  useEffect(() => {
    if (!visible) return;

    function sync() {
      document.body.classList.add("navaxi-demo-view-route");
      hideLogoMarkNearBrand();
      hideOldPromptViewButtons();
      markBasicCards();
      setMode(detectMode());
      setSwitchPosition(findSwitchPosition());
      setCityPosition(findCityPosition());

      if (filterActive) {
        applyCityFilter(selectedCity);
      }
    }

    sync();

    const timers = [
      window.setTimeout(sync, 120),
      window.setTimeout(sync, 500),
      window.setTimeout(sync, 1200),
    ];

    window.addEventListener("resize", sync);
    window.addEventListener("orientationchange", sync);

    return () => {
      timers.forEach((timer) => window.clearTimeout(timer));
      window.removeEventListener("resize", sync);
      window.removeEventListener("orientationchange", sync);
    };
  }, [visible, selectedCity, filterActive]);

  if (!visible) return null;

  function switchMode(nextMode: DemoMode) {
    setMode(nextMode);
    clickExistingModeButton(nextMode);

    window.setTimeout(() => {
      hideOldPromptViewButtons();
      markBasicCards();
      setMode(detectMode());

      if (filterActive) {
        applyCityFilter(selectedCity);
      }
    }, 180);
  }

  function selectCity(city: string) {
    setSelectedCity(city);
    setFilterActive(city !== "All");
    setCityOpen(false);

    window.setTimeout(() => {
      applyCityFilter(city);
    }, 120);
  }

  return (
    <>
      <div
        className="navaxi-demo-view-top-controls fixed z-[97] flex items-center overflow-hidden rounded-full border border-white/20 bg-slate-950/80 p-1 shadow-xl shadow-slate-950/30 backdrop-blur"
        style={{
          left: `${switchPosition.left}px`,
          top: `${switchPosition.top}px`,
        }}
      >
        <button
          type="button"
          onClick={() => switchMode("grid")}
          className={`grid h-8 w-8 place-items-center rounded-full transition active:scale-95 ${
            mode === "grid"
              ? "bg-emerald-300 text-slate-950"
              : "bg-transparent text-white"
          }`}
          aria-label="Photo grid view"
          title="Photo grid"
        >
          <GridIcon />
        </button>

        <button
          type="button"
          onClick={() => switchMode("basic")}
          className={`grid h-8 w-8 place-items-center rounded-full transition active:scale-95 ${
            mode === "basic"
              ? "bg-emerald-300 text-slate-950"
              : "bg-transparent text-white"
          }`}
          aria-label="Basic list view"
          title="Basic view"
        >
          <ListIcon />
        </button>
      </div>

      <div
        className="navaxi-demo-view-city-control fixed z-[98]"
        style={{
          left: `${cityPosition.left}px`,
          top: `${cityPosition.top}px`,
          width: `${cityPosition.width}px`,
        }}
      >
        <button
          type="button"
          onClick={() => setCityOpen((current) => !current)}
          className="flex h-9 w-full items-center justify-center rounded-full border border-white/20 bg-slate-950/85 px-3 text-[11px] font-black uppercase tracking-[0.12em] text-white shadow-xl shadow-slate-950/30 backdrop-blur active:scale-95"
        >
          {selectedCity}
        </button>

        {cityOpen ? (
          <div className="navaxi-demo-city-dropdown absolute right-0 mt-2 w-40 overflow-hidden rounded-2xl border border-white/15 bg-slate-950/95 p-1 shadow-2xl shadow-slate-950/40 backdrop-blur">
            {cityOptions.map((city) => (
              <button
                key={city}
                type="button"
                onClick={() => selectCity(city)}
                className={`block w-full rounded-xl px-3 py-2 text-left text-[11px] font-black uppercase tracking-[0.1em] ${
                  city === selectedCity
                    ? "bg-emerald-300 text-slate-950"
                    : "text-white hover:bg-white/10"
                }`}
              >
                {city}
              </button>
            ))}
          </div>
        ) : null}
      </div>
    </>
  );
}
'@

Set-Content -Path $topControlsFile -Value $topControlsCode -Encoding UTF8
Log "REPLACED: components\DemoViewTopViewControls.tsx with brand-aligned switch and city selector"

# -------------------------------------------------------------------
# 2. Ensure component is mounted.
# -------------------------------------------------------------------

Backup-File $layoutFile
Add-LayoutComponent -LayoutFile $layoutFile -ComponentName "DemoViewTopViewControls" -ImportLine 'import DemoViewTopViewControls from "@/components/DemoViewTopViewControls";'

# -------------------------------------------------------------------
# 3. CSS route-scoped navbar cleanup.
# -------------------------------------------------------------------

Backup-File $globalsFile
$globals = Get-Content -Raw -Path $globalsFile

$cssBlock = @'

/* =========================================================
   Navaxi Demo View Navbar Brand / Switch / City
   Route-scoped to /demo-view. Original /shellpage untouched.
   ========================================================= */

body.navaxi-demo-view-route .navaxi-demo-view-hidden-logo-mark,
body.navaxi-demo-view-route .navaxi-demo-view-hide-old-view-button {
  display: none !important;
  pointer-events: none !important;
}

body.navaxi-demo-view-route .navaxi-demo-view-hidden-city-source {
  visibility: hidden !important;
  pointer-events: none !important;
}

body.navaxi-demo-view-route .navaxi-demo-view-top-controls,
body.navaxi-demo-view-route .navaxi-demo-view-city-control {
  pointer-events: auto !important;
}

body.navaxi-demo-view-route {
  overflow-y: auto !important;
  overflow-x: hidden !important;
  touch-action: pan-y !important;
}
'@

if ($globals -notmatch "Navaxi Demo View Navbar Brand / Switch / City") {
  Add-Content -Path $globalsFile -Value $cssBlock -Encoding UTF8
  Log "PATCHED: app\globals.css added demo-view navbar brand/switch/city CSS"
} else {
  Log "SKIPPED: globals already has navbar brand/switch/city CSS"
}

Log ""
Log "SUMMARY"
Log "Logo mark hidden near Navaxi AI brand on /demo-view."
Log "Navaxi AI text stays."
Log "Grid/List SVG switch is positioned beside brand."
Log "Original Goa/city source hidden and replaced with working city dropdown."
Log "City selection filters/dims demo cards."
Log "No /shellpage edits."

Write-Host ""
Write-Host "Demo view navbar city/switch patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-navbar-city-switch.txt"
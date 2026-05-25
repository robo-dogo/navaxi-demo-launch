$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "demo-view-basic-actions-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-demo-view-basic-actions-$stamp" -Force
    Log "BACKUP: $Path.bak-demo-view-basic-actions-$stamp"
  }
}

"PATCH: DEMO VIEW BASIC VIEW ACTIONS" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$componentsDir = Join-Path $root "components"
if (!(Test-Path $componentsDir)) {
  New-Item -ItemType Directory -Path $componentsDir | Out-Null
}

$helperFile = Join-Path $componentsDir "DemoViewBasicActions.tsx"
$layoutFile = Join-Path $root "app\layout.tsx"
$globalsFile = Join-Path $root "app\globals.css"

# -------------------------------------------------------------------
# 1. Create route-scoped helper.
# It does not redesign the page. It only repairs copied Basic View actions.
# -------------------------------------------------------------------

Backup-File $helperFile

$helperCode = @'
"use client";

import { useEffect } from "react";
import { usePathname, useRouter } from "next/navigation";

function getButtonText(target: HTMLElement) {
  const clickable = target.closest("button, a") as HTMLElement | null;
  return {
    clickable,
    text: clickable?.textContent?.trim().toLowerCase() || "",
  };
}

function getCard(target: HTMLElement) {
  return (
    target.closest("article") ||
    target.closest("[class*='rounded']") ||
    target.closest("section")
  ) as HTMLElement | null;
}

function getCardTitle(card: HTMLElement | null) {
  if (!card) return "Navaxi demo listing";

  const heading = card.querySelector("h1,h2,h3")?.textContent?.trim();
  if (heading) return heading;

  const imgAlt = card.querySelector("img")?.getAttribute("alt")?.trim();
  if (imgAlt) return imgAlt;

  const text = card.textContent?.trim().replace(/\s+/g, " ");
  return text ? text.slice(0, 90) : "Navaxi demo listing";
}

function findPropertyHref(card: HTMLElement | null, cardIndex: number) {
  if (!card) return `/property/${Math.max(1, cardIndex + 1)}`;

  const directLink = card.querySelector('a[href*="/property/"]') as HTMLAnchorElement | null;
  if (directLink?.href) {
    return directLink.getAttribute("href") || directLink.href;
  }

  const idCarrier = card.querySelector("[data-property-id], [data-id], [id]") as HTMLElement | null;
  const dataId =
    idCarrier?.getAttribute("data-property-id") ||
    idCarrier?.getAttribute("data-id") ||
    card.getAttribute("data-property-id") ||
    card.getAttribute("data-id");

  if (dataId) return `/property/${encodeURIComponent(dataId)}`;

  return `/property/${Math.max(1, cardIndex + 1)}`;
}

function markBasicCards() {
  const candidates = Array.from(document.querySelectorAll("article")) as HTMLElement[];

  candidates.forEach((article) => {
    const text = article.textContent?.toLowerCase() || "";
    const looksLikeBasicCard =
      text.includes("like") &&
      text.includes("share") &&
      text.includes("save") &&
      (text.includes("detail") || text.includes("details"));

    if (!looksLikeBasicCard) return;

    article.classList.add("navaxi-demo-basic-card");

    const firstImage = article.querySelector("img");
    firstImage?.classList.add("navaxi-demo-basic-image");

    const firstMediaContainer = firstImage?.parentElement;
    firstMediaContainer?.classList.add("navaxi-demo-basic-media");
  });
}

function flashLabel(button: HTMLElement, label: string) {
  const original = button.textContent || "";
  button.textContent = label;

  window.setTimeout(() => {
    button.textContent = original;
  }, 900);
}

export default function DemoViewBasicActions() {
  const pathname = usePathname() || "/";
  const router = useRouter();

  useEffect(() => {
    if (pathname !== "/demo-view") return;

    markBasicCards();

    const observer = new MutationObserver(() => markBasicCards());
    observer.observe(document.body, {
      childList: true,
      subtree: true,
    });

    function handleClick(event: MouseEvent) {
      const target = event.target as HTMLElement | null;
      if (!target) return;

      const { clickable, text } = getButtonText(target);
      if (!clickable) return;

      const isLike = /\blike\b/.test(text);
      const isSave = /\bsave\b/.test(text);
      const isShare = /\bshare\b/.test(text);
      const isDetails = /\bdetail\b|\bdetails\b|open detail|view detail/.test(text);

      if (!isLike && !isSave && !isShare && !isDetails) return;

      const card = getCard(clickable);
      const allCards = Array.from(document.querySelectorAll(".navaxi-demo-basic-card"));
      const cardIndex = card ? allCards.indexOf(card) : -1;

      if (isLike || isSave) {
        event.preventDefault();
        event.stopPropagation();

        const isActive = clickable.getAttribute("data-demo-active") === "true";
        clickable.setAttribute("data-demo-active", isActive ? "false" : "true");
        clickable.classList.toggle("navaxi-demo-action-active", !isActive);

        flashLabel(clickable, isLike ? (isActive ? "Like" : "Liked") : isActive ? "Save" : "Saved");
        return;
      }

      if (isShare) {
        event.preventDefault();
        event.stopPropagation();

        const title = getCardTitle(card);
        const href = findPropertyHref(card, cardIndex);
        const absolute =
          href.startsWith("http")
            ? href
            : `${window.location.origin}${href.startsWith("/") ? href : `/${href}`}`;

        const message = `${title}\n${absolute}\n\nDemo note: This is a Navaxi AI property demo link for viewing only.`;

        navigator.clipboard
          ?.writeText(message)
          .then(() => flashLabel(clickable, "Copied"))
          .catch(() => flashLabel(clickable, "Share Ready"));

        return;
      }

      if (isDetails) {
        event.preventDefault();
        event.stopPropagation();

        const href = findPropertyHref(card, cardIndex);
        router.push(href);
      }
    }

    document.addEventListener("click", handleClick, true);

    return () => {
      observer.disconnect();
      document.removeEventListener("click", handleClick, true);
    };
  }, [pathname, router]);

  return null;
}
'@

Set-Content -Path $helperFile -Value $helperCode -Encoding UTF8
Log "CREATED/UPDATED: components\DemoViewBasicActions.tsx"

# -------------------------------------------------------------------
# 2. Mount helper in layout. It only acts on /demo-view.
# -------------------------------------------------------------------

if (!(Test-Path $layoutFile)) {
  throw "Missing app\layout.tsx"
}

Backup-File $layoutFile
$layout = Get-Content -Raw -Path $layoutFile

if ($layout -notmatch "DemoViewBasicActions") {
  $importLine = 'import DemoViewBasicActions from "@/components/DemoViewBasicActions";'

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

  $bodyOpenPattern = '(<body\b[^>]*>)'
  if ($layout -match $bodyOpenPattern) {
    $layout = [regex]::Replace(
      $layout,
      $bodyOpenPattern,
      "`$1`r`n        <DemoViewBasicActions />",
      1
    )
  } else {
    throw "Could not find <body> opening tag in app\layout.tsx"
  }

  Set-Content -Path $layoutFile -Value $layout -Encoding UTF8
  Log "PATCHED: app\layout.tsx mounted DemoViewBasicActions"
} else {
  Log "SKIPPED: DemoViewBasicActions already mounted"
}

# -------------------------------------------------------------------
# 3. CSS: Basic View only, sharp top corners and action active state.
# Route-scoped to /demo-view body class already created earlier.
# -------------------------------------------------------------------

if (!(Test-Path $globalsFile)) {
  throw "Missing app\globals.css"
}

Backup-File $globalsFile
$globals = Get-Content -Raw -Path $globalsFile

$cssBlock = @'

/* =========================================================
   Navaxi Demo View Basic Actions
   Route-scoped: /demo-view only.
   Keeps copied shellpage style, but fixes Basic View sharp media top
   and visible Like/Save active state.
   ========================================================= */
body.navaxi-demo-view-route .navaxi-demo-basic-card {
  border-top-left-radius: 0 !important;
  border-top-right-radius: 0 !important;
}

body.navaxi-demo-view-route .navaxi-demo-basic-card .navaxi-demo-basic-media,
body.navaxi-demo-view-route .navaxi-demo-basic-card .navaxi-demo-basic-image {
  border-top-left-radius: 0 !important;
  border-top-right-radius: 0 !important;
}

body.navaxi-demo-view-route .navaxi-demo-basic-card .navaxi-demo-basic-image {
  object-fit: cover;
}

body.navaxi-demo-view-route .navaxi-demo-action-active {
  background: rgb(110 231 183) !important;
  color: rgb(15 23 42) !important;
  border-color: rgb(110 231 183) !important;
}
'@

if ($globals -notmatch "Navaxi Demo View Basic Actions") {
  Add-Content -Path $globalsFile -Value $cssBlock -Encoding UTF8
  Log "PATCHED: app\globals.css added demo-view basic actions CSS"
} else {
  Log "SKIPPED: globals already has demo-view basic actions CSS"
}

Log ""
Log "SUMMARY"
Log "Added /demo-view-only Basic View helper."
Log "Sharp top media corners applied only to detected Basic View cards."
Log "Like/Save toggle active state."
Log "Share copies demo message/link."
Log "Details opens /property/... best-effort."
Log "Shellpage not touched. Grid styling not touched."

Write-Host ""
Write-Host "Demo View Basic Actions patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-basic-actions.txt"
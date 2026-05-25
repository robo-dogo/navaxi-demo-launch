$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"
if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "targeted-frontend-journey-ui-$stamp.txt"
$componentDir = Join-Path $root "components"
$componentPath = Join-Path $componentDir "FrontendJourneyUiRouteClass.tsx"
$layoutPath = Join-Path $root "app\layout.tsx"
$globalsPath = Join-Path $root "app\globals.css"

"PATCH: targeted frontend journey UI layer" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Root: $root" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $componentDir)) {
  New-Item -ItemType Directory -Path $componentDir | Out-Null
}

if (!(Test-Path $layoutPath)) {
  throw "Missing app\layout.tsx"
}

if (!(Test-Path $globalsPath)) {
  throw "Missing app\globals.css"
}

# -------------------------------------------------------------------
# 1. Create route-aware client component.
# IMPORTANT:
# This is ALLOWLIST based.
# It does NOT affect Browse, Property Details, Basic View, shellpage,
# chatbot, admin, fullscreen, or feed/grid pages.
# -------------------------------------------------------------------

$componentCode = @'
"use client";

import { useEffect } from "react";
import { usePathname } from "next/navigation";

/**
 * Target only regular frontend journey / form / information-exchange pages.
 * Keep this allowlist narrow for safety.
 *
 * Add future journey pages here only after visual review.
 */
const targetPrefixes = [
  "/list-property",
  "/demo-listing",
  "/create-account",
  "/demo-accounts",
  "/build-project",
  "/contact",
  "/support",
];

/**
 * Double-lock exclusions.
 * Even if a route is accidentally added above later, these stay protected.
 */
const protectedPrefixes = [
  "/",
  "/browse",
  "/properties",
  "/property",
  "/basic",
  "/basic-view",
  "/tiles",
  "/shellpage",
  "/demo-fullscreen",
  "/admin",
  "/demo-admin",
  "/demo-admin-data-tools",
  "/demo-analytics",
  "/demo-vault",
  "/api",
];

function matchesPrefix(pathname: string, prefix: string) {
  return pathname === prefix || pathname.startsWith(`${prefix}/`);
}

export default function FrontendJourneyUiRouteClass() {
  const pathname = usePathname() || "/";

  useEffect(() => {
    const isTarget = targetPrefixes.some((prefix) => matchesPrefix(pathname, prefix));

    const isProtected =
      pathname === "/" ||
      protectedPrefixes.some((prefix) => {
        if (prefix === "/") return pathname === "/";
        return matchesPrefix(pathname, prefix);
      });

    const shouldApply = isTarget && !isProtected;

    document.body.classList.toggle("navaxi-frontend-journey-ui", shouldApply);

    return () => {
      document.body.classList.remove("navaxi-frontend-journey-ui");
    };
  }, [pathname]);

  return null;
}
'@

if (Test-Path $componentPath) {
  Copy-Item $componentPath "$componentPath.bak-targeted-ui-$stamp" -Force
}

Set-Content -Path $componentPath -Value $componentCode -Encoding UTF8
"CREATED/UPDATED: components\FrontendJourneyUiRouteClass.tsx" | Out-File $report -Append

# -------------------------------------------------------------------
# 2. Patch app/layout.tsx.
# This mounts only the route-class helper.
# It does not touch navbar/shell components.
# -------------------------------------------------------------------

$layoutOriginal = Get-Content -Raw -Path $layoutPath
$layout = $layoutOriginal

$importLine = 'import FrontendJourneyUiRouteClass from "@/components/FrontendJourneyUiRouteClass";'

if ($layout -notmatch "FrontendJourneyUiRouteClass") {
  $lines = $layout -split "`r?`n"
  $lastImportIndex = -1

  for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -match '^\s*import\s+') {
      $lastImportIndex = $i
    }
  }

  if ($lastImportIndex -ge 0) {
    $before = @()
    $after = @()

    if ($lastImportIndex -ge 0) {
      $before = $lines[0..$lastImportIndex]
    }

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
      "`$1`r`n        <FrontendJourneyUiRouteClass />",
      1
    )
  } else {
    throw "Could not find <body> opening tag in app\layout.tsx"
  }

  Copy-Item $layoutPath "$layoutPath.bak-targeted-ui-$stamp" -Force
  Set-Content -Path $layoutPath -Value $layout -Encoding UTF8
  "PATCHED: app\layout.tsx" | Out-File $report -Append
} else {
  "SKIPPED: app\layout.tsx already has FrontendJourneyUiRouteClass" | Out-File $report -Append
}

# -------------------------------------------------------------------
# 3. Append targeted mobile/tablet-first CSS.
# IMPORTANT:
# Scoped to body.navaxi-frontend-journey-ui main.
# This avoids navbar/shell/header styling.
# -------------------------------------------------------------------

$globalsOriginal = Get-Content -Raw -Path $globalsPath

$cssBlock = @'

/* =========================================================
   Navaxi Targeted Frontend Journey UI Layer
   Mobile/tablet-first compact polish.
   Applies only to allowlisted journey/form/info pages via:
   body.navaxi-frontend-journey-ui

   Protected:
   - Browse
   - Property details
   - Basic View
   - Shellpage/chatbot
   - Admin/backend
   - Fullscreen
   - Navbar/header/shell controls
   ========================================================= */

@layer components {
  body.navaxi-frontend-journey-ui {
    background: #ffffff;
    color: rgb(15 23 42);
  }

  body.navaxi-frontend-journey-ui main {
    background: #ffffff;
  }

  body.navaxi-frontend-journey-ui main :where(.min-h-screen, .min-h-dvh) {
    background-color: #ffffff;
  }

  body.navaxi-frontend-journey-ui main :where(
    .bg-sky-50,
    .bg-blue-50,
    .bg-cyan-50,
    .bg-indigo-50,
    .bg-slate-50
  ) {
    background-color: #ffffff;
  }

  body.navaxi-frontend-journey-ui main :where(
    .from-sky-50,
    .from-blue-50,
    .from-cyan-50,
    .from-indigo-50,
    .from-slate-50
  ) {
    --tw-gradient-from: #ffffff var(--tw-gradient-from-position);
    --tw-gradient-to: rgb(255 255 255 / 0) var(--tw-gradient-to-position);
    --tw-gradient-stops: var(--tw-gradient-from), var(--tw-gradient-to);
  }

  body.navaxi-frontend-journey-ui main :where(
    .via-sky-50,
    .via-blue-50,
    .via-cyan-50,
    .via-indigo-50,
    .via-slate-50
  ) {
    --tw-gradient-to: rgb(255 255 255 / 0) var(--tw-gradient-to-position);
    --tw-gradient-stops:
      var(--tw-gradient-from),
      #ffffff var(--tw-gradient-via-position),
      var(--tw-gradient-to);
  }

  body.navaxi-frontend-journey-ui main :where(
    .to-sky-50,
    .to-blue-50,
    .to-cyan-50,
    .to-indigo-50,
    .to-slate-50
  ) {
    --tw-gradient-to: #ffffff var(--tw-gradient-to-position);
  }

  body.navaxi-frontend-journey-ui main :where(details) {
    border-radius: 1rem;
  }

  body.navaxi-frontend-journey-ui main :where(summary) {
    cursor: pointer;
    list-style: none;
  }

  body.navaxi-frontend-journey-ui main :where(summary::-webkit-details-marker) {
    display: none;
  }

  body.navaxi-frontend-journey-ui main :where(summary)::after {
    content: "+";
    float: right;
    font-weight: 900;
    opacity: 0.65;
  }

  body.navaxi-frontend-journey-ui main :where(details[open] > summary)::after {
    content: "–";
  }

  body.navaxi-frontend-journey-ui main :where(input, select, textarea) {
    font-size: 16px;
  }

  @media (max-width: 1024px) {
    body.navaxi-frontend-journey-ui main {
      padding-left: 0.75rem;
      padding-right: 0.75rem;
    }

    body.navaxi-frontend-journey-ui main :where(section, article) {
      scroll-margin-top: 5rem;
    }

    body.navaxi-frontend-journey-ui main :where(
      .p-10,
      .p-12,
      .px-10,
      .px-12,
      .py-10,
      .py-12
    ) {
      padding: 1rem;
    }

    body.navaxi-frontend-journey-ui main :where(
      .p-8,
      .px-8,
      .py-8
    ) {
      padding: 0.875rem;
    }

    body.navaxi-frontend-journey-ui main :where(
      .gap-8,
      .gap-10,
      .gap-12
    ) {
      gap: 0.875rem;
    }

    body.navaxi-frontend-journey-ui main :where(
      .space-y-8 > :not([hidden]) ~ :not([hidden]),
      .space-y-10 > :not([hidden]) ~ :not([hidden]),
      .space-y-12 > :not([hidden]) ~ :not([hidden])
    ) {
      margin-top: 0.875rem;
    }

    body.navaxi-frontend-journey-ui main :where(
      button,
      a[role="button"],
      input[type="button"],
      input[type="submit"]
    ) {
      min-height: 2rem;
      border-radius: 0.75rem;
      padding: 0.45rem 0.65rem;
      font-size: 0.72rem;
      line-height: 1rem;
      touch-action: manipulation;
    }

    body.navaxi-frontend-journey-ui main :where(
      .rounded-3xl,
      .rounded-\[2rem\],
      .rounded-\[32px\]
    ) {
      border-radius: 1.15rem;
    }

    body.navaxi-frontend-journey-ui main :where(
      .shadow-2xl,
      .shadow-xl
    ) {
      box-shadow:
        0 10px 25px -15px rgb(15 23 42 / 0.28),
        0 4px 12px -10px rgb(15 23 42 / 0.18);
    }

    body.navaxi-frontend-journey-ui main :where(
      h1,
      .text-5xl,
      .text-6xl,
      .text-7xl
    ) {
      font-size: clamp(1.55rem, 7vw, 2.35rem);
      line-height: 1.05;
      letter-spacing: -0.04em;
    }

    body.navaxi-frontend-journey-ui main :where(
      h2,
      .text-3xl,
      .text-4xl
    ) {
      font-size: clamp(1.2rem, 5vw, 1.75rem);
      line-height: 1.1;
      letter-spacing: -0.035em;
    }

    body.navaxi-frontend-journey-ui main :where(
      p,
      li,
      .text-base,
      .text-lg
    ) {
      font-size: 0.86rem;
      line-height: 1.45;
    }

    body.navaxi-frontend-journey-ui main :where(.text-sm) {
      font-size: 0.78rem;
      line-height: 1.35;
    }

    body.navaxi-frontend-journey-ui main :where(.text-xs) {
      font-size: 0.68rem;
      line-height: 1.2;
    }

    body.navaxi-frontend-journey-ui main :where(.grid) {
      gap: 0.625rem;
    }
  }

  @media (max-width: 640px) {
    body.navaxi-frontend-journey-ui main {
      padding-left: 0.5rem;
      padding-right: 0.5rem;
    }

    body.navaxi-frontend-journey-ui main :where(
      .max-w-7xl,
      .max-w-6xl,
      .max-w-5xl,
      .max-w-4xl
    ) {
      max-width: 100%;
    }

    body.navaxi-frontend-journey-ui main :where(
      .p-6,
      .p-7,
      .p-8,
      .px-6,
      .px-7,
      .px-8,
      .py-6,
      .py-7,
      .py-8
    ) {
      padding: 0.75rem;
    }

    body.navaxi-frontend-journey-ui main :where(
      .gap-6,
      .gap-7,
      .gap-8
    ) {
      gap: 0.625rem;
    }

    body.navaxi-frontend-journey-ui main :where(
      .space-y-6 > :not([hidden]) ~ :not([hidden]),
      .space-y-7 > :not([hidden]) ~ :not([hidden]),
      .space-y-8 > :not([hidden]) ~ :not([hidden])
    ) {
      margin-top: 0.625rem;
    }

    body.navaxi-frontend-journey-ui main :where(
      article,
      details,
      form,
      fieldset
    ) {
      max-width: 100%;
    }

    body.navaxi-frontend-journey-ui main :where(
      input,
      select,
      textarea
    ) {
      min-height: 2.35rem;
      border-radius: 0.75rem;
    }

    body.navaxi-frontend-journey-ui main :where(textarea) {
      min-height: 5.5rem;
    }

    body.navaxi-frontend-journey-ui main :where(
      button,
      a[role="button"],
      input[type="button"],
      input[type="submit"]
    ) {
      min-height: 1.9rem;
      padding: 0.4rem 0.55rem;
      font-size: 0.68rem;
      letter-spacing: 0.03em;
    }

    body.navaxi-frontend-journey-ui main :where(
      .rounded-2xl,
      .rounded-3xl,
      .rounded-\[1\.5rem\],
      .rounded-\[2rem\],
      .rounded-\[32px\]
    ) {
      border-radius: 0.95rem;
    }

    body.navaxi-frontend-journey-ui main :where(.overflow-x-auto) {
      scrollbar-width: thin;
    }
  }
}
'@

if ($globalsOriginal -notmatch "Navaxi Targeted Frontend Journey UI Layer") {
  Copy-Item $globalsPath "$globalsPath.bak-targeted-ui-$stamp" -Force
  Add-Content -Path $globalsPath -Value $cssBlock -Encoding UTF8
  "PATCHED: app\globals.css" | Out-File $report -Append
} else {
  "SKIPPED: app\globals.css already contains targeted frontend journey UI layer" | Out-File $report -Append
}

"" | Out-File $report -Append
"SUMMARY" | Out-File $report -Append
"Created/updated: components\FrontendJourneyUiRouteClass.tsx" | Out-File $report -Append
"Checked/patched: app\layout.tsx" | Out-File $report -Append
"Checked/patched: app\globals.css" | Out-File $report -Append
"" | Out-File $report -Append
"Allowlisted target routes:" | Out-File $report -Append
"/list-property" | Out-File $report -Append
"/demo-listing" | Out-File $report -Append
"/create-account" | Out-File $report -Append
"/demo-accounts" | Out-File $report -Append
"/build-project" | Out-File $report -Append
"/contact" | Out-File $report -Append
"/support" | Out-File $report -Append
"" | Out-File $report -Append
"Protected routes include:" | Out-File $report -Append
"/browse, /properties, /property, /basic, /basic-view, /tiles, /shellpage, /admin, /demo-admin, /demo-vault, /demo-analytics, /demo-fullscreen" | Out-File $report -Append

Write-Host ""
Write-Host "Done."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Now run: npm run dev"
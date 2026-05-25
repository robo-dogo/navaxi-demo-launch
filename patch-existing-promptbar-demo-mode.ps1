$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"
if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "existing-promptbar-demo-mode-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Ensure-Dir {
  param([string]$Path)
  if (!(Test-Path $Path)) {
    New-Item -ItemType Directory -Path $Path | Out-Null
  }
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-existing-promptbar-demo-$stamp" -Force
    Log "BACKUP: $Path.bak-existing-promptbar-demo-$stamp"
  }
}

"EXISTING PROMPTBAR DEMO MODE PATCH" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

# -------------------------------------------------------------------
# 0. Safety cleanup if the abandoned DemoSearchDock patch was ever run.
# No body padding. No duplicate search dock.
# -------------------------------------------------------------------

$layoutPath = Join-Path $root "app\layout.tsx"
$globalsPath = Join-Path $root "app\globals.css"
$demoSearchDockPath = Join-Path $root "components\DemoSearchDock.tsx"

if (!(Test-Path $layoutPath)) {
  throw "Missing app\layout.tsx"
}

if (!(Test-Path $globalsPath)) {
  throw "Missing app\globals.css"
}

Backup-File $layoutPath
$layout = Get-Content -Raw -Path $layoutPath

if ($layout -match "DemoSearchDock") {
  $layout = [regex]::Replace($layout, 'import\s+DemoSearchDock\s+from\s+["'']@/components/DemoSearchDock["''];\s*', "")
  $layout = [regex]::Replace($layout, '\s*<DemoSearchDock\s*/>', "")
  Set-Content -Path $layoutPath -Value $layout -Encoding UTF8
  Log "REMOVED abandoned DemoSearchDock mount from app\layout.tsx"
} else {
  Log "OK: DemoSearchDock was not mounted"
}

if (Test-Path $demoSearchDockPath) {
  Backup-File $demoSearchDockPath
  Remove-Item $demoSearchDockPath -Force
  Log "REMOVED abandoned components\DemoSearchDock.tsx"
}

Backup-File $globalsPath
$globals = Get-Content -Raw -Path $globalsPath
if ($globals -match "Navaxi Demo Search Dock") {
  $globals = [regex]::Replace(
    $globals,
    '(?s)\r?\n?/\* =========================================================\s*Navaxi Demo Search Dock.*?body\.navaxi-demo-search-dock-active\s*\{.*?\}\s*\r?\n?\}\s*',
    ''
  )
  $globals = $globals.Replace("body.navaxi-demo-search-dock-active {`r`n  padding-bottom: 4.75rem;`r`n}", "")
  $globals = $globals.Replace("@media (max-width: 640px) {`r`n  body.navaxi-demo-search-dock-active {`r`n    padding-bottom: 5.25rem;`r`n  }`r`n}", "")
  Set-Content -Path $globalsPath -Value $globals -Encoding UTF8
  Log "REMOVED abandoned DemoSearchDock CSS/body spacing if present"
} else {
  Log "OK: DemoSearchDock CSS not present"
}

# -------------------------------------------------------------------
# 1. Ensure central demo mode flags exist.
# -------------------------------------------------------------------

$dataDir = Join-Path $root "data"
Ensure-Dir $dataDir

$demoModePath = Join-Path $dataDir "demoMode.ts"
Backup-File $demoModePath

$demoModeCode = @'
export const demoMode = {
  demoWebsiteMode: true,
  chatbotEnabled: false,
  fullscreenEnabled: false,
  promptMode: "search",
  orbOpensChatbot: false,
} as const;
'@

Set-Content -Path $demoModePath -Value $demoModeCode -Encoding UTF8
Log "CREATED/UPDATED: data\demoMode.ts"

# -------------------------------------------------------------------
# 2. Create a route-aware mount for the EXISTING PublicAIShell promptbar.
# This is only a wrapper. It does not create a new search bar.
# -------------------------------------------------------------------

$componentsDir = Join-Path $root "components"
Ensure-Dir $componentsDir

$mountPath = Join-Path $componentsDir "ExistingPromptbarDemoMount.tsx"
Backup-File $mountPath

$mountCode = @'
"use client";

import { usePathname } from "next/navigation";
import PublicAIShell from "@/components/PublicAIShell";

const visibleRoutes = [
  "/",
  "/create-account",
  "/demo-accounts",
  "/demo-listing",
  "/list-property",
  "/build-project",
  "/support",
  "/demo-readiness",
  "/demo-vault",
  "/contact",
];

const protectedRoutes = [
  "/shellpage",
  "/demo-fullscreen",
  "/admin",
  "/demo-admin",
  "/demo-admin-data-tools",
  "/demo-analytics",
  "/properties",
  "/property",
  "/basic-view",
  "/api",
];

function matchesRoute(pathname: string, route: string) {
  if (route === "/") return pathname === "/";
  return pathname === route || pathname.startsWith(`${route}/`);
}

function shouldShowPromptbar(pathname: string) {
  const protectedMatch = protectedRoutes.some((route) => matchesRoute(pathname, route));
  if (protectedMatch) return false;

  return visibleRoutes.some((route) => matchesRoute(pathname, route));
}

export default function ExistingPromptbarDemoMount() {
  const pathname = usePathname() || "/";

  if (!shouldShowPromptbar(pathname)) return null;

  return (
    <PublicAIShell
      placeholder="Search listings: 2BHK in Sakchi, rent under 20000, land in Mango..."
    />
  );
}
'@

Set-Content -Path $mountPath -Value $mountCode -Encoding UTF8
Log "CREATED/UPDATED: components\ExistingPromptbarDemoMount.tsx"

# -------------------------------------------------------------------
# 3. Mount ExistingPromptbarDemoMount in app/layout.tsx.
# This does not touch navbar or shellpage.
# -------------------------------------------------------------------

$layout = Get-Content -Raw -Path $layoutPath
$importLine = 'import ExistingPromptbarDemoMount from "@/components/ExistingPromptbarDemoMount";'

if ($layout -notmatch "ExistingPromptbarDemoMount") {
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
      "`$1`r`n        <ExistingPromptbarDemoMount />",
      1
    )
  } else {
    throw "Could not find <body> opening tag in app\layout.tsx"
  }

  Set-Content -Path $layoutPath -Value $layout -Encoding UTF8
  Log "PATCHED: app\layout.tsx mounted ExistingPromptbarDemoMount"
} else {
  Log "SKIPPED: app\layout.tsx already has ExistingPromptbarDemoMount"
}

# -------------------------------------------------------------------
# 4. Patch PublicAIShell behavior.
# Existing promptbar remains. Chatbot opening sleeps.
# Submit becomes search/listing route.
# -------------------------------------------------------------------

$publicShellPath = Join-Path $root "components\PublicAIShell.tsx"
if (!(Test-Path $publicShellPath)) {
  throw "Missing components\PublicAIShell.tsx"
}

Backup-File $publicShellPath
$publicShell = Get-Content -Raw -Path $publicShellPath

if ($publicShell -notmatch '@/data/demoMode') {
  if ($publicShell -match 'import\s+\{\s*useRouter\s*\}\s+from\s+["'']next/navigation["''];') {
    $publicShell = [regex]::Replace(
      $publicShell,
      'import\s+\{\s*useRouter\s*\}\s+from\s+["'']next/navigation["''];',
      "import { useRouter } from `"next/navigation`";`r`nimport { demoMode } from `"@/data/demoMode`";",
      1
    )
  } else {
    $publicShell = $publicShell.Replace(
      '"use client";',
      "`"use client`";`r`n`r`nimport { demoMode } from `"@/data/demoMode`";"
    )
  }
  Log "PATCHED: PublicAIShell imports demoMode"
}

# Replace handleSubmit body robustly.
$handleSubmitPattern = '(?s)function\s+handleSubmit\s*\(\s*event:\s*FormEvent<HTMLFormElement>\s*\)\s*\{.*?\n\s*\}\s*\n\s*const\s+composer\s*='

$handleSubmitReplacement = @'
function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    const cleanQuery = query.trim();
    if (!cleanQuery) return;

    if (isListingIntent(cleanQuery)) {
      router.push(`/demo-listing?prompt=${encodeURIComponent(cleanQuery)}`);
      setIsOpen(false);
      setQuery("");
      return;
    }

    router.push(`/?q=${encodeURIComponent(cleanQuery)}#properties`);
    setIsOpen(false);
    setQuery("");
  }

  const composer =
'@

if ([regex]::IsMatch($publicShell, $handleSubmitPattern)) {
  $publicShell = [regex]::Replace($publicShell, $handleSubmitPattern, $handleSubmitReplacement, 1)
  Log "PATCHED: PublicAIShell handleSubmit now search/listing route only"
} else {
  Log "WARNING: PublicAIShell handleSubmit pattern not matched"
}

# Stop focus from opening chatbot panel.
$publicShell = [regex]::Replace(
  $publicShell,
  '(?s)onFocus=\{\(\)\s*=>\s*\{\s*(?:if\s*\([^\)]*demoMode[^\)]*\)\s*)?setIsOpen\(true\);\s*\}\}',
  'onFocus={() => setIsOpen(false)}'
)

# Stop toggle/orb-like click handlers from opening panel.
$publicShell = $publicShell.Replace('setIsOpen((current) => !current);', 'setIsOpen(false);')
$publicShell = $publicShell.Replace('setIsOpen(true);', 'if (demoMode.chatbotEnabled) setIsOpen(true);')
$publicShell = $publicShell.Replace('if (demoMode.chatbotEnabled) if (demoMode.chatbotEnabled) setIsOpen(true);', 'if (demoMode.chatbotEnabled) setIsOpen(true);')

# If a useEffect auto-opens listing panel, demo flag gates it.
$publicShell = $publicShell.Replace(
  'if (!hasListingJourney) return;',
  'if (!hasListingJourney || !demoMode.chatbotEnabled) return;'
)

Set-Content -Path $publicShellPath -Value $publicShell -Encoding UTF8
Log "PATCHED: components\PublicAIShell.tsx existing promptbar behavior set to demo search mode"

# -------------------------------------------------------------------
# 5. Patch ListingLockedShell only if used by regular listing pages.
# Promptbar remains; shell panel does not open.
# -------------------------------------------------------------------

$listingShellPath = Join-Path $root "components\ListingLockedShell.tsx"
if (Test-Path $listingShellPath) {
  Backup-File $listingShellPath
  $listingShell = Get-Content -Raw -Path $listingShellPath

  $listingShell = $listingShell.Replace('setIsOpen((current) => !current);', 'setIsOpen(false);')
  $listingShell = $listingShell.Replace('setIsOpen(true);', 'setIsOpen(false);')
  $listingShell = $listingShell.Replace('onFocus={() => setIsOpen(true)}', 'onFocus={() => setIsOpen(false)}')

  Set-Content -Path $listingShellPath -Value $listingShell -Encoding UTF8
  Log "PATCHED: components\ListingLockedShell.tsx promptbar no longer opens panel"
} else {
  Log "SKIPPED: components\ListingLockedShell.tsx not found"
}

# -------------------------------------------------------------------
# 6. Patch homepage old chat prompt/orb behavior if present.
# Search remains, chat does not open.
# -------------------------------------------------------------------

$appPagePath = Join-Path $root "app\page.tsx"
if (Test-Path $appPagePath) {
  Backup-File $appPagePath
  $appPage = Get-Content -Raw -Path $appPagePath

  $appPage = $appPage.Replace('setIsChatOpen(true);', 'setIsChatOpen(false);')
  $appPage = $appPage.Replace('onFocus={() => setIsChatOpen(true)}', 'onFocus={() => setIsChatOpen(false)}')
  $appPage = [regex]::Replace(
    $appPage,
    'function\s+toggleChatOpen\(\)\s*\{\s*setIsChatOpen\(\(current\)\s*=>\s*!current\);\s*\}',
    "function toggleChatOpen() {`r`n    setIsChatOpen(false);`r`n  }"
  )

  Set-Content -Path $appPagePath -Value $appPage -Encoding UTF8
  Log "PATCHED: app\page.tsx old chat open/toggle disabled"
} else {
  Log "SKIPPED: app\page.tsx not found"
}

Log ""
Log "SUMMARY"
Log "No new search dock created."
Log "Existing PublicAIShell promptbar mounted on regular demo pages."
Log "Chatbot/orb opening disabled through behavior gates."
Log "Prompt submit now routes normal search to /?q=...#properties."
Log "Listing-intent prompt routes to /demo-listing."
Log "No body padding or scroll CSS added."
Log "Shellpage and navbar geometry were not patched."

Write-Host ""
Write-Host "Existing promptbar demo mode patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Next: run npm run dev and test."
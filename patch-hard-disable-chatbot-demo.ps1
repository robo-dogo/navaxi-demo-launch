$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"
if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "hard-disable-chatbot-demo-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-hard-disable-chatbot-$stamp" -Force
    Log "BACKUP: $Path.bak-hard-disable-chatbot-$stamp"
  }
}

function Ensure-DemoMode-Import {
  param([string]$Path)

  $content = Get-Content -Raw -Path $Path

  if ($content -match '@/data/demoMode') {
    return $content
  }

  if ($content -match '"use client";') {
    $content = $content.Replace(
      '"use client";',
      "`"use client`";`r`n`r`nimport { demoMode } from `"@/data/demoMode`";"
    )
  } else {
    $content = "import { demoMode } from `"@/data/demoMode`";`r`n" + $content
  }

  return $content
}

"HARD DISABLE CHATBOT DEMO PATCH" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

# -------------------------------------------------------------------
# 1. Ensure demoMode flags stay disabled.
# -------------------------------------------------------------------

$dataDir = Join-Path $root "data"
if (!(Test-Path $dataDir)) {
  New-Item -ItemType Directory -Path $dataDir | Out-Null
}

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
Log "CREATED/UPDATED: data\demoMode.ts with chatbotEnabled=false"

# -------------------------------------------------------------------
# 2. Hard-gate PublicAIShell boolean open state.
# This makes render conditions read isOpen as false when chatbot disabled.
# -------------------------------------------------------------------

$publicShellPath = Join-Path $root "components\PublicAIShell.tsx"

if (Test-Path $publicShellPath) {
  Backup-File $publicShellPath
  $content = Ensure-DemoMode-Import $publicShellPath

  if ($content -notmatch "isOpenBase") {
    $pattern = 'const\s+\[\s*isOpen\s*,\s*setIsOpen\s*\]\s*=\s*useState(?:<boolean>)?\((true|false)\);'

    $replacement = @'
const [isOpenBase, setIsOpenBase] = useState(false);
  const isOpen = demoMode.chatbotEnabled ? isOpenBase : false;
  function setIsOpen(next: boolean | ((current: boolean) => boolean)) {
    setIsOpenBase(demoMode.chatbotEnabled ? next : false);
  }
'@

    if ([regex]::IsMatch($content, $pattern)) {
      $content = [regex]::Replace($content, $pattern, $replacement, 1)
      Log "PATCHED: PublicAIShell isOpen state hard-gated"
    } else {
      Log "WARNING: PublicAIShell isOpen useState pattern not matched"
    }
  } else {
    Log "SKIPPED: PublicAIShell already has isOpenBase hard gate"
  }

  # Extra safety: any direct true open becomes gated.
  $content = $content.Replace("setIsOpen(true);", "setIsOpen(demoMode.chatbotEnabled);")
  $content = $content.Replace("setIsOpen((current) => !current);", "setIsOpen(false);")
  $content = $content.Replace("onFocus={() => setIsOpen(true)}", "onFocus={() => setIsOpen(false)}")

  Set-Content -Path $publicShellPath -Value $content -Encoding UTF8
  Log "PATCHED: components\PublicAIShell.tsx"
} else {
  Log "WARNING: components\PublicAIShell.tsx not found"
}

# -------------------------------------------------------------------
# 3. Hard-gate ListingLockedShell if present.
# -------------------------------------------------------------------

$listingShellPath = Join-Path $root "components\ListingLockedShell.tsx"

if (Test-Path $listingShellPath) {
  Backup-File $listingShellPath
  $content = Ensure-DemoMode-Import $listingShellPath

  if ($content -notmatch "isOpenBase") {
    $pattern = 'const\s+\[\s*isOpen\s*,\s*setIsOpen\s*\]\s*=\s*useState(?:<boolean>)?\((true|false)\);'

    $replacement = @'
const [isOpenBase, setIsOpenBase] = useState(false);
  const isOpen = demoMode.chatbotEnabled ? isOpenBase : false;
  function setIsOpen(next: boolean | ((current: boolean) => boolean)) {
    setIsOpenBase(demoMode.chatbotEnabled ? next : false);
  }
'@

    if ([regex]::IsMatch($content, $pattern)) {
      $content = [regex]::Replace($content, $pattern, $replacement, 1)
      Log "PATCHED: ListingLockedShell isOpen state hard-gated"
    } else {
      Log "WARNING: ListingLockedShell isOpen useState pattern not matched"
    }
  } else {
    Log "SKIPPED: ListingLockedShell already has isOpenBase hard gate"
  }

  $content = $content.Replace("setIsOpen(true);", "setIsOpen(false);")
  $content = $content.Replace("setIsOpen((current) => !current);", "setIsOpen(false);")
  $content = $content.Replace("onFocus={() => setIsOpen(true)}", "onFocus={() => setIsOpen(false)}")

  Set-Content -Path $listingShellPath -Value $content -Encoding UTF8
  Log "PATCHED: components\ListingLockedShell.tsx"
} else {
  Log "SKIPPED: components\ListingLockedShell.tsx not found"
}

# -------------------------------------------------------------------
# 4. Hard-gate old homepage chat state if present.
# -------------------------------------------------------------------

$appPagePath = Join-Path $root "app\page.tsx"

if (Test-Path $appPagePath) {
  Backup-File $appPagePath
  $content = Ensure-DemoMode-Import $appPagePath

  if ($content -notmatch "isChatOpenBase") {
    $pattern = 'const\s+\[\s*isChatOpen\s*,\s*setIsChatOpen\s*\]\s*=\s*useState(?:<boolean>)?\((true|false)\);'

    $replacement = @'
const [isChatOpenBase, setIsChatOpenBase] = useState(false);
  const isChatOpen = demoMode.chatbotEnabled ? isChatOpenBase : false;
  function setIsChatOpen(next: boolean | ((current: boolean) => boolean)) {
    setIsChatOpenBase(demoMode.chatbotEnabled ? next : false);
  }
'@

    if ([regex]::IsMatch($content, $pattern)) {
      $content = [regex]::Replace($content, $pattern, $replacement, 1)
      Log "PATCHED: app/page.tsx isChatOpen state hard-gated"
    } else {
      Log "NOTE: app/page.tsx isChatOpen useState pattern not matched"
    }
  } else {
    Log "SKIPPED: app/page.tsx already has isChatOpenBase hard gate"
  }

  $content = $content.Replace("setIsChatOpen(true);", "setIsChatOpen(false);")
  $content = $content.Replace("setIsChatOpen((current) => !current);", "setIsChatOpen(false);")
  $content = $content.Replace("onFocus={() => setIsChatOpen(true)}", "onFocus={() => setIsChatOpen(false)}")

  Set-Content -Path $appPagePath -Value $content -Encoding UTF8
  Log "PATCHED: app\page.tsx"
} else {
  Log "SKIPPED: app\page.tsx not found"
}

# -------------------------------------------------------------------
# 5. Replace ExistingPromptbarDemoMount with capture-guard wrapper.
# Allows form/input/search. Blocks orb/toggle/non-form promptbar buttons.
# -------------------------------------------------------------------

$mountPath = Join-Path $root "components\ExistingPromptbarDemoMount.tsx"

if (Test-Path $mountPath) {
  Backup-File $mountPath

  $mountCode = @'
"use client";

import { MouseEvent, PointerEvent } from "react";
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
  "/consultant-workspace",
  "/demo-edit-listing",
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

function guardPromptbarClick(
  event: MouseEvent<HTMLDivElement> | PointerEvent<HTMLDivElement>
) {
  const target = event.target as HTMLElement | null;
  if (!target) return;

  const insideForm = target.closest("form");
  const insideInput = target.closest("input, textarea, select");

  if (insideForm || insideInput) {
    return;
  }

  const possibleToggle = target.closest(
    'button, [role="button"], [aria-label*="chat" i], [aria-label*="assistant" i], [title*="chat" i], [title*="assistant" i]'
  );

  if (possibleToggle) {
    event.preventDefault();
    event.stopPropagation();
  }
}

export default function ExistingPromptbarDemoMount() {
  const pathname = usePathname() || "/";

  if (!shouldShowPromptbar(pathname)) return null;

  return (
    <div
      className="navaxi-existing-promptbar-demo-mount"
      onClickCapture={guardPromptbarClick}
      onPointerDownCapture={guardPromptbarClick}
    >
      <PublicAIShell
        placeholder="Search listings: 2BHK in Sakchi, rent under 20000, land in Mango..."
      />
    </div>
  );
}
'@

  Set-Content -Path $mountPath -Value $mountCode -Encoding UTF8
  Log "REPLACED: ExistingPromptbarDemoMount with capture-guard wrapper"
} else {
  Log "WARNING: ExistingPromptbarDemoMount not found"
}

# -------------------------------------------------------------------
# 6. CSS safety net scoped only to the regular demo promptbar mount.
# If a panel still renders inside this wrapper, hide non-form fixed panels.
# -------------------------------------------------------------------

$globalsPath = Join-Path $root "app\globals.css"

if (Test-Path $globalsPath) {
  Backup-File $globalsPath
  $globals = Get-Content -Raw -Path $globalsPath

  $cssBlock = @'

/* =========================================================
   Navaxi Demo Chatbot Hard Disable
   Scoped only to ExistingPromptbarDemoMount.
   Search form stays visible. Chatbot/open panels stay hidden.
   ========================================================= */
.navaxi-existing-promptbar-demo-mount :where(.fixed):not(:has(form)) {
  display: none !important;
  pointer-events: none !important;
}

.navaxi-existing-promptbar-demo-mount :where(
  [data-chatbot-panel],
  [data-ai-panel],
  [class*="chatbot-panel"],
  [class*="ChatbotPanel"],
  [class*="assistant-panel"],
  [class*="AssistantPanel"]
) {
  display: none !important;
  pointer-events: none !important;
}
'@

  if ($globals -notmatch "Navaxi Demo Chatbot Hard Disable") {
    Add-Content -Path $globalsPath -Value $cssBlock -Encoding UTF8
    Log "PATCHED: app\globals.css chatbot hard-disable safety net added"
  } else {
    Log "SKIPPED: globals already has chatbot hard-disable safety net"
  }
} else {
  Log "WARNING: app\globals.css not found"
}

Log ""
Log "SUMMARY"
Log "demoMode.chatbotEnabled remains false."
Log "PublicAIShell open state hard-gated."
Log "ListingLockedShell open state hard-gated."
Log "app/page chat state hard-gated where pattern matched."
Log "ExistingPromptbarDemoMount now blocks orb/toggle clicks but allows search form."
Log "CSS safety net added only inside regular demo promptbar mount."
Log "No navbar/shellpage geometry changed."

Write-Host ""
Write-Host "Hard-disable chatbot demo patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Next: run npm run dev and test chatbot opening."
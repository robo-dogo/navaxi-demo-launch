$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "demo-view-from-shellpage-$stamp.txt"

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
    Copy-Item $Path "$Path.bak-demo-view-from-shellpage-$stamp" -Force
    Log "BACKUP: $Path.bak-demo-view-from-shellpage-$stamp"
  }
}

"PATCH: DEMO VIEW FROM ACCEPTED SHELLPAGE VISUAL" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$shellpage = Join-Path $root "app\shellpage\page.tsx"
$demoViewDir = Join-Path $root "app\demo-view"
$demoView = Join-Path $demoViewDir "page.tsx"
$globals = Join-Path $root "app\globals.css"
$mount = Join-Path $root "components\ExistingPromptbarDemoMount.tsx"

if (!(Test-Path $shellpage)) {
  throw "Missing source app\shellpage\page.tsx"
}

Ensure-Dir $demoViewDir
Backup-File $demoView

# -------------------------------------------------------------------
# 1. Copy shellpage source into demo-view.
# -------------------------------------------------------------------

$content = Get-Content -Raw -Path $shellpage
Log "READ: app\shellpage\page.tsx"

# Add a clear marker comment after use client or at top.
if ($content -match '"use client";') {
  $content = $content.Replace(
    '"use client";',
    '"use client";' + "`r`n`r`n// DEMO-VIEW COPY: derived from app/shellpage/page.tsx. Do not edit shellpage here."
  )
} else {
  $content = "// DEMO-VIEW COPY: derived from app/shellpage/page.tsx. Do not edit shellpage here.`r`n" + $content
}

# -------------------------------------------------------------------
# 2. Rename exported function if possible, only for clarity.
# Function name does not affect route, but this makes debugging clearer.
# -------------------------------------------------------------------

$content = [regex]::Replace(
  $content,
  'export\s+default\s+function\s+\w+\s*\(',
  'export default function DemoViewShellCopy(',
  1
)

# -------------------------------------------------------------------
# 3. Demo-only behavior guards in COPY ONLY.
# Keep promptbar/searchbar. Disable chatbot screen opening/maximize.
# -------------------------------------------------------------------

# Common open handlers.
$content = $content.Replace("setIsOpen(true);", "setIsOpen(false);")
$content = $content.Replace("setIsChatOpen(true);", "setIsChatOpen(false);")
$content = $content.Replace("setChatOpen(true);", "setChatOpen(false);")
$content = $content.Replace("setChatbotOpen(true);", "setChatbotOpen(false);")
$content = $content.Replace("setIsShellOpen(true);", "setIsShellOpen(false);")

# Common toggles.
$content = $content.Replace("setIsOpen((current) => !current);", "setIsOpen(false);")
$content = $content.Replace("setIsChatOpen((current) => !current);", "setIsChatOpen(false);")
$content = $content.Replace("setChatOpen((current) => !current);", "setChatOpen(false);")
$content = $content.Replace("setChatbotOpen((current) => !current);", "setChatbotOpen(false);")
$content = $content.Replace("setIsShellOpen((current) => !current);", "setIsShellOpen(false);")

# Common focus open handlers.
$content = $content.Replace("onFocus={() => setIsOpen(true)}", "onFocus={() => setIsOpen(false)}")
$content = $content.Replace("onFocus={() => setIsChatOpen(true)}", "onFocus={() => setIsChatOpen(false)}")
$content = $content.Replace("onFocus={() => setChatOpen(true)}", "onFocus={() => setChatOpen(false)}")
$content = $content.Replace("onFocus={() => setChatbotOpen(true)}", "onFocus={() => setChatbotOpen(false)}")

# Common aria text: make it demo/search oriented if exact strings exist.
$content = $content.Replace("AI activated", "Search ready")
$content = $content.Replace("Open AI assistant", "Search ready")
$content = $content.Replace("Open assistant", "Search ready")
$content = $content.Replace("Toggle AI assistant", "Search ready")

# -------------------------------------------------------------------
# 4. Hide/remove visible fullscreen / shell escape links inside the copied page.
# Do not remove original route files.
# -------------------------------------------------------------------

$content = [regex]::Replace(
  $content,
  '(?s)\s*<Link\s+href="/demo-fullscreen".*?</Link>',
  ''
)

$content = [regex]::Replace(
  $content,
  '(?s)\s*<a\s+href="/demo-fullscreen".*?</a>',
  ''
)

# Avoid self/link confusion if copied shellpage links to shellpage.
$content = [regex]::Replace(
  $content,
  '(?s)\s*<Link\s+href="/shellpage".*?</Link>',
  ''
)

$content = [regex]::Replace(
  $content,
  '(?s)\s*<a\s+href="/shellpage".*?</a>',
  ''
)

# -------------------------------------------------------------------
# 5. Add a demo-view scoped wrapper class around top-level returned JSX if possible.
# This gives CSS a safe scope for hiding chatbot screen pieces if old render survives.
# -------------------------------------------------------------------

if ($content -notmatch "navaxi-demo-view-shell-copy") {
  # If first return starts with a fragment, wrap the fragment in a div.
  $content = [regex]::Replace(
    $content,
    '(return\s*\(\s*)<>',
    '$1<div className="navaxi-demo-view-shell-copy">',
    1
  )

  $content = [regex]::Replace(
    $content,
    '</>\s*\);\s*\}\s*$',
    '</div>`r`n  );`r`n}',
    1
  )

  # If no fragment was found, leave CSS safety to body route class later.
}

Set-Content -Path $demoView -Value $content -Encoding UTF8
Log "CREATED/REPLACED: app\demo-view\page.tsx from shellpage copy"
Log "PATCHED COPY ONLY: chatbot open handlers disabled where matched"
Log "PATCHED COPY ONLY: fullscreen/shellpage links removed where matched"

# -------------------------------------------------------------------
# 6. Add demo-view route body class to safely hide chatbot screen in this route only.
# This should not affect shellpage or other pages.
# -------------------------------------------------------------------

$routeClassFile = Join-Path $root "components\DemoViewRouteClass.tsx"
Backup-File $routeClassFile

$routeClassCode = @'
"use client";

import { useEffect } from "react";
import { usePathname } from "next/navigation";

export default function DemoViewRouteClass() {
  const pathname = usePathname() || "/";

  useEffect(() => {
    const isDemoView = pathname === "/demo-view" || pathname.startsWith("/demo-view/");
    document.body.classList.toggle("navaxi-demo-view-route", isDemoView);

    return () => {
      document.body.classList.remove("navaxi-demo-view-route");
    };
  }, [pathname]);

  return null;
}
'@

Set-Content -Path $routeClassFile -Value $routeClassCode -Encoding UTF8
Log "CREATED/UPDATED: components\DemoViewRouteClass.tsx"

$layout = Join-Path $root "app\layout.tsx"
if (Test-Path $layout) {
  Backup-File $layout
  $layoutContent = Get-Content -Raw -Path $layout

  if ($layoutContent -notmatch "DemoViewRouteClass") {
    $importLine = 'import DemoViewRouteClass from "@/components/DemoViewRouteClass";'

    $lines = $layoutContent -split "`r?`n"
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
      $layoutContent = $lines -join "`r`n"
    } else {
      $layoutContent = $importLine + "`r`n" + $layoutContent
    }

    $bodyOpenPattern = '(<body\b[^>]*>)'
    if ($layoutContent -match $bodyOpenPattern) {
      $layoutContent = [regex]::Replace(
        $layoutContent,
        $bodyOpenPattern,
        "`$1`r`n        <DemoViewRouteClass />",
        1
      )
    } else {
      throw "Could not find <body> opening tag in app\layout.tsx"
    }

    Set-Content -Path $layout -Value $layoutContent -Encoding UTF8
    Log "PATCHED: app\layout.tsx mounted DemoViewRouteClass"
  } else {
    Log "SKIPPED: DemoViewRouteClass already mounted"
  }
} else {
  Log "WARNING: app\layout.tsx not found"
}

# -------------------------------------------------------------------
# 7. CSS safety net for /demo-view only:
# hide obvious chatbot screens/panels while preserving promptbar/composer forms.
# -------------------------------------------------------------------

if (Test-Path $globals) {
  Backup-File $globals
  $globalsContent = Get-Content -Raw -Path $globals

  $cssBlock = @'

/* =========================================================
   Navaxi Demo View Shell Copy Safety
   /demo-view should show the accepted shellpage Browse/Basic/Detail
   visuals without chatbot screen/maximize interference.
   This is route-scoped and does not affect /shellpage.
   ========================================================= */
body.navaxi-demo-view-route :where(
  [data-chatbot-screen],
  [data-chatbot-panel],
  [data-ai-chat-screen],
  [data-ai-panel],
  .chatbot-screen,
  .chatbot-panel,
  .ai-chat-screen,
  .ai-chat-panel,
  .assistant-screen,
  .assistant-panel,
  [class*="chatbot-screen"],
  [class*="chatbot-panel"],
  [class*="assistant-panel"]
) {
  display: none !important;
  pointer-events: none !important;
}

/* Keep prompt/composer form alive; hide fixed non-form panels only on demo-view. */
body.navaxi-demo-view-route :where(.fixed):not(:has(form)):has([class*="chat"], [class*="Chat"], [class*="assistant"], [class*="Assistant"]) {
  display: none !important;
  pointer-events: none !important;
}
'@

  if ($globalsContent -notmatch "Navaxi Demo View Shell Copy Safety") {
    Add-Content -Path $globals -Value $cssBlock -Encoding UTF8
    Log "PATCHED: app\globals.css added /demo-view scoped chatbot screen safety"
  } else {
    Log "SKIPPED: globals already has demo-view shell copy safety"
  }
} else {
  Log "WARNING: app\globals.css not found"
}

# -------------------------------------------------------------------
# 8. Make sure /demo-view remains in demo-readiness.
# -------------------------------------------------------------------

$readiness = Join-Path $root "app\demo-readiness\page.tsx"
if (Test-Path $readiness) {
  Backup-File $readiness
  $readinessContent = Get-Content -Raw -Path $readiness

  if ($readinessContent -notmatch "/demo-view") {
    $insert = @'
  {
    href: "/demo-view",
    label: "Demo View",
    helper: "Accepted shellpage visual: Browse/Grid, Basic View, Detail preview.",
    tag: "VIEW",
  },
'@
    $readinessContent = $readinessContent.Replace("const primaryLinks = [", "const primaryLinks = [`r`n$insert")
    Set-Content -Path $readiness -Value $readinessContent -Encoding UTF8
    Log "PATCHED: /demo-view added to demo-readiness"
  } else {
    Log "SKIPPED: demo-readiness already has /demo-view"
  }
}

Log ""
Log "SUMMARY"
Log "/demo-view replaced using app/shellpage/page.tsx as source."
Log "Original /shellpage was NOT touched."
Log "Copied /demo-view has common chatbot open handlers disabled."
Log "Copied /demo-view has demo-fullscreen/shellpage links removed where matched."
Log "Added route-scoped CSS safety for /demo-view only."
Log "Run build and visually compare /demo-view to shellpage Browse/Basic/Detail."

Write-Host ""
Write-Host "Demo view from shellpage patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-demo-view-shellcopy.txt"
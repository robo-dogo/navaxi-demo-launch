$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"
if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "disable-chatbot-screen-render-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-disable-chatbot-screen-render-$stamp" -Force
    Log "BACKUP: $Path.bak-disable-chatbot-screen-render-$stamp"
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

function Patch-IsOpen-Render-Gate {
  param(
    [string]$Path,
    [string]$OpenName,
    [string]$GateName
  )

  if (!(Test-Path $Path)) {
    Log "SKIPPED missing: $Path"
    return
  }

  Backup-File $Path
  $content = Ensure-DemoMode-Import $Path
  $original = $content

  # Do not touch shellpage here. This is for shared promptbar/demo components only.
  # Replace render/class conditions like:
  #   isOpen ? ...
  #   isOpen && ...
  #   isChatOpen ? ...
  #   isChatOpen && ...
  # with a demo-safe screen gate.
  $content = [regex]::Replace(
    $content,
    "(?<![\w])$OpenName\s*\?",
    "$GateName ?"
  )

  $content = [regex]::Replace(
    $content,
    "(?<![\w])$OpenName\s*&&",
    "$GateName &&"
  )

  # Extra safety for common OR fallback patterns.
  $content = [regex]::Replace(
    $content,
    "(?<![\w])$OpenName\s*\|\|",
    "($GateName) ||"
  )

  if ($content -notmatch $GateName) {
    Log "WARNING: no render conditions found for $OpenName in $Path"
  }

  # Add the gate variable only if this file uses the open state and doesn't already have it.
  if ($content -match $OpenName -and $content -notmatch "const\s+$GateName\s*=") {
    # Case 1: prior hard-gate already created `const isOpen = ...;`
    $patternA = "(const\s+$OpenName\s*=\s*demoMode\.chatbotEnabled\s*\?\s*[\w]+\s*:\s*false;\s*)"

    if ([regex]::IsMatch($content, $patternA)) {
      $content = [regex]::Replace(
        $content,
        $patternA,
        "`${1}`r`n  const $GateName = demoMode.chatbotEnabled && $OpenName;`r`n",
        1
      )
      Log "ADDED: $GateName after existing hard-gated $OpenName in $Path"
    } else {
      # Case 2: normal useState line exists.
      $patternB = "(const\s+\[\s*$OpenName\s*,\s*set\w+\s*\]\s*=\s*useState(?:<boolean>)?\((?:true|false)\);\s*)"

      if ([regex]::IsMatch($content, $patternB)) {
        $content = [regex]::Replace(
          $content,
          $patternB,
          "`${1}`r`n  const $GateName = demoMode.chatbotEnabled && $OpenName;`r`n",
          1
        )
        Log "ADDED: $GateName after useState $OpenName in $Path"
      } else {
        Log "WARNING: could not auto-place $GateName in $Path"
      }
    }
  }

  # Direct open calls are still blocked.
  $content = $content.Replace("setIsOpen(true);", "setIsOpen(false);")
  $content = $content.Replace("setIsChatOpen(true);", "setIsChatOpen(false);")
  $content = $content.Replace("setIsOpen((current) => !current);", "setIsOpen(false);")
  $content = $content.Replace("setIsChatOpen((current) => !current);", "setIsChatOpen(false);")
  $content = $content.Replace("onFocus={() => setIsOpen(true)}", "onFocus={() => setIsOpen(false)}")
  $content = $content.Replace("onFocus={() => setIsChatOpen(true)}", "onFocus={() => setIsChatOpen(false)}")

  if ($content -ne $original) {
    Set-Content -Path $Path -Value $content -Encoding UTF8
    Log "PATCHED: $Path"
  } else {
    Log "NO CHANGE: $Path"
  }
}

"DISABLE CHATBOT SCREEN RENDER PATCH" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

# -------------------------------------------------------------------
# 1. Keep demo flags disabled.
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
Log "CONFIRMED: data\demoMode.ts chatbotEnabled=false"

# -------------------------------------------------------------------
# 2. Patch actual render gates.
# These are the files previously identified in inspection.
# We do NOT patch app\shellpage\page.tsx.
# -------------------------------------------------------------------

Patch-IsOpen-Render-Gate `
  -Path (Join-Path $root "components\PublicAIShell.tsx") `
  -OpenName "isOpen" `
  -GateName "canShowChatbotScreen"

Patch-IsOpen-Render-Gate `
  -Path (Join-Path $root "components\ListingLockedShell.tsx") `
  -OpenName "isOpen" `
  -GateName "canShowChatbotScreen"

Patch-IsOpen-Render-Gate `
  -Path (Join-Path $root "app\page.tsx") `
  -OpenName "isChatOpen" `
  -GateName "canShowChatbotScreen"

# -------------------------------------------------------------------
# 3. Add a final class-based safety net ONLY for common chatbot screen names.
# This should not affect the promptbar form.
# -------------------------------------------------------------------

$globalsPath = Join-Path $root "app\globals.css"

if (Test-Path $globalsPath) {
  Backup-File $globalsPath
  $globals = Get-Content -Raw -Path $globalsPath

  $cssBlock = @'

/* =========================================================
   Navaxi Demo Chatbot Screen Off
   Demo mode keeps the promptbar/search input alive but hides
   obvious chatbot screen/panel containers if an old render path
   survives. Scoped to common panel naming only.
   ========================================================= */
body :where(
  [data-chatbot-screen],
  [data-chatbot-panel],
  [data-ai-chat-screen],
  [data-ai-panel],
  .chatbot-screen,
  .chatbot-panel,
  .ai-chat-screen,
  .ai-chat-panel,
  .assistant-screen,
  .assistant-panel
) {
  display: none !important;
  pointer-events: none !important;
}
'@

  if ($globals -notmatch "Navaxi Demo Chatbot Screen Off") {
    Add-Content -Path $globalsPath -Value $cssBlock -Encoding UTF8
    Log "PATCHED: app\globals.css added narrow chatbot screen-off safety net"
  } else {
    Log "SKIPPED: globals already has screen-off safety net"
  }
} else {
  Log "WARNING: app\globals.css not found"
}

Log ""
Log "SUMMARY"
Log "Chatbot screen render conditions now use canShowChatbotScreen."
Log "canShowChatbotScreen is false while demoMode.chatbotEnabled=false."
Log "Promptbar/search input remains available."
Log "Direct set-open calls remain disabled."
Log "Shellpage was not patched."
Log "Navbar was not patched."

Write-Host ""
Write-Host "Disable chatbot screen render patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Next: run npm run dev and test chatbot screen opening only."
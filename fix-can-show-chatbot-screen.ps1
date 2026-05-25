$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"
if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "fix-can-show-chatbot-screen-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-fix-can-show-chatbot-screen-$stamp" -Force
    Log "BACKUP: $Path.bak-fix-can-show-chatbot-screen-$stamp"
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

function Fix-Gate {
  param(
    [string]$Path,
    [string]$OpenName
  )

  if (!(Test-Path $Path)) {
    Log "SKIPPED missing: $Path"
    return
  }

  Backup-File $Path
  $content = Ensure-DemoMode-Import $Path
  $original = $content

  if ($content -match "canShowChatbotScreen" -and $content -notmatch "const\s+canShowChatbotScreen\s*=") {
    $inserted = $false

    # Best case after hard-gated const isOpen / isChatOpen.
    $patternA = "(const\s+$OpenName\s*=\s*demoMode\.chatbotEnabled\s*\?\s*[\w]+\s*:\s*false;\s*)"

    if ([regex]::IsMatch($content, $patternA)) {
      $content = [regex]::Replace(
        $content,
        $patternA,
        "`${1}`r`n  const canShowChatbotScreen = demoMode.chatbotEnabled && $OpenName;`r`n",
        1
      )

      $inserted = $true
      Log "ADDED: canShowChatbotScreen after hard-gated $OpenName in $Path"
    }

    # Normal useState case.
    if (-not $inserted) {
      $patternB = "(const\s+\[\s*$OpenName\s*,\s*set\w+\s*\]\s*=\s*useState(?:<boolean>)?\((?:true|false)\);\s*)"

      if ([regex]::IsMatch($content, $patternB)) {
        $content = [regex]::Replace(
          $content,
          $patternB,
          "`${1}`r`n  const canShowChatbotScreen = demoMode.chatbotEnabled && $OpenName;`r`n",
          1
        )

        $inserted = $true
        Log "ADDED: canShowChatbotScreen after useState $OpenName in $Path"
      }
    }

    # Last safe fallback: insert before composer/return area inside component.
    if (-not $inserted) {
      if ($content -match "const\s+composer\s*=") {
        $content = [regex]::Replace(
          $content,
          "(\r?\n\s*const\s+composer\s*=)",
          "`r`n  const canShowChatbotScreen = demoMode.chatbotEnabled && Boolean($OpenName);`r`n`$1",
          1
        )

        $inserted = $true
        Log "ADDED: canShowChatbotScreen before composer in $Path"
      }
    }

    if (-not $inserted) {
      if ($content -match "\r?\n\s*return\s*\(") {
        $content = [regex]::Replace(
          $content,
          "(\r?\n\s*return\s*\()",
          "`r`n  const canShowChatbotScreen = demoMode.chatbotEnabled && Boolean($OpenName);`r`n`$1",
          1
        )

        $inserted = $true
        Log "ADDED: canShowChatbotScreen before return in $Path"
      }
    }

    if (-not $inserted) {
      Log "WARNING: could not place canShowChatbotScreen in $Path"
    }
  } else {
    Log "SKIPPED: gate already defined or not referenced in $Path"
  }

  # Extra safety: no direct true-open calls.
  $content = $content.Replace("setIsOpen(true);", "setIsOpen(false);")
  $content = $content.Replace("setIsChatOpen(true);", "setIsChatOpen(false);")
  $content = $content.Replace("setIsOpen((current) => !current);", "setIsOpen(false);")
  $content = $content.Replace("setIsChatOpen((current) => !current);", "setIsChatOpen(false);")

  if ($content -ne $original) {
    Set-Content -Path $Path -Value $content -Encoding UTF8
    Log "PATCHED: $Path"
  } else {
    Log "NO CHANGE: $Path"
  }
}

"FIX canShowChatbotScreen PATCH" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

Fix-Gate -Path (Join-Path $root "components\PublicAIShell.tsx") -OpenName "isOpen"
Fix-Gate -Path (Join-Path $root "components\ListingLockedShell.tsx") -OpenName "isOpen"
Fix-Gate -Path (Join-Path $root "app\page.tsx") -OpenName "isChatOpen"

Log ""
Log "SUMMARY"
Log "Defined canShowChatbotScreen wherever it was referenced but missing."
Log "Kept chatbot disabled through demoMode.chatbotEnabled=false."
Log "No navbar/shellpage geometry changed."

Write-Host ""
Write-Host "canShowChatbotScreen fix complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run npm run dev again."
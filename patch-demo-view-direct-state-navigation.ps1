$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "demo-view-direct-state-navigation-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-direct-state-nav-$stamp" -Force
    Log "BACKUP: $Path.bak-direct-state-nav-$stamp"
  }
}

function Write-Utf8NoBom {
  param(
    [string]$Path,
    [string]$Content
  )

  $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
}

"PATCH: DEMO VIEW DIRECT STATE NAVIGATION" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

$demoViewFile = Join-Path $root "app\demo-view\page.tsx"
$layoutFile = Join-Path $root "app\layout.tsx"
$navbarFile = Join-Path $root "components\DemoViewFiveSlotNavbar.tsx"
$componentsDir = Join-Path $root "components"

if (!(Test-Path $demoViewFile)) {
  throw "Missing app\demo-view\page.tsx"
}

if (!(Test-Path $layoutFile)) {
  throw "Missing app\layout.tsx"
}

if (!(Test-Path $navbarFile)) {
  throw "Missing components\DemoViewFiveSlotNavbar.tsx"
}

# -------------------------------------------------------------------
# 1. Disable old outside back/memory overlays.
# We now use direct state inside app/demo-view/page.tsx.
# -------------------------------------------------------------------

$oldComponents = @(
  "DemoViewSourceReturnMemory",
  "DemoViewInternalBackButton",
  "DemoViewInternalBackOverlay"
)

Backup-File $layoutFile
$layout = Get-Content -Raw -Path $layoutFile

foreach ($component in $oldComponents) {
  $layout = [regex]::Replace(
    $layout,
    "import\s+$component\s+from\s+[""']@/components/$component[""'];\s*",
    ""
  )

  $layout = [regex]::Replace(
    $layout,
    "\s*<$component\s*/>",
    ""
  )

  $path = Join-Path $componentsDir "$component.tsx"
  if (Test-Path $path) {
    Backup-File $path

@"
"use client";

export default function $component() {
  return null;
}
"@ | Set-Content -Path $path -Encoding UTF8

    Log "PATCHED: made inert components\$component.tsx"
  }
}

Set-Content -Path $layoutFile -Value $layout -Encoding UTF8
Log "PATCHED: removed old outside back/memory helpers from layout"

# -------------------------------------------------------------------
# 2. Change five-slot navbar view switch.
# Instead of clicking random/hidden buttons, it dispatches one clean event.
# -------------------------------------------------------------------

Backup-File $navbarFile
$navbar = Get-Content -Raw -Path $navbarFile
$originalNavbar = $navbar

$navbar = [regex]::Replace(
  $navbar,
  '(?s)function clickExistingModeButton\(mode: DemoMode\) \{.*?\r?\n\}\r?\n\r?\nfunction markBasicCards\(\) \{',
@'
function clickExistingModeButton(mode: DemoMode) {
  window.dispatchEvent(
    new CustomEvent("navaxi-demo-view-mode-change", {
      detail: {
        mode,
      },
    })
  );

  return true;
}

function markBasicCards() {
'@,
  1
)

if ($navbar -ne $originalNavbar) {
  Write-Utf8NoBom -Path $navbarFile -Content $navbar
  Log "PATCHED: five-slot navbar now dispatches direct state event"
} else {
  Log "WARNING: five-slot navbar clickExistingModeButton pattern not found"
}

# -------------------------------------------------------------------
# 3. Patch app/demo-view/page.tsx:
# - listen for navbar direct event
# - save return state inside openProperty()
# - make Back to Listings use setActiveMode/setViewMode directly
# -------------------------------------------------------------------

Backup-File $demoViewFile
$content = Get-Content -Raw -Path $demoViewFile
$originalContent = $content

# 3A. Add direct event listener near state declarations.
$eventBlock = @'
  useEffect(() => {
    function handleDemoViewModeChange(event: Event) {
      const customEvent = event as CustomEvent<{ mode?: "grid" | "basic" }>;
      const nextMode = customEvent.detail?.mode === "basic" ? "basic" : "grid";

      setActiveMode("browse");
      setViewMode(nextMode === "basic" ? "basic" : "photo");
      setIsOpen(false);
      setExpandedBasicPropertyId(null);
    }

    window.addEventListener(
      "navaxi-demo-view-mode-change",
      handleDemoViewModeChange as EventListener
    );

    return () => {
      window.removeEventListener(
        "navaxi-demo-view-mode-change",
        handleDemoViewModeChange as EventListener
      );
    };
  }, []);

'@

if ($content -notmatch "navaxi-demo-view-mode-change") {
  $anchor = '  const demoListingStorageKey = "navaxi-demo-listings";'
  if ($content.Contains($anchor)) {
    $content = $content.Replace($anchor, $eventBlock + $anchor)
    Log "PATCHED: added direct navbar mode listener inside demo-view component"
  } else {
    Log "WARNING: demoListingStorageKey anchor not found; direct event listener not inserted"
  }
} else {
  Log "SKIPPED: direct navbar mode listener already present"
}

# 3B. Store return position directly inside openProperty().
$returnSaveBlock = @'
    try {
      window.sessionStorage.setItem(
        "navaxi.demoView.sourceReturn.v1",
        JSON.stringify({
          mode: viewMode === "basic" ? "basic" : "grid",
          scrollY: window.scrollY || document.documentElement.scrollTop || 0,
          savedAt: Date.now(),
        })
      );
    } catch {
      // Demo-only return state.
    }

'@

if ($content -notmatch "Demo-only return state") {
  $content = [regex]::Replace(
    $content,
    'function openProperty\(property: ShellProperty\) \{\s*',
    "function openProperty(property: ShellProperty) {`r`n$returnSaveBlock",
    1
  )
  Log "PATCHED: openProperty now stores mode + scroll before detail opens"
} else {
  Log "SKIPPED: openProperty return storage already present"
}

# 3C. Replace the source-level Back button onClick handler with direct state.
$lines = $content -split "`r?`n"
$out = New-Object System.Collections.Generic.List[string]

$buttonClassIndex = -1
for ($i = 0; $i -lt $lines.Count; $i++) {
  if ($lines[$i] -match 'navaxi-demo-detail-source-back-button') {
    $buttonClassIndex = $i
    break
  }
}

if ($buttonClassIndex -ge 0) {
  $onClickStart = -1

  for ($i = $buttonClassIndex; $i -ge 0; $i--) {
    if ($lines[$i] -match '^\s*onClick=\{\(\) => \{') {
      $onClickStart = $i
      break
    }
  }

  if ($onClickStart -ge 0) {
    for ($i = 0; $i -lt $lines.Count; $i++) {
      if ($i -eq $onClickStart) {
        $indent = ([regex]::Match($lines[$i], '^\s*')).Value

        $newBlock = @(
          $indent + 'onClick={() => {',
          $indent + '  let mode: "grid" | "basic" = "grid";',
          $indent + '  let scrollY = 0;',
          '',
          $indent + '  try {',
          $indent + '    const raw = window.sessionStorage.getItem("navaxi.demoView.sourceReturn.v1");',
          '',
          $indent + '    if (raw) {',
          $indent + '      const parsed = JSON.parse(raw) as {',
          $indent + '        mode?: string;',
          $indent + '        scrollY?: number;',
          $indent + '      };',
          '',
          $indent + '      mode = parsed.mode === "basic" ? "basic" : "grid";',
          $indent + '      scrollY = typeof parsed.scrollY === "number" ? parsed.scrollY : 0;',
          $indent + '    }',
          $indent + '  } catch {',
          $indent + '    // Demo-only restore fallback.',
          $indent + '  }',
          '',
          $indent + '  setActiveMode("browse");',
          $indent + '  setViewMode(mode === "basic" ? "basic" : "photo");',
          $indent + '  setIsOpen(false);',
          $indent + '  setExpandedBasicPropertyId(null);',
          $indent + '  setPropertyMediaIndex(0);',
          '',
          $indent + '  window.setTimeout(() => {',
          $indent + '    window.scrollTo({',
          $indent + '      top: scrollY,',
          $indent + '      behavior: "auto",',
          $indent + '    });',
          $indent + '  }, 120);',
          $indent + '}}'
        )

        foreach ($newLine in $newBlock) {
          $out.Add($newLine)
        }

        # Skip old onClick block until the className line.
        $i++
        while ($i -lt $buttonClassIndex) {
          $i++
        }

        # Write className line normally.
        $out.Add($lines[$i])
        continue
      }

      $out.Add($lines[$i])
    }

    $content = $out -join "`r`n"
    Log "PATCHED: Back to Listings now uses direct setActiveMode/setViewMode"
  } else {
    Log "WARNING: Back button found but onClick start not found"
  }
} else {
  Log "WARNING: navaxi-demo-detail-source-back-button not found"
}

if ($content -ne $originalContent) {
  Write-Utf8NoBom -Path $demoViewFile -Content $content
  Log "SAVED: app\demo-view\page.tsx"
} else {
  Log "NO CHANGE: app\demo-view\page.tsx"
}

Log ""
Log "SUMMARY"
Log "Five-slot navbar no longer clicks hidden buttons."
Log "Navbar dispatches navaxi-demo-view-mode-change."
Log "demo-view page listens and sets activeMode/viewMode directly."
Log "openProperty stores return mode/scroll directly."
Log "Back to Listings directly sets activeMode browse and viewMode photo/basic."
Log "Old overlay/memory helpers inert."

Write-Host ""
Write-Host "Direct state navigation patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-direct-state-nav.txt"
$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"
if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "fix-demo-view-back-slot-div-$stamp.txt"
$file = Join-Path $root "app\demo-view\page.tsx"

"FIX demo-view broken back-slot div" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing app\demo-view\page.tsx"
}

Copy-Item $file "$file.bak-fix-back-slot-div-$stamp" -Force
"BACKUP: $file.bak-fix-back-slot-div-$stamp" | Out-File $report -Append

$lines = Get-Content -Path $file

$slotStart = -1
for ($i = 0; $i -lt $lines.Count; $i++) {
  if ($lines[$i] -match 'navaxi-demo-detail-source-back-slot') {
    $slotStart = $i
    break
  }
}

if ($slotStart -lt 0) {
  throw "Could not find navaxi-demo-detail-source-back-slot"
}

$slotEnd = -1
for ($i = $slotStart; $i -lt $lines.Count; $i++) {
  if ($lines[$i] -match '^\s*</div>\s*$') {
    $slotEnd = $i
    break
  }
}

if ($slotEnd -lt 0) {
  throw "Could not find closing </div> for back-slot"
}

$indent = ([regex]::Match($lines[$slotStart], '^\s*')).Value

$newSlot = @(
  $indent + '<div className="navaxi-demo-detail-source-back-slot">',
  $indent + '  <button',
  $indent + '    type="button"',
  $indent + '    onClick={() => {',
  $indent + '      let mode: "grid" | "basic" = "grid";',
  $indent + '      let scrollY = 0;',
  '',
  $indent + '      try {',
  $indent + '        const raw = window.sessionStorage.getItem("navaxi.demoView.sourceReturn.v1");',
  '',
  $indent + '        if (raw) {',
  $indent + '          const parsed = JSON.parse(raw) as {',
  $indent + '            mode?: string;',
  $indent + '            scrollY?: number;',
  $indent + '          };',
  '',
  $indent + '          mode = parsed.mode === "basic" ? "basic" : "grid";',
  $indent + '          scrollY = typeof parsed.scrollY === "number" ? parsed.scrollY : 0;',
  $indent + '        }',
  $indent + '      } catch {',
  $indent + '        // Demo-only restore fallback.',
  $indent + '      }',
  '',
  $indent + '      setActiveMode("browse");',
  $indent + '      setViewMode(mode === "basic" ? "basic" : "photo");',
  $indent + '      setIsOpen(false);',
  $indent + '      setExpandedBasicPropertyId(null);',
  $indent + '      setPropertyMediaIndex(0);',
  '',
  $indent + '      window.setTimeout(() => {',
  $indent + '        window.scrollTo({',
  $indent + '          top: scrollY,',
  $indent + '          behavior: "auto",',
  $indent + '        });',
  $indent + '      }, 120);',
  $indent + '    }}',
  $indent + '    className="navaxi-demo-detail-source-back-button"',
  $indent + '    aria-label="Back to Listings"',
  $indent + '  >',
  $indent + '    {"<- Back to Listings"}',
  $indent + '  </button>',
  $indent + '</div>'
)

$out = New-Object System.Collections.Generic.List[string]

for ($i = 0; $i -lt $lines.Count; $i++) {
  if ($i -eq $slotStart) {
    foreach ($line in $newSlot) {
      $out.Add($line)
    }

    "PATCHED: replaced back-slot lines $($slotStart + 1)-$($slotEnd + 1)" | Out-File $report -Append
    $i = $slotEnd
    continue
  }

  $out.Add($lines[$i])
}

$content = $out -join "`r`n"

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $content, $utf8NoBom)

"" | Out-File $report -Append
"Post-check:" | Out-File $report -Append
Select-String -Path $file -Pattern 'navaxi-demo-detail-source-back-slot|navaxi-demo-detail-source-back-button|setActiveMode\("browse"\)|setViewMode' -Context 3,6 | Out-File $report -Append

Write-Host ""
Write-Host "Back-slot div repair complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-back-slot-div.txt"
$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "fix-demo-view-back-button-jsx-$stamp.txt"
$file = Join-Path $root "app\demo-view\page.tsx"

"FIX demo-view Back to Listings button JSX" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing app\demo-view\page.tsx"
}

Copy-Item $file "$file.bak-fix-back-button-jsx-$stamp" -Force
"BACKUP: $file.bak-fix-back-button-jsx-$stamp" | Out-File $report -Append

$lines = Get-Content -Path $file

$buttonClassIndex = -1
for ($i = 0; $i -lt $lines.Count; $i++) {
  if ($lines[$i] -match 'navaxi-demo-detail-source-back-button') {
    $buttonClassIndex = $i
    break
  }
}

if ($buttonClassIndex -lt 0) {
  throw "Could not find navaxi-demo-detail-source-back-button in app\demo-view\page.tsx"
}

$buttonStart = -1
for ($i = $buttonClassIndex; $i -ge 0; $i--) {
  if ($lines[$i] -match '^\s*<button\b') {
    $buttonStart = $i
    break
  }
}

if ($buttonStart -lt 0) {
  throw "Could not find opening <button> before navaxi-demo-detail-source-back-button"
}

$buttonEnd = -1
for ($i = $buttonClassIndex; $i -lt $lines.Count; $i++) {
  if ($lines[$i] -match '^\s*</button>\s*$') {
    $buttonEnd = $i
    break
  }
}

if ($buttonEnd -lt 0) {
  throw "Could not find closing </button> after navaxi-demo-detail-source-back-button"
}

$indent = ([regex]::Match($lines[$buttonStart], '^\s*')).Value

$newButton = @(
  $indent + '<button',
  $indent + '  type="button"',
  $indent + '  onClick={() => {',
  $indent + '    let mode: "grid" | "basic" = "grid";',
  $indent + '    let scrollY = 0;',
  '',
  $indent + '    try {',
  $indent + '      const raw = window.sessionStorage.getItem("navaxi.demoView.sourceReturn.v1");',
  '',
  $indent + '      if (raw) {',
  $indent + '        const parsed = JSON.parse(raw) as {',
  $indent + '          mode?: string;',
  $indent + '          scrollY?: number;',
  $indent + '        };',
  '',
  $indent + '        mode = parsed.mode === "basic" ? "basic" : "grid";',
  $indent + '        scrollY = typeof parsed.scrollY === "number" ? parsed.scrollY : 0;',
  $indent + '      }',
  $indent + '    } catch {',
  $indent + '      // Demo-only restore fallback.',
  $indent + '    }',
  '',
  $indent + '    setActiveMode("browse");',
  $indent + '    setViewMode(mode === "basic" ? "basic" : "photo");',
  $indent + '    setIsOpen(false);',
  $indent + '    setExpandedBasicPropertyId(null);',
  $indent + '    setPropertyMediaIndex(0);',
  '',
  $indent + '    window.setTimeout(() => {',
  $indent + '      window.scrollTo({',
  $indent + '        top: scrollY,',
  $indent + '        behavior: "auto",',
  $indent + '      });',
  $indent + '    }, 120);',
  $indent + '  }}',
  $indent + '  className="navaxi-demo-detail-source-back-button"',
  $indent + '  aria-label="Back to Listings"',
  $indent + '>',
  $indent + '  ← Back to Listings',
  $indent + '</button>'
)

$out = New-Object System.Collections.Generic.List[string]

for ($i = 0; $i -lt $lines.Count; $i++) {
  if ($i -eq $buttonStart) {
    foreach ($newLine in $newButton) {
      $out.Add($newLine)
    }

    "PATCHED: replaced button block lines $($buttonStart + 1)-$($buttonEnd + 1)" | Out-File $report -Append
    $i = $buttonEnd
    continue
  }

  $out.Add($lines[$i])
}

$content = $out -join "`r`n"

# Remove mojibake arrow leftovers if any survived elsewhere in the same button area.
$content = $content -replace 'ÃƒÂ¢Ã¢â‚¬Â Ã‚Â Back to Listings', '← Back to Listings'
$content = $content -replace 'Ã¢â€ Â Back to Listings', '← Back to Listings'

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $content, $utf8NoBom)

"" | Out-File $report -Append
"Post-check Back button area:" | Out-File $report -Append
Select-String -Path $file -Pattern 'navaxi-demo-detail-source-back-button|Back to Listings|setActiveMode\("browse"\)|setViewMode' -Context 4,8 | Out-File $report -Append

Write-Host ""
Write-Host "Back button JSX repair complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-back-button-jsx-fix.txt"
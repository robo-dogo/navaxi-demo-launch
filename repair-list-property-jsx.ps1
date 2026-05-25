$ErrorActionPreference = "Stop"

$path = ".\app\list-property\page.tsx"

if (!(Test-Path $path)) {
  Write-Host "File not found: $path" -ForegroundColor Red
  exit 1
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = "$path.bak-jsx-repair-$timestamp"
Copy-Item $path $backup -Force
Write-Host "Backup created: $backup" -ForegroundColor Cyan

$original = Get-Content $path -Raw

function Run-Build {
  Write-Host "Running npm build..." -ForegroundColor DarkCyan
  npm run build
  return $LASTEXITCODE
}

function Try-Candidate {
  param(
    [string]$Name,
    [string]$Content
  )

  Write-Host ""
  Write-Host "Trying candidate: $Name" -ForegroundColor Yellow

  Set-Content -Path $path -Value $Content -Encoding UTF8

  npm run build
  $code = $LASTEXITCODE

  if ($code -eq 0) {
    Write-Host ""
    Write-Host "SUCCESS: $Name fixed the build." -ForegroundColor Green
    Write-Host "Kept patched file: $path" -ForegroundColor Green
    exit 0
  }

  Write-Host "FAILED: $Name" -ForegroundColor Red
  Set-Content -Path $path -Value $original -Encoding UTF8
}

# Candidate 1:
# Current broken shape after first patch is likely:
# })()}
# </div>
# </div>
# </CrystalSlab>
#
# Try removing ONE extra </div> before </CrystalSlab>.
$c1 = $original -replace "(?s)(\}\)\(\)\}\s*</div>\s*)</div>(\s*</CrystalSlab>)", '$1$2'
Try-Candidate "remove-extra-div-before-CrystalSlab" $c1

# Candidate 2:
# If the previous conditional wrapper was actually needed, restore:
# })()}
# </div>
# )}
# </div>
# </CrystalSlab>
#
# But only where the exact current broken sequence exists.
$c2 = $original -replace "(?s)(\}\)\(\)\}\s*</div>\s*)</div>(\s*</CrystalSlab>)", '$1)}$2'
Try-Candidate "restore-conditional-close-before-CrystalSlab" $c2

# Candidate 3:
# More aggressive normalization of the tail before </CrystalSlab>.
# Collapse any combination of })()}, closing divs, optional )}, and closing CrystalSlab
# into a clean two-div close + CrystalSlab close.
$c3 = $original -replace "(?s)\}\)\(\)\}\s*</div>\s*(?:\)\}\s*)?</div>\s*</CrystalSlab>", "})()}`r`n                    </div>`r`n                </div>`r`n              </CrystalSlab>"
Try-Candidate "normalize-checklist-tail-two-divs" $c3

# Candidate 4:
# Same, but clean one-div close + CrystalSlab close.
$c4 = $original -replace "(?s)\}\)\(\)\}\s*</div>\s*(?:\)\}\s*)?</div>\s*</CrystalSlab>", "})()}`r`n                    </div>`r`n              </CrystalSlab>"
Try-Candidate "normalize-checklist-tail-one-div" $c4

# If all failed, restore original.
Set-Content -Path $path -Value $original -Encoding UTF8

Write-Host ""
Write-Host "No candidate fixed the build. Restored original file." -ForegroundColor Red
Write-Host "Backup is here: $backup" -ForegroundColor Yellow
exit 1
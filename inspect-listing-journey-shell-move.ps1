$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$outDir = Join-Path $root "debug-output\shell-frame"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$out = Join-Path $outDir "listing-journey-shell-move-inspect-$stamp.txt"

$page = Join-Path $root "app\list-property\page.tsx"
$shell = Join-Path $root "components\PublicAIShell.tsx"

"=== LISTING JOURNEY SHELL MOVE INSPECTION ===" | Out-File $out
"Date: $(Get-Date)" | Out-File $out -Append
"" | Out-File $out -Append

foreach ($file in @($page, $shell)) {
  "" | Out-File $out -Append
  "==================================================" | Out-File $out -Append
  "FILE: $file" | Out-File $out -Append
  "==================================================" | Out-File $out -Append

  if (!(Test-Path $file)) {
    "MISSING" | Out-File $out -Append
    continue
  }

  $lines = Get-Content $file
  "LINE COUNT: $($lines.Count)" | Out-File $out -Append
  "" | Out-File $out -Append

  if ($file -like "*list-property*") {
    "=== LIST PROPERTY RENDER AREA 1010 TO END ===" | Out-File $out -Append
    for ($i = 1009; $i -lt $lines.Count; $i++) {
      "{0,5}: {1}" -f ($i + 1), $lines[$i] | Out-File $out -Append
    }
  }

  if ($file -like "*PublicAIShell*") {
    "=== PUBLIC AI SHELL FULL RENDER AREA 260 TO END ===" | Out-File $out -Append
    for ($i = 259; $i -lt $lines.Count; $i++) {
      "{0,5}: {1}" -f ($i + 1), $lines[$i] | Out-File $out -Append
    }
  }
}

Write-Host "Done. Upload this file:"
Write-Host $out

notepad $out
$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$outDir = Join-Path $root "debug-output\shell-frame"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$out = Join-Path $outDir "public-ai-shell-frame-inspect-$stamp.txt"

$files = @(
  "components\PublicAIShell.tsx",
  "components\Navbar.tsx",
  "app\layout.tsx",
  "app\list-property\page.tsx"
)

"=== PUBLIC AI SHELL / FRAME INSPECTION ===" | Out-File $out
"Date: $(Get-Date)" | Out-File $out -Append
"Root: $root" | Out-File $out -Append
"" | Out-File $out -Append

foreach ($relative in $files) {
  $path = Join-Path $root $relative

  "" | Out-File $out -Append
  "==================================================" | Out-File $out -Append
  "FILE: $relative" | Out-File $out -Append
  "PATH: $path" | Out-File $out -Append
  "==================================================" | Out-File $out -Append

  if (!(Test-Path $path)) {
    "MISSING" | Out-File $out -Append
    continue
  }

  $lines = Get-Content $path
  "LINE COUNT: $($lines.Count)" | Out-File $out -Append
  "" | Out-File $out -Append

  "=== KEY TERMS ===" | Out-File $out -Append
  $terms = @(
    "fixed",
    "bottom",
    "top",
    "z-",
    "height",
    "h-",
    "min-h",
    "max-h",
    "expanded",
    "open",
    "chat",
    "prompt",
    "textarea",
    "input",
    "PublicAIShell",
    "Navbar"
  )

  foreach ($term in $terms) {
    "" | Out-File $out -Append
    "--- TERM: $term ---" | Out-File $out -Append
    Select-String -Path $path -SimpleMatch $term -Context 3,5 |
      Out-String |
      Out-File $out -Append
  }

  "" | Out-File $out -Append
  "=== FIRST 260 LINES ===" | Out-File $out -Append

  for ($i = 0; $i -lt 260 -and $i -lt $lines.Count; $i++) {
    "{0,5}: {1}" -f ($i + 1), $lines[$i] | Out-File $out -Append
  }
}

Write-Host "Done. Upload this file:"
Write-Host $out

notepad $out
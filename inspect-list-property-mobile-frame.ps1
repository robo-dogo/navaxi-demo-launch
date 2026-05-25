$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\mobile-frame"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$out = Join-Path $outDir "list-property-mobile-frame-inspect-$stamp.txt"

"=== LIST PROPERTY MOBILE/TABLET FRAME INSPECTION ===" | Out-File $out
"Date: $(Get-Date)" | Out-File $out -Append
"File: $file" | Out-File $out -Append
"" | Out-File $out -Append

$lines = Get-Content $file

"=== MAIN / SHELL FRAME / CAROUSEL AREA TERMS ===" | Out-File $out -Append
$terms = @(
  "<main className",
  "min-h-screen",
  "pt-[",
  "pb-",
  "PublicAIShell",
  "function CrystalSlab",
  "min-h-[720px]",
  "min-h-[690px]",
  "min-h-[650px]",
  "Label Pill",
  "Stage {activeStep",
  "Review",
  "Submit for verification",
  "createListingRecord"
)

foreach ($term in $terms) {
  "" | Out-File $out -Append
  "--- TERM: $term ---" | Out-File $out -Append
  Select-String -Path $file -SimpleMatch $term -Context 5,8 |
    Out-String |
    Out-File $out -Append
}

"" | Out-File $out -Append
"=== LINES 940 TO 1160 ===" | Out-File $out -Append
for ($i = 939; $i -le 1159 -and $i -lt $lines.Count; $i++) {
  "{0,5}: {1}" -f ($i + 1), $lines[$i] | Out-File $out -Append
}

"" | Out-File $out -Append
"=== LINES 1360 TO 1445 ===" | Out-File $out -Append
for ($i = 1359; $i -le 1444 -and $i -lt $lines.Count; $i++) {
  "{0,5}: {1}" -f ($i + 1), $lines[$i] | Out-File $out -Append
}

Write-Host "Done. Upload this file:"
Write-Host $out

notepad $out
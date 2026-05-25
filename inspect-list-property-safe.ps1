$ErrorActionPreference = "Continue"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$page = Join-Path $root "app\list-property\page.tsx"
$out = Join-Path $outDir "list-property-inspection.txt"

"=== LIST PROPERTY SAFE INSPECTION ===" | Out-File $out
"Date: $(Get-Date)" | Out-File $out -Append
"File: $page" | Out-File $out -Append
"" | Out-File $out -Append

if (!(Test-Path $page)) {
  "ERROR: app\list-property\page.tsx not found." | Out-File $out -Append
  Write-Host "Inspection failed. File not found."
  exit
}

"=== FILE LINE COUNT ===" | Out-File $out -Append
(Get-Content $page).Count | Out-File $out -Append
"" | Out-File $out -Append

"=== KEY TERMS ===" | Out-File $out -Append
$terms = @(
  "carousel",
  "Human Verification",
  "I accept",
  "contact#consultation",
  "Property",
  "Build Project",
  "Hotel",
  "B&B",
  "PG",
  "Service",
  "bedrooms",
  "legal",
  "Google",
  "image",
  "switch"
)

foreach ($term in $terms) {
  "" | Out-File $out -Append
  "--- TERM: $term ---" | Out-File $out -Append
  Select-String -Path $page -SimpleMatch $term -Context 3,5 |
    Out-String |
    Out-File $out -Append
}

"" | Out-File $out -Append
"=== FIRST 220 LINES ===" | Out-File $out -Append
Get-Content $page -TotalCount 220 | Out-File $out -Append

"" | Out-File $out -Append
"=== BUILD CHECK ===" | Out-File $out -Append
Set-Location $root
npm run build *>&1 | Out-File $out -Append

Write-Host "Done. Upload this file:"
Write-Host $out
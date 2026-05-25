$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\app\property\[id]\page.tsx"
$out = "$project\debug-output\property-detail-literal-inspection.txt"

New-Item -ItemType Directory -Path "$project\debug-output" -Force | Out-Null

"PROPERTY DETAIL LITERAL INSPECTION" | Out-File $out
"Generated: $(Get-Date)" | Add-Content $out
"File: $file" | Add-Content $out
"" | Add-Content $out

if (Test-Path -LiteralPath $file) {
  "FILE FOUND" | Add-Content $out
  "" | Add-Content $out
  "==============================" | Add-Content $out
  "FULL CONTENT" | Add-Content $out
  "==============================" | Add-Content $out
  Get-Content -LiteralPath $file | Add-Content $out
} else {
  "FILE NOT FOUND WITH LITERAL PATH" | Add-Content $out
}

Write-Host ""
Write-Host "Property detail inspection complete."
Write-Host "Upload this file:"
Write-Host $out
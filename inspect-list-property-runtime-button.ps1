$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$outDir = Join-Path $root "debug-output\runtime-button"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$file = Join-Path $root "app\list-property\page.tsx"
$out = Join-Path $outDir "list-property-runtime-button-inspect-$stamp.txt"

"=== LIST PROPERTY RUNTIME BUTTON INSPECTION ===" | Out-File $out
"Date: $(Get-Date)" | Out-File $out -Append
"File: $file" | Out-File $out -Append
"" | Out-File $out -Append

$lines = Get-Content $file

"=== LINES 1000 TO 1075 ===" | Out-File $out -Append
for ($i = 999; $i -le 1074 -and $i -lt $lines.Count; $i++) {
  "{0,5}: {1}" -f ($i + 1), $lines[$i] | Out-File $out -Append
}

"" | Out-File $out -Append
"=== NEARBY BUTTONS ===" | Out-File $out -Append
Select-String -Path $file -SimpleMatch "<button" -Context 2,4 |
  Where-Object { $_.LineNumber -ge 980 -and $_.LineNumber -le 1085 } |
  Out-String |
  Out-File $out -Append

Write-Host "Done. Upload this file:"
Write-Host $out
notepad $out
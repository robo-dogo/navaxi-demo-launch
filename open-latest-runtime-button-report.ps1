$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$outDir = Join-Path $root "debug-output\runtime-button"

if (!(Test-Path $outDir)) {
  Write-Host "runtime-button debug folder not found:"
  Write-Host $outDir
  exit
}

$latestReport = Get-ChildItem $outDir -Filter "crystal-slab-button-wrapper-patch-*.txt" |
  Sort-Object LastWriteTime -Descending |
  Select-Object -First 1

if ($null -eq $latestReport) {
  Write-Host "No crystal slab patch report found in:"
  Write-Host $outDir
  exit
}

Write-Host "Opening latest report:"
Write-Host $latestReport.FullName

notepad $latestReport.FullName
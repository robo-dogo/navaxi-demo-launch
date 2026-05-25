$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\app\list-property\page.tsx"
$out = "$project\debug-output\listing-carousel-current-inspection.txt"

New-Item -ItemType Directory -Path "$project\debug-output" -Force | Out-Null

"LISTING CAROUSEL CURRENT INSPECTION" | Out-File $out
"Generated: $(Get-Date)" | Add-Content $out
"File: $file" | Add-Content $out
"" | Add-Content $out

$terms = @(
  "function CrystalSlab",
  "activeStep",
  "slabSteps.map",
  "relative h-[calc",
  "Previous",
  "Next",
  "aria-disabled",
  "translate-x",
  "Verified listing journey",
  "Build Project"
)

foreach ($term in $terms) {
  "" | Add-Content $out
  "==============================" | Add-Content $out
  "TERM: $term" | Add-Content $out
  "==============================" | Add-Content $out

  Select-String -Path $file -Pattern $term -Context 8,12 |
    ForEach-Object {
      "Line $($_.LineNumber): $($_.Line)" | Add-Content $out
      $_.Context.PreContext | ForEach-Object { "  $_" | Add-Content $out }
      $_.Context.PostContext | ForEach-Object { "  $_" | Add-Content $out }
      "" | Add-Content $out
    }
}

Write-Host ""
Write-Host "Carousel inspection complete."
Write-Host "Upload this file:"
Write-Host $out
$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$debug = "$project\debug-output"
$out = "$debug\homepage-inspection.txt"

New-Item -ItemType Directory -Path $debug -Force | Out-Null

Set-Location $project

"STAYFINDER HOMEPAGE UI INSPECTION" | Out-File $out
"Generated: $(Get-Date)" | Add-Content $out
"Project: $project" | Add-Content $out
"" | Add-Content $out

"==============================" | Add-Content $out
"PROJECT FILE TREE - TARGET AREAS" | Add-Content $out
"==============================" | Add-Content $out
"" | Add-Content $out

$treeTargets = @(
  "app",
  "components",
  "data"
)

foreach ($target in $treeTargets) {
  $path = Join-Path $project $target
  if (Test-Path $path) {
    "" | Add-Content $out
    "---- $target ----" | Add-Content $out
    Get-ChildItem $path -Recurse -File |
      Where-Object {
        $_.Extension -in ".tsx", ".ts", ".css", ".json"
      } |
      Select-Object FullName |
      ForEach-Object {
        $_.FullName.Replace($project + "\", "")
      } |
      Add-Content $out
  } else {
    "Missing folder: $target" | Add-Content $out
  }
}

"" | Add-Content $out
"==============================" | Add-Content $out
"LIKELY HOMEPAGE / NAV / CARD FILE CONTENTS" | Add-Content $out
"==============================" | Add-Content $out

$candidateFiles = @(
  "app\page.tsx",
  "app\layout.tsx",
  "app\globals.css",
  "components\Navbar.tsx",
  "components\Header.tsx",
  "components\NavBar.tsx",
  "components\Navigation.tsx",
  "components\MobileNav.tsx",
  "components\BottomNav.tsx",
  "components\PropertyCard.tsx",
  "components\PropertyGrid.tsx",
  "components\Hero.tsx",
  "components\SearchBar.tsx",
  "components\AIPromptBar.tsx",
  "data\properties.ts",
  "tailwind.config.ts",
  "package.json"
)

foreach ($relative in $candidateFiles) {
  $file = Join-Path $project $relative

  "" | Add-Content $out
  "------------------------------" | Add-Content $out
  "FILE: $relative" | Add-Content $out
  "------------------------------" | Add-Content $out

  if (Test-Path $file) {
    Get-Content $file | Add-Content $out
  } else {
    "NOT FOUND" | Add-Content $out
  }
}

"" | Add-Content $out
"==============================" | Add-Content $out
"SEARCH RESULTS - NAV / HOME / PROPERTY CARD KEYWORDS" | Add-Content $out
"==============================" | Add-Content $out

$searchTerms = @(
  "navbar",
  "nav",
  "Home",
  "Properties",
  "List",
  "StayFinder",
  "property",
  "PropertyCard",
  "search",
  "hero",
  "dark",
  "mode"
)

foreach ($term in $searchTerms) {
  "" | Add-Content $out
  "---- Search term: $term ----" | Add-Content $out

  Get-ChildItem "$project\app", "$project\components" -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object {
      $_.Extension -in ".tsx", ".ts", ".css"
    } |
    Select-String -Pattern $term -SimpleMatch |
    Select-Object Path, LineNumber, Line |
    ForEach-Object {
      $shortPath = $_.Path.Replace($project + "\", "")
      "$shortPath : line $($_.LineNumber) : $($_.Line.Trim())"
    } |
    Add-Content $out
}

"" | Add-Content $out
"Inspection complete." | Add-Content $out
"Saved to: $out" | Add-Content $out

Write-Host ""
Write-Host "Homepage inspection complete."
Write-Host "Upload this file:"
Write-Host $out
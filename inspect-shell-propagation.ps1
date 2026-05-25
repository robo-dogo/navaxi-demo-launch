$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$debug = "$project\debug-output"
$out = "$debug\shell-propagation-inspection.txt"
$backupDir = "$debug\backups"

New-Item -ItemType Directory -Path $debug -Force | Out-Null
New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

Set-Location $project

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

"STAYFINDER SHELL PROPAGATION INSPECTION" | Out-File $out
"Generated: $(Get-Date)" | Add-Content $out
"Project: $project" | Add-Content $out
"" | Add-Content $out

"==============================" | Add-Content $out
"LOCKED SHELL SOURCE FILES" | Add-Content $out
"==============================" | Add-Content $out

$sourceFiles = @(
  "app\page.tsx",
  "app\layout.tsx",
  "components\Navbar.tsx",
  "app\globals.css"
)

foreach ($relative in $sourceFiles) {
  $file = Join-Path $project $relative

  "" | Add-Content $out
  "------------------------------" | Add-Content $out
  "FILE: $relative" | Add-Content $out
  "------------------------------" | Add-Content $out

  if (Test-Path $file) {
    Copy-Item $file "$backupDir\$($relative.Replace('\','__')).locked-shell-$timestamp.txt" -Force
    Get-Content $file | Add-Content $out
  } else {
    "NOT FOUND" | Add-Content $out
  }
}

"" | Add-Content $out
"==============================" | Add-Content $out
"APP ROUTE MAP" | Add-Content $out
"==============================" | Add-Content $out

Get-ChildItem "$project\app" -Recurse -File |
  Where-Object {
    $_.Name -in @("page.tsx", "layout.tsx", "loading.tsx", "not-found.tsx") -or
    $_.Extension -in ".tsx", ".ts"
  } |
  Sort-Object FullName |
  ForEach-Object {
    $_.FullName.Replace($project + "\", "")
  } |
  Add-Content $out

"" | Add-Content $out
"==============================" | Add-Content $out
"PUBLIC PAGE CONTENTS - FIRST PASS" | Add-Content $out
"==============================" | Add-Content $out

$publicCandidates = @(
  "app\properties\page.tsx",
  "app\property\[id]\page.tsx",
  "app\properties\[id]\page.tsx",
  "app\list-property\page.tsx",
  "app\saved\page.tsx",
  "app\services\page.tsx",
  "app\hotels\page.tsx",
  "app\b&b\page.tsx",
  "app\bnb\page.tsx",
  "app\pg\page.tsx",
  "app\hostel\page.tsx",
  "app\contact\page.tsx",
  "app\map\page.tsx"
)

foreach ($relative in $publicCandidates) {
  $file = Join-Path $project $relative

  "" | Add-Content $out
  "------------------------------" | Add-Content $out
  "FILE: $relative" | Add-Content $out
  "------------------------------" | Add-Content $out

  if (Test-Path $file) {
    Copy-Item $file "$backupDir\$($relative.Replace('\','__')).before-shell-propagation-$timestamp.txt" -Force
    Get-Content $file | Add-Content $out
  } else {
    "NOT FOUND" | Add-Content $out
  }
}

"" | Add-Content $out
"==============================" | Add-Content $out
"COMPONENT MAP - LIKELY SHARED UI" | Add-Content $out
"==============================" | Add-Content $out

Get-ChildItem "$project\components" -Recurse -File -ErrorAction SilentlyContinue |
  Where-Object {
    $_.Extension -in ".tsx", ".ts"
  } |
  Sort-Object FullName |
  ForEach-Object {
    $_.FullName.Replace($project + "\", "")
  } |
  Add-Content $out

"" | Add-Content $out
"==============================" | Add-Content $out
"KEYWORD SEARCH" | Add-Content $out
"==============================" | Add-Content $out

$terms = @(
  "Navbar",
  "PropertyCard",
  "properties",
  "list-property",
  "saved",
  "AI ACTIVATED",
  "AI ON STANDBY",
  "PropertyPhotoTileCard",
  "SakaFrame",
  "AIPortalToggle"
)

foreach ($term in $terms) {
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
Write-Host "Shell propagation inspection complete."
Write-Host "Upload this file:"
Write-Host $out
Write-Host ""
Write-Host "Backups saved in:"
Write-Host $backupDir
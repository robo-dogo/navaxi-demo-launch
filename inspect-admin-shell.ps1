$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$out = "$project\debug-output\admin-shell-inspection.txt"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path "$project\debug-output" -Force | Out-Null
New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

"STAYFINDER ADMIN SHELL INSPECTION" | Out-File $out
"Generated: $(Get-Date)" | Add-Content $out
"Project: $project" | Add-Content $out
"" | Add-Content $out

"==============================" | Add-Content $out
"ADMIN ROUTE MAP" | Add-Content $out
"==============================" | Add-Content $out

Get-ChildItem "$project\app\admin" -Recurse -File |
  Where-Object { $_.Name -eq "page.tsx" } |
  Sort-Object FullName |
  ForEach-Object {
    $_.FullName.Replace($project + "\", "")
  } |
  Add-Content $out

"" | Add-Content $out
"==============================" | Add-Content $out
"ADMIN PAGE SUMMARIES" | Add-Content $out
"==============================" | Add-Content $out

Get-ChildItem "$project\app\admin" -Recurse -File |
  Where-Object { $_.Name -eq "page.tsx" } |
  Sort-Object FullName |
  ForEach-Object {
    $relative = $_.FullName.Replace($project + "\", "")

    "" | Add-Content $out
    "------------------------------" | Add-Content $out
    "FILE: $relative" | Add-Content $out
    "------------------------------" | Add-Content $out

    Copy-Item $_.FullName "$backupDir\$($relative.Replace('\','__')).before-admin-shell-inspection-$timestamp.txt" -Force

    "Line count: $((Get-Content $_.FullName).Count)" | Add-Content $out
    "" | Add-Content $out

    "IMPORTS / TOP SECTION:" | Add-Content $out
    Get-Content $_.FullName -TotalCount 80 | Add-Content $out

    "" | Add-Content $out
    "MAIN/SECTION CLASS HITS:" | Add-Content $out
    Select-String -Path $_.FullName -Pattern "<main|<section|className=`"" |
      Select-Object -First 60 |
      ForEach-Object {
        "line $($_.LineNumber): $($_.Line.Trim())"
      } |
      Add-Content $out
  }

"" | Add-Content $out
"==============================" | Add-Content $out
"ADMIN KEYWORD SEARCH" | Add-Content $out
"==============================" | Add-Content $out

$terms = @(
  "Master Control",
  "Module",
  "Human",
  "Audit",
  "Lead",
  "Service",
  "Activity",
  "AI",
  "localStorage",
  "return (",
  "<main"
)

foreach ($term in $terms) {
  "" | Add-Content $out
  "---- Search term: $term ----" | Add-Content $out

  Get-ChildItem "$project\app\admin" -Recurse -File |
    Where-Object { $_.Extension -in ".tsx", ".ts" } |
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
Write-Host "Admin shell inspection complete."
Write-Host "Upload this file:"
Write-Host $out
Write-Host ""
Write-Host "Backups saved in:"
Write-Host $backupDir
$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\app\list-property\page.tsx"
$backupDir = "$project\debug-output\backups"
$debugDir = "$project\debug-output"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
New-Item -ItemType Directory -Path $debugDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (!(Test-Path $file)) {
  Write-Host "ERROR: list-property page not found:"
  Write-Host $file
  exit 1
}

Copy-Item $file "$backupDir\list-property.DAMAGED-before-stable-restore-$timestamp.tsx" -Force

$restoreCandidate = Get-ChildItem $backupDir -Filter "list-property.before-carousel-*.tsx" |
  Sort-Object LastWriteTime -Descending |
  Select-Object -First 1

if (!$restoreCandidate) {
  Write-Host ""
  Write-Host "No before-carousel backup found. Showing available list-property backups:"
  Get-ChildItem $backupDir -Filter "list-property*.tsx" |
    Sort-Object LastWriteTime -Descending |
    Select-Object Name, LastWriteTime |
    Format-Table

  Write-Host ""
  Write-Host "Stop here and send me the visible backup list."
  exit 1
}

Copy-Item $restoreCandidate.FullName $file -Force

Write-Host ""
Write-Host "RESTORE COMPLETE"
Write-Host "Restored from:"
Write-Host $restoreCandidate.FullName
Write-Host ""
Write-Host "Damaged file preserved as:"
Write-Host "$backupDir\list-property.DAMAGED-before-stable-restore-$timestamp.tsx"
Write-Host ""
Write-Host "Now run:"
Write-Host "npm run dev"
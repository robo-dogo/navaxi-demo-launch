$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\app\list-property\page.tsx"
$backupDir = "$project\debug-output\backups"
$debugDir = "$project\debug-output"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
New-Item -ItemType Directory -Path $debugDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

$currentBrokenBackup = "$backupDir\list-property.BROKEN-before-restore-$timestamp.tsx"
Copy-Item $file $currentBrokenBackup -Force

$restoreCandidate = Get-ChildItem $backupDir -Filter "list-property.before-carousel-*.tsx" |
  Sort-Object LastWriteTime -Descending |
  Select-Object -First 1

if (!$restoreCandidate) {
  Write-Host ""
  Write-Host "Could not find list-property.before-carousel backup."
  Write-Host "Available list-property backups:"
  Get-ChildItem $backupDir -Filter "list-property*.tsx" |
    Sort-Object LastWriteTime -Descending |
    Select-Object Name, LastWriteTime |
    Format-Table
  exit 1
}

Copy-Item $restoreCandidate.FullName $file -Force

Write-Host ""
Write-Host "Restored /list-property from:"
Write-Host $restoreCandidate.FullName
Write-Host ""
Write-Host "Saved broken current file as:"
Write-Host $currentBrokenBackup
Write-Host ""
Write-Host "Now run:"
Write-Host "npm run dev"
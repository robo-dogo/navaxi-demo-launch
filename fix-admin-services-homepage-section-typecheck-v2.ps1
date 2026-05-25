$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\app\admin\services\page.tsx"
$backupDir = "$project\debug-output\backups"
$debugDir = "$project\debug-output"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
New-Item -ItemType Directory -Path $debugDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (!(Test-Path $file)) {
  Write-Host "File not found:"
  Write-Host $file
  exit 1
}

Copy-Item $file "$backupDir\admin-services.before-homepage-section-typecheck-fix-v2-$timestamp.tsx" -Force

$content = Get-Content $file -Raw

$oldPattern = 'const homepageReadyServices = businessServices\.filter\([\s\S]*?\)\.length;'

$newBlock = @'
const homepageReadyServices = businessServices.filter((service) => {
  const homepageSection = String(service.homepageSection);

  return homepageSection === "Allowed" || homepageSection === "Visible";
}).length;
'@

$newContent = [regex]::Replace($content, $oldPattern, $newBlock, 1)

if ($newContent -eq $content) {
  Write-Host "Replacement failed. Saving nearby lines for upload."
  Select-String -Path $file -Pattern "homepageReadyServices|homepageSection" -Context 5,5 |
    Out-File "$debugDir\admin-services-homepage-section-context.txt"

  Write-Host "Upload this file:"
  Write-Host "$debugDir\admin-services-homepage-section-context.txt"
  exit 1
}

Set-Content -Path $file -Value $newContent -Encoding UTF8

Write-Host ""
Write-Host "Admin services homepageSection typecheck fix v2 complete."
Write-Host "Updated:"
Write-Host $file
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir
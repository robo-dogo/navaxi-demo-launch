$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\app\admin\services\page.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (!(Test-Path $file)) {
  Write-Host "File not found:"
  Write-Host $file
  exit 1
}

Copy-Item $file "$backupDir\admin-services.before-homepage-section-typecheck-fix-$timestamp.tsx" -Force

$content = Get-Content $file -Raw

$content = $content.Replace(
'const homepageReadyServices = businessServices.filter(
  (service) =>
    service.homepageSection === "Allowed" ||
    service.homepageSection === "Visible"
).length;',
'const homepageReadyServices = businessServices.filter((service) => {
  const homepageSection = String(service.homepageSection);

  return homepageSection === "Allowed" || homepageSection === "Visible";
}).length;'
)

Set-Content -Path $file -Value $content -Encoding UTF8

Write-Host ""
Write-Host "Admin services homepageSection typecheck fix complete."
Write-Host "Updated:"
Write-Host $file
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir
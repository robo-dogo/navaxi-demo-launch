$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\components\Navbar.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (!(Test-Path $file)) {
  Write-Host "Navbar file not found:"
  Write-Host $file
  exit 1
}

Copy-Item $file "$backupDir\Navbar.before-contact-link-$timestamp.tsx" -Force

$content = Get-Content $file -Raw

$content = $content.Replace('href: "/#contact"', 'href: "/contact#consultation"')
$content = $content.Replace('href="/#contact"', 'href="/contact#consultation"')

Set-Content -Path $file -Value $content -Encoding UTF8

Write-Host ""
Write-Host "Navbar contact link patch complete."
Write-Host "Updated:"
Write-Host $file
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir
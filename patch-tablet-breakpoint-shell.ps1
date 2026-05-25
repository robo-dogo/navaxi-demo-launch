$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\components\Navbar.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (Test-Path $file) {
  Copy-Item $file "$backupDir\Navbar.before-tablet-breakpoint-shell-$timestamp.tsx" -Force
}

$content = Get-Content $file -Raw

# Tablet shell rule:
# Below lg = mobile-style shell with bottom business dock.
# lg and above = desktop shell with left business rail.

$content = $content.Replace("md:px-6", "lg:px-6")
$content = $content.Replace("md:text-2xl", "lg:text-2xl")
$content = $content.Replace("md:flex", "lg:flex")
$content = $content.Replace("md:hidden", "lg:hidden")
$content = $content.Replace("md:max-w-sm", "lg:max-w-sm")
$content = $content.Replace("md:flex-col", "lg:flex-col")
$content = $content.Replace("md:gap-2", "lg:gap-2")

Set-Content -Path $file -Value $content -Encoding UTF8

Write-Host ""
Write-Host "Tablet breakpoint shell patch complete."
Write-Host "Updated:"
Write-Host $file
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir
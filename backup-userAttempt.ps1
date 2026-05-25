$source = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$dest = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app_BACKUP_SHELL_LOCKED_$(Get-Date -Format 'yyyyMMdd-HHmmss')"

Copy-Item -Path $source -Destination $dest -Recurse -Force -Exclude ".next","node_modules"

Write-Host "Backup created:"
Write-Host $dest
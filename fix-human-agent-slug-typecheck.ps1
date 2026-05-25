$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\app\admin\human-agents\[slug]\page.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (!(Test-Path -LiteralPath $file)) {
  Write-Host "File not found:"
  Write-Host $file
  exit 1
}

Copy-Item -LiteralPath $file "$backupDir\human-agents-slug.before-typecheck-fix-$timestamp.tsx" -Force

$content = Get-Content -LiteralPath $file -Raw

$content = $content.Replace(
  'service.assignedAgents.includes(agent.name)',
  '(service.assignedAgents as readonly string[]).includes(agent.name)'
)

Set-Content -LiteralPath $file -Value $content -Encoding UTF8

Write-Host ""
Write-Host "HumanAgent slug typecheck fix complete."
Write-Host "Updated:"
Write-Host $file
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir
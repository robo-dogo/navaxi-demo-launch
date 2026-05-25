$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\app\admin\page.tsx"
$backupDir = "$project\debug-output\backups"
$debugDir = "$project\debug-output"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
New-Item -ItemType Directory -Path $debugDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (!(Test-Path $file)) {
  Write-Host "Main admin page not found:"
  Write-Host $file
  exit 1
}

Copy-Item $file "$backupDir\admin-page.before-metro-bridge-$timestamp.tsx" -Force

$content = Get-Content $file -Raw
$warnings = @()

# ------------------------------------------------------------
# 1. Rename existing /admin/modules card from Module Controls
#    to Admin Metro Station.
# ------------------------------------------------------------

$before = $content

$content = $content.Replace(
  '<h3 className="font-semibold text-gray-900">Module Controls</h3>',
  '<h3 className="font-semibold text-gray-900">Admin Metro Station</h3>'
)

$content = $content.Replace(
  'Safe hub for advanced admin modules.',
  'Safe routing hub for Master Control, modules, services, HumanAgents, homepage sections, lead tools, and audit rooms.'
)

# ------------------------------------------------------------
# 2. Upgrade heading copy if the existing advanced admin block has it.
# ------------------------------------------------------------

$content = $content.Replace(
  'Advanced Admin / Expansion Controls',
  'Admin Metro Station / Expansion Controls'
)

$content = $content.Replace(
  'Separate admin rooms for modules, services, homepage sections, HumanAgents, listing intelligence, lead routing, audit logs, and',
  'Metro-station routing for modules, services, homepage sections, HumanAgents, listing intelligence, lead routing, audit logs, and'
)

# ------------------------------------------------------------
# 3. If a visible card still says Module Controls because class differs,
#    use a narrow fallback around href="/admin/modules".
# ------------------------------------------------------------

if ($content -notmatch 'Admin Metro Station') {
  $warnings += "Direct text replacement did not find Admin Metro Station target. Applying fallback."

  $content = [regex]::Replace(
    $content,
    '(href="/admin/modules"[\s\S]{0,500}?<h3[^>]*>)(.*?)(</h3>)',
    '$1Admin Metro Station$3',
    1
  )

  $content = [regex]::Replace(
    $content,
    '(href="/admin/modules"[\s\S]{0,800}?<p[^>]*>)(.*?)(</p>)',
    '$1Safe routing hub for Master Control, modules, services, HumanAgents, homepage sections, lead tools, and audit rooms.$3',
    1
  )
}

# ------------------------------------------------------------
# 4. Guard checks.
# ------------------------------------------------------------

if ($content -notmatch 'href="/admin/modules"') {
  $warnings += "Could not confirm /admin/modules link exists after patch."
}

if ($content -notmatch 'Admin Metro Station') {
  $warnings += "Could not confirm Admin Metro Station text after patch."
}

if ($warnings.Count -gt 0) {
  $warnings | Out-File "$debugDir\patch-admin-main-metro-bridge-warnings.txt"
  Write-Host ""
  Write-Host "Warnings saved to:"
  Write-Host "$debugDir\patch-admin-main-metro-bridge-warnings.txt"
}

Set-Content -Path $file -Value $content -Encoding UTF8

Write-Host ""
Write-Host "Main admin metro bridge patch complete."
Write-Host "Updated:"
Write-Host $file
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir
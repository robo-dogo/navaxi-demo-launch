$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\app\property\[id]\page.tsx"
$componentFile = "$project\components\PublicAIShell.tsx"
$backupDir = "$project\debug-output\backups"
$debugDir = "$project\debug-output"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
New-Item -ItemType Directory -Path $debugDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (!(Test-Path -LiteralPath $file)) {
  Write-Host "Property detail page not found:"
  Write-Host $file
  exit 1
}

if (!(Test-Path $componentFile)) {
  Write-Host "PublicAIShell component not found. Stop here and tell ChatGPT."
  Write-Host $componentFile
  exit 1
}

Copy-Item -LiteralPath $file "$backupDir\property-id-page.before-shell-$timestamp.tsx" -Force

$content = Get-Content -LiteralPath $file -Raw
$warnings = @()

# Add shared shell import.
if ($content -notmatch 'PublicAIShell') {
  $content = $content.Replace(
    'import { properties as starterProperties } from "@/data/properties";',
    'import { properties as starterProperties } from "@/data/properties";' + "`r`n" + 'import PublicAIShell from "@/components/PublicAIShell";'
  )
}

# Fix a few visible mojibake strings while we are here.
$content = $content.Replace('â† Back to listings', '← Back to listings')
$content = $content.Replace('Saved âœ“', 'Saved ✓')
$content = $content.Replace('âœ¨', '✨')
$content = $content.Replace('âœ…', '✅')
$content = $content.Replace('ðŸ“', '📍')

# Wrap every top-level return <main> with PublicAIShell.
# This keeps all existing detail-page logic intact.
$content = $content.Replace(
  '<main className="min-h-screen bg-slate-100 px-6 py-28">',
  '<>' + "`r`n" + '      <PublicAIShell placeholder="Ask about this property, enquiry, visit planning, documents, or nearby services..." compactLabel="SF" />' + "`r`n" + '      <main className="min-h-screen bg-[#f8fafc] px-4 pb-44 pt-44 md:px-6 md:pt-48 lg:pb-44 lg:pt-28">'
)

# In case any page state had bg-slate-50 variant later.
$content = $content.Replace(
  '<main className="min-h-screen bg-slate-50 px-6 py-28">',
  '<>' + "`r`n" + '      <PublicAIShell placeholder="Ask about this property, enquiry, visit planning, documents, or nearby services..." compactLabel="SF" />' + "`r`n" + '      <main className="min-h-screen bg-[#f8fafc] px-4 pb-44 pt-44 md:px-6 md:pt-48 lg:pb-44 lg:pt-28">'
)

# Close the fragments for the three top-level returns.
$content = [regex]::Replace(
  $content,
  '(?m)^    </main>\r?\n  \);',
  '      </main>' + "`r`n" + '    </>' + "`r`n" + '  );'
)

# Make the main detail card visually softer, without changing structure.
$content = $content.Replace(
  'className="overflow-hidden rounded-3xl bg-white shadow"',
  'className="overflow-hidden rounded-[2rem] bg-white/95 shadow-xl ring-1 ring-slate-200/70 backdrop-blur dark:bg-white/5 dark:ring-white/10"'
)

$content = $content.Replace(
  'className="h-80 w-full object-cover"',
  'className="h-80 w-full object-cover md:h-[28rem]"'
)

# Softer detail cards.
$content = $content.Replace(
  'className="rounded-xl border border-slate-200 bg-white p-4 shadow-sm"',
  'className="rounded-2xl border border-slate-200 bg-white p-4 shadow-sm dark:border-white/10 dark:bg-white/5"'
)

$content = $content.Replace(
  'className="rounded-2xl border border-slate-200 bg-slate-50 p-5"',
  'className="rounded-3xl border border-slate-200 bg-white/80 p-5 shadow-sm dark:border-white/10 dark:bg-white/5"'
)

# Guard: confirm shell import and component insertion happened.
if ($content -notmatch 'import PublicAIShell') {
  $warnings += "PublicAIShell import was not inserted."
}

if ($content -notmatch '<PublicAIShell placeholder=') {
  $warnings += "PublicAIShell JSX was not inserted."
}

if ($warnings.Count -gt 0) {
  $warnings | Out-File "$debugDir\patch-shell-property-detail-warnings.txt"
  Write-Host ""
  Write-Host "Warnings saved to:"
  Write-Host "$debugDir\patch-shell-property-detail-warnings.txt"
}

Set-Content -LiteralPath $file -Value $content -Encoding UTF8

Write-Host ""
Write-Host "Shell propagated to /property/[id]."
Write-Host "Updated:"
Write-Host $file
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir
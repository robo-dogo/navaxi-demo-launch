$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\app\list-property\page.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (!(Test-Path $file)) {
  Write-Host "List property page not found:"
  Write-Host $file
  exit 1
}

Copy-Item $file "$backupDir\list-property.before-carousel-hydration-fix-$timestamp.tsx" -Force

$content = Get-Content $file -Raw

# Replace the in-slab Previous button behavior.
$content = $content.Replace(
'onClick={() => goToStep(activeStep - 1)}
                      disabled={activeStep === 0}
                      className="rounded-full border border-white/70 bg-white/75 px-4 py-2 text-xs font-black text-slate-700 transition hover:bg-white disabled:cursor-not-allowed disabled:opacity-40 dark:border-white/10 dark:bg-white/5 dark:text-white"',
'onClick={() => {
                        if (activeStep > 0) goToStep(activeStep - 1);
                      }}
                      aria-disabled={activeStep === 0}
                      className={`rounded-full border border-white/70 bg-white/75 px-4 py-2 text-xs font-black text-slate-700 transition hover:bg-white dark:border-white/10 dark:bg-white/5 dark:text-white ${
                        activeStep === 0 ? "cursor-not-allowed opacity-40" : ""
                      }`}'
)

# Replace the in-slab Next button behavior.
$content = $content.Replace(
'onClick={() => goToStep(activeStep + 1)}
                      disabled={activeStep === slabSteps.length - 1}
                      className="rounded-full bg-slate-950 px-4 py-2 text-xs font-black text-white transition hover:bg-slate-800 disabled:cursor-not-allowed disabled:opacity-40 dark:bg-white dark:text-slate-950"',
'onClick={() => {
                        if (activeStep < slabSteps.length - 1) goToStep(activeStep + 1);
                      }}
                      aria-disabled={activeStep === slabSteps.length - 1}
                      className={`rounded-full bg-slate-950 px-4 py-2 text-xs font-black text-white transition hover:bg-slate-800 dark:bg-white dark:text-slate-950 ${
                        activeStep === slabSteps.length - 1 ? "cursor-not-allowed opacity-40" : ""
                      }`}'
)

Set-Content -Path $file -Value $content -Encoding UTF8

Write-Host ""
Write-Host "Listing carousel hydration fix complete."
Write-Host "Updated:"
Write-Host $file
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir
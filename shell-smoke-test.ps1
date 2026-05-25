$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$debugDir = "$project\debug-output"
$out = "$debugDir\shell-smoke-test-results.txt"

New-Item -ItemType Directory -Path $debugDir -Force | Out-Null
Set-Location $project

"STAYFINDER SHELL SMOKE TEST" | Out-File $out
"Generated: $(Get-Date)" | Add-Content $out
"Project: $project" | Add-Content $out
"" | Add-Content $out

"==============================" | Add-Content $out
"ROUTE FILE CHECK" | Add-Content $out
"==============================" | Add-Content $out

$files = @(
  "app\page.tsx",
  "app\list-property\page.tsx",
  "app\property\[id]\page.tsx",
  "app\saved\page.tsx",
  "app\admin\page.tsx",
  "app\admin\modules\page.tsx",
  "components\Navbar.tsx",
  "components\PublicAIShell.tsx"
)

foreach ($relative in $files) {
  $path = Join-Path $project $relative

  if ($relative -like "*[*]*") {
    $exists = Test-Path -LiteralPath $path
  } else {
    $exists = Test-Path $path
  }

  "$relative : $(if ($exists) { 'FOUND' } else { 'MISSING' })" | Add-Content $out
}

"" | Add-Content $out
"==============================" | Add-Content $out
"PUBLIC AI SHELL USAGE" | Add-Content $out
"==============================" | Add-Content $out

$publicFiles = @(
  "app\list-property\page.tsx",
  "app\property\[id]\page.tsx",
  "app\saved\page.tsx"
)

foreach ($relative in $publicFiles) {
  $path = Join-Path $project $relative

  if ($relative -like "*[*]*") {
    $content = if (Test-Path -LiteralPath $path) { Get-Content -LiteralPath $path -Raw } else { "" }
  } else {
    $content = if (Test-Path $path) { Get-Content $path -Raw } else { "" }
  }

  "$relative : PublicAIShell=$($content -match 'PublicAIShell')" | Add-Content $out
}

"" | Add-Content $out
"==============================" | Add-Content $out
"ADMIN METRO CHECK" | Add-Content $out
"==============================" | Add-Content $out

$adminMain = Get-Content "$project\app\admin\page.tsx" -Raw
$adminModules = Get-Content "$project\app\admin\modules\page.tsx" -Raw

"/admin/page.tsx has Admin Metro Station: $($adminMain -match 'Admin Metro Station')" | Add-Content $out
"/admin/page.tsx has /admin/modules link: $($adminMain -match 'href=`"/admin/modules`"')" | Add-Content $out
"/admin/modules/page.tsx has Admin Metro Station: $($adminModules -match 'Admin Metro Station')" | Add-Content $out
"/admin/modules/page.tsx has Master Control Room link: $($adminModules -match '/admin/master-control')" | Add-Content $out

"" | Add-Content $out
"==============================" | Add-Content $out
"NPM BUILD CHECK" | Add-Content $out
"==============================" | Add-Content $out

try {
  npm run build *>&1 | Tee-Object -FilePath "$debugDir\npm-build-output.txt"
  "npm run build completed. See npm-build-output.txt." | Add-Content $out
} catch {
  "npm run build failed or threw an exception. See npm-build-output.txt if created." | Add-Content $out
  $_ | Out-String | Add-Content $out
}

"" | Add-Content $out
"Smoke test complete." | Add-Content $out
"Results saved to: $out" | Add-Content $out

Write-Host ""
Write-Host "Shell smoke test complete."
Write-Host "Upload if there are errors:"
Write-Host $out
Write-Host "$debugDir\npm-build-output.txt"
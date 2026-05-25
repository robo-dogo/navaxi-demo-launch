$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$debug = "$project\debug-output"

New-Item -ItemType Directory -Path $debug -Force | Out-Null

Set-Location $project

npm run dev 2>&1 | Tee-Object "$debug\latest-error.txt"

Write-Host ""
Write-Host "Saved error/output to:"
Write-Host "$debug\latest-error.txt"
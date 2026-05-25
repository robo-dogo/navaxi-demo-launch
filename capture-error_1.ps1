





---------------------------------

$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$debug = "$project\debug-output"

New-Item -ItemType Directory -Path $debug -Force | Out-Null

Set-Location $project

npm run dev 2>&1 | Tee-Object "$debug\latest-error.txt"

Write-Host "Error/output saved to: $debug\latest-error.txt"



powershell -ExecutionPolicy Bypass -File .\capture-error_1.ps1
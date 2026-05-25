$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$debug = "$project\debug-output"

$stressPage = "$project\app\admin\stress-test\page.tsx"

New-Item -ItemType Directory -Path $debug -Force | Out-Null

Get-Content $stressPage -TotalCount 320 |
Out-File "$debug\stress-test-page-top.txt" -Encoding utf8

Select-String -Path $stressPage -Pattern "import|stress|test|status|property|admin|module|field|return|Link|map|filter|properties|adminExpansion" -Context 2,2 |
Out-File "$debug\stress-test-page-search.txt" -Encoding utf8

Write-Host "Stress-test debug files created in: $debug"
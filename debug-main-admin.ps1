$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$debug = "$project\debug-output"

$adminPage = "$project\app\admin\page.tsx"

New-Item -ItemType Directory -Path $debug -Force | Out-Null

Get-Content $adminPage -TotalCount 360 |
Out-File "$debug\main-admin-page-top.txt" -Encoding utf8

Select-String -Path $adminPage -Pattern "import|Link|modules|master|fields|stress|service|human|homepage|return|admin|property|listing|map|filter" -Context 2,2 |
Out-File "$debug\main-admin-page-search.txt" -Encoding utf8

Write-Host "Main admin debug files created in: $debug"
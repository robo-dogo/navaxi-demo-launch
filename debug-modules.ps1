$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$debug = "$project\debug-output"

$modulesPage = "$project\app\admin\modules\page.tsx"

New-Item -ItemType Directory -Path $debug -Force | Out-Null

Get-Content $modulesPage -TotalCount 300 |
Out-File "$debug\modules-page-top.txt" -Encoding utf8

Select-String -Path $modulesPage -Pattern "import|adminModules|module|status|route|return|Link|map|filter|adminExpansion|master|human|services|homepage" -Context 2,2 |
Out-File "$debug\modules-page-search.txt" -Encoding utf8

Write-Host "Modules debug files created in: $debug"
$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$debug = "$project\debug-output"

$fieldsPage = "$project\app\admin\fields\page.tsx"

New-Item -ItemType Directory -Path $debug -Force | Out-Null

Get-Content $fieldsPage -TotalCount 340 |
Out-File "$debug\fields-page-top.txt" -Encoding utf8

Select-String -Path $fieldsPage -Pattern "import|field|fields|dimension|custom|property|quality|listing|return|Link|map|filter|adminExpansion|properties" -Context 2,2 |
Out-File "$debug\fields-page-search.txt" -Encoding utf8

Write-Host "Fields debug files created in: $debug"
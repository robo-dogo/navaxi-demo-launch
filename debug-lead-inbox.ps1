$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$debug = "$project\debug-output"
$file = "$project\app\admin\master-control\lead-inbox\page.tsx"

New-Item -ItemType Directory -Path $debug -Force | Out-Null

Get-Content $file -TotalCount 280 |
Out-File "$debug\lead-inbox-top.txt" -Encoding utf8

Select-String -Path $file -Pattern "import|lead|inbox|status|source|route|routing|return|Link|map|filter|adminLeads|leadRouting|adminExpansion" -Context 2,2 |
Out-File "$debug\lead-inbox-search.txt" -Encoding utf8

Write-Host "Lead inbox debug files created in: $debug"
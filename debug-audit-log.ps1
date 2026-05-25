$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$debug = "$project\debug-output"

New-Item -ItemType Directory -Path $debug -Force | Out-Null

Get-Content "$project\app\admin\master-control\audit-log\page.tsx" -TotalCount 220 |
Out-File "$debug\audit-log-top.txt" -Encoding utf8

Select-String -Path "$project\app\admin\master-control\audit-log\page.tsx" -Pattern "import|auditLogs|adminPermissionRoles|immutable|return|Link|map|filter" -Context 2,2 |
Out-File "$debug\audit-log-search.txt" -Encoding utf8

Write-Host "Debug files created in: $debug"
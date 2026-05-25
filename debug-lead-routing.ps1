$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$debug = "$project\debug-output"
$file = "$project\app\admin\master-control\lead-routing\page.tsx"

New-Item -ItemType Directory -Path $debug -Force | Out-Null

Get-Content $file -TotalCount 260 |
Out-File "$debug\lead-routing-top.txt" -Encoding utf8

Select-String -Path $file -Pattern "import|lead|route|routing|status|return|Link|map|filter|adminExpansion|leadRouting" -Context 2,2 |
Out-File "$debug\lead-routing-search.txt" -Encoding utf8

Write-Host "Lead routing debug files created in: $debug"
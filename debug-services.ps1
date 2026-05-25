$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$debug = "$project\debug-output"

$servicesPage = "$project\app\admin\services\page.tsx"
$serviceSlugPage = "$project\app\admin\services\[slug]\page.tsx"

New-Item -ItemType Directory -Path $debug -Force | Out-Null

Get-Content $servicesPage -TotalCount 260 |
Out-File "$debug\services-page-top.txt" -Encoding utf8

Select-String -Path $servicesPage -Pattern "import|businessServices|service|route|status|ownerControl|return|Link|map|filter|adminExpansion" -Context 2,2 |
Out-File "$debug\services-page-search.txt" -Encoding utf8

Get-Content -LiteralPath $serviceSlugPage -TotalCount 280 |
Out-File "$debug\services-slug-top.txt" -Encoding utf8

Select-String -LiteralPath $serviceSlugPage -Pattern "import|businessServices|params|slug|service|allowedControls|blockedControls|return|Link|map|filter|adminExpansion" -Context 2,2 |
Out-File "$debug\services-slug-search.txt" -Encoding utf8

Write-Host "Services debug files created in: $debug"
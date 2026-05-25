$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$debug = "$project\debug-output"

$homeSectionsPage = "$project\app\admin\homepage-sections\page.tsx"
$homeSectionSlugPage = "$project\app\admin\homepage-sections\[slug]\page.tsx"

New-Item -ItemType Directory -Path $debug -Force | Out-Null

Get-Content $homeSectionsPage -TotalCount 280 |
Out-File "$debug\homepage-sections-page-top.txt" -Encoding utf8

Select-String -Path $homeSectionsPage -Pattern "import|homepageSections|section|status|order|visibility|controls|return|Link|map|filter|adminExpansion" -Context 2,2 |
Out-File "$debug\homepage-sections-page-search.txt" -Encoding utf8

Get-Content -LiteralPath $homeSectionSlugPage -TotalCount 320 |
Out-File "$debug\homepage-sections-slug-top.txt" -Encoding utf8

Select-String -LiteralPath $homeSectionSlugPage -Pattern "import|homepageSections|params|slug|section|allowedControls|blockedControls|status|order|return|Link|map|filter|adminExpansion" -Context 2,2 |
Out-File "$debug\homepage-sections-slug-search.txt" -Encoding utf8

Write-Host "Homepage Sections debug files created in: $debug"
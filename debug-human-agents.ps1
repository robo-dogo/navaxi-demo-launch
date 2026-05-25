$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$debug = "$project\debug-output"

$agentsPage = "$project\app\admin\human-agents\page.tsx"
$agentSlugPage = "$project\app\admin\human-agents\[slug]\page.tsx"

New-Item -ItemType Directory -Path $debug -Force | Out-Null

Get-Content $agentsPage -TotalCount 280 |
Out-File "$debug\human-agents-page-top.txt" -Encoding utf8

Select-String -Path $agentsPage -Pattern "import|humanAgents|agent|status|commission|payout|route|return|Link|map|filter|adminExpansion" -Context 2,2 |
Out-File "$debug\human-agents-page-search.txt" -Encoding utf8

Get-Content -LiteralPath $agentSlugPage -TotalCount 320 |
Out-File "$debug\human-agents-slug-top.txt" -Encoding utf8

Select-String -LiteralPath $agentSlugPage -Pattern "import|humanAgents|params|slug|agent|assignedServices|allowedControls|blockedControls|commission|payout|return|Link|map|filter|adminExpansion" -Context 2,2 |
Out-File "$debug\human-agents-slug-search.txt" -Encoding utf8

Write-Host "HumanAgents debug files created in: $debug"
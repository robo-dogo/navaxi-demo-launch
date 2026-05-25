$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$debug = "$project\debug-output"

New-Item -ItemType Directory -Path $debug -Force | Out-Null

@"
=== RUPEE / ENCODING SEARCH ===
"@ | Out-File "$debug\rupee-symbol-report.txt" -Encoding utf8

Select-String -Path "$project\data\adminExpansion.ts" -Pattern "850|commission|â|₹" -Context 2,2 |
Out-File "$debug\rupee-symbol-report.txt" -Append -Encoding utf8

@"

=== HUMAN AGENTS PAGE SEARCH ===
"@ | Out-File "$debug\rupee-symbol-report.txt" -Append -Encoding utf8

Select-String -Path "$project\app\admin\human-agents\page.tsx" -Pattern "850|commission|â|₹" -Context 2,2 |
Out-File "$debug\rupee-symbol-report.txt" -Append -Encoding utf8

@"

=== HUMAN AGENTS SLUG PAGE SEARCH ===
"@ | Out-File "$debug\rupee-symbol-report.txt" -Append -Encoding utf8

Select-String -LiteralPath "$project\app\admin\human-agents\[slug]\page.tsx" -Pattern "850|commission|â|₹" -Context 2,2 |
Out-File "$debug\rupee-symbol-report.txt" -Append -Encoding utf8

Write-Host "Rupee symbol report created:"
Write-Host "$debug\rupee-symbol-report.txt"
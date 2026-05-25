$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"

$files = @(
  "$project\data\adminExpansion.ts",
  "$project\app\admin\human-agents\page.tsx",
  "$project\app\admin\human-agents\[slug]\page.tsx",
  "$project\app\admin\services\page.tsx",
  "$project\app\admin\services\[slug]\page.tsx",
  "$project\app\admin\master-control\lead-inbox\page.tsx",
  "$project\app\admin\master-control\lead-routing\page.tsx",
  "$project\app\admin\master-control\listing-intelligence\page.tsx"
)

foreach ($file in $files) {
  if (Test-Path -LiteralPath $file) {
    $content = Get-Content -LiteralPath $file -Raw

    $content = $content.Replace("â‚¹", "₹")
    $content = $content.Replace("Â·", "·")

    Set-Content -LiteralPath $file -Value $content -Encoding UTF8
    Write-Host "Cleaned: $file"
  }
}

Write-Host "Encoding cleanup complete."
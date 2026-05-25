$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"

$files = @(
  "$project\data\adminExpansion.ts",
  "$project\app\admin\human-agents\page.tsx",
  "$project\app\admin\human-agents\[slug]\page.tsx"
)

foreach ($file in $files) {
  if (Test-Path -LiteralPath $file) {
    $content = Get-Content -LiteralPath $file -Raw

    $content = $content.Replace("â‚¹", "₹")
    $content = $content.Replace("â₹¹", "₹")
    $content = $content.Replace("Â₹", "₹")
    $content = $content.Replace("Â·", "·")

    $content = $content.Replace('commission: "â‚¹5,850"', 'commission: "₹5,850"')
    $content = $content.Replace('commission: "â‚¹12,400"', 'commission: "₹12,400"')
    $content = $content.Replace('commission: "â‚¹3,100"', 'commission: "₹3,100"')

    Set-Content -LiteralPath $file -Value $content -Encoding UTF8
    Write-Host "Cleaned: $file"
  }
}

Write-Host "Forced rupee cleanup complete."
$path = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app\data\adminExpansion.ts"

$content = Get-Content -LiteralPath $path -Raw

$content = $content.Replace('commission: "â‚¹12,400"', 'commission: "₹12,400"')
$content = $content.Replace('commission: "â‚¹3,100"', 'commission: "₹3,100"')
$content = $content.Replace('commission: "â‚¹5,850"', 'commission: "₹5,850"')

Set-Content -LiteralPath $path -Value $content -Encoding UTF8

Write-Host "Fixed commission rupee symbols in data/adminExpansion.ts"
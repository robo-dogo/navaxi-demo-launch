$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"

$agentsPage = "$project\app\admin\human-agents\page.tsx"
$agentSlugPage = "$project\app\admin\human-agents\[slug]\page.tsx"

# Fix registry list display.
$agentsContent = Get-Content -LiteralPath $agentsPage -Raw
$agentsContent = $agentsContent.Replace("{agent.commission}", "{formatInr(parseMoney(agent.commission))}")
Set-Content -LiteralPath $agentsPage -Value $agentsContent -Encoding UTF8

# Fix individual agent page display.
$slugContent = Get-Content -LiteralPath $agentSlugPage -Raw

if ($slugContent -notmatch "function parseMoney") {
  $helperBlock = @'
const statusClasses: Record<string, string> = {
  Approved: "bg-green-100 text-green-700 border-green-200",
  Pending: "bg-yellow-100 text-yellow-700 border-yellow-200",
  Review: "bg-blue-100 text-blue-700 border-blue-200",
};

function parseMoney(value: string) {
  const numericValue = Number(value.replace(/[^0-9]/g, ""));
  return Number.isFinite(numericValue) ? numericValue : 0;
}

function formatInr(value: number) {
  return new Intl.NumberFormat("en-IN", {
    style: "currency",
    currency: "INR",
    maximumFractionDigits: 0,
  }).format(value);
}
'@

  $slugContent = $slugContent -replace 'const statusClasses: Record<string, string> = \{[\s\S]*?\};', $helperBlock
}

$slugContent = $slugContent.Replace("{agent.commission}", "{formatInr(parseMoney(agent.commission))}")

Set-Content -LiteralPath $agentSlugPage -Value $slugContent -Encoding UTF8

Write-Host "HumanAgent commission display fixed."
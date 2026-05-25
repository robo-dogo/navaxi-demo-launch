$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$debug = "$project\debug-output"

New-Item -ItemType Directory -Path $debug -Force | Out-Null

$ports = @(3000, 3001)
$baseUrl = $null

foreach ($port in $ports) {
  try {
    $response = Invoke-WebRequest "http://localhost:$port/admin" -UseBasicParsing -TimeoutSec 5
    if ($response.StatusCode -eq 200) {
      $baseUrl = "http://localhost:$port"
      break
    }
  } catch {}
}

if (-not $baseUrl) {
  "No running Next dev server found on port 3000 or 3001." |
    Out-File "$debug\admin-route-smoke-test.txt" -Encoding utf8

  Write-Host "No running Next dev server found. Run npm run dev first."
  exit
}

$routes = @(
  "/admin",
  "/admin/fields",
  "/admin/stress-test",
  "/admin/modules",
  "/admin/master-control",
  "/admin/master-control/listing-intelligence",
  "/admin/master-control/audit-log",
  "/admin/master-control/lead-routing",
  "/admin/master-control/lead-inbox",
  "/admin/services",
  "/admin/services/rental-agreement-help",
  "/admin/services/furniture-rental",
  "/admin/human-agents",
  "/admin/human-agents/amit-sharma",
  "/admin/human-agents/riya-verma",
  "/admin/human-agents/farhan-khan",
  "/admin/homepage-sections",
  "/admin/homepage-sections/featured-properties",
  "/admin/homepage-sections/rental-agreement-help"
)

"ADMIN ROUTE SMOKE TEST" | Out-File "$debug\admin-route-smoke-test.txt" -Encoding utf8
"Base URL: $baseUrl" | Out-File "$debug\admin-route-smoke-test.txt" -Append -Encoding utf8
"Timestamp: $(Get-Date)" | Out-File "$debug\admin-route-smoke-test.txt" -Append -Encoding utf8
"" | Out-File "$debug\admin-route-smoke-test.txt" -Append -Encoding utf8

foreach ($route in $routes) {
  $url = "$baseUrl$route"

  try {
    $response = Invoke-WebRequest $url -UseBasicParsing -TimeoutSec 10
    "OK    $($response.StatusCode)    $route" |
      Out-File "$debug\admin-route-smoke-test.txt" -Append -Encoding utf8
  } catch {
    "FAIL  $route" |
      Out-File "$debug\admin-route-smoke-test.txt" -Append -Encoding utf8

    "      $($_.Exception.Message)" |
      Out-File "$debug\admin-route-smoke-test.txt" -Append -Encoding utf8
  }
}

Write-Host "Admin route smoke test saved:"
Write-Host "$debug\admin-route-smoke-test.txt"
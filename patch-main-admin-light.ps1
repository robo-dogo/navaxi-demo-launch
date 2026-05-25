$file = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app\app\admin\page.tsx"

$content = Get-Content -LiteralPath $file -Raw

# Remove temporary render-test banner.
$content = $content.Replace(
'        <div className="rounded-xl bg-red-100 p-4 font-bold text-red-800">
          ADMIN PAGE RENDER TEST
        </div>
',
''
)

# Replace only the existing Advanced Admin block.
$advancedBlock = @'
        <section className="mt-8 rounded-2xl border bg-white p-6 shadow-sm">
          <div className="mb-4">
            <p className="text-sm font-semibold text-blue-600">
              Advanced Admin
            </p>
            <h2 className="text-2xl font-bold text-gray-900">
              Expansion Controls
            </h2>
            <p className="mt-1 max-w-4xl text-sm leading-6 text-gray-600">
              Separate admin rooms for modules, services, homepage sections,
              HumanAgents, listing intelligence, lead routing, audit logs, and
              business operations. Core StayFinder branding stays protected.
            </p>
          </div>

          <div className="mb-5 rounded-xl border border-blue-100 bg-blue-50 p-4">
            <h3 className="font-semibold text-blue-900">
              Safe Admin Boundary
            </h3>
            <p className="mt-1 text-sm leading-6 text-blue-800">
              Business-owner controls can expand operations and service
              visibility. They cannot rebrand StayFinder, change the visual
              identity, change the color system, or transform the site into a
              different marketplace.
            </p>
          </div>

          <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
            <Link
              href="/admin/modules"
              className="rounded-xl border p-4 transition hover:border-blue-400 hover:bg-blue-50"
            >
              <h3 className="font-semibold text-gray-900">Module Controls</h3>
              <p className="mt-1 text-sm text-gray-600">
                Safe hub for advanced admin modules.
              </p>
            </Link>

            <Link
              href="/admin/master-control"
              className="rounded-xl border p-4 transition hover:border-blue-400 hover:bg-blue-50"
            >
              <h3 className="font-semibold text-gray-900">
                Master Control Room
              </h3>
              <p className="mt-1 text-sm text-gray-600">
                Analytics, audit logs, listing intelligence, and operations.
              </p>
            </Link>

            <Link
              href="/admin/master-control/listing-intelligence"
              className="rounded-xl border p-4 transition hover:border-blue-400 hover:bg-blue-50"
            >
              <h3 className="font-semibold text-gray-900">
                Listing Intelligence
              </h3>
              <p className="mt-1 text-sm text-gray-600">
                AI-ready listing quality, media standards, and search controls.
              </p>
            </Link>

            <Link
              href="/admin/master-control/lead-inbox"
              className="rounded-xl border p-4 transition hover:border-blue-400 hover:bg-blue-50"
            >
              <h3 className="font-semibold text-gray-900">Lead Inbox</h3>
              <p className="mt-1 text-sm text-gray-600">
                Review property inquiries, service leads, and assignments.
              </p>
            </Link>

            <Link
              href="/admin/master-control/lead-routing"
              className="rounded-xl border p-4 transition hover:border-blue-400 hover:bg-blue-50"
            >
              <h3 className="font-semibold text-gray-900">Lead Routing</h3>
              <p className="mt-1 text-sm text-gray-600">
                Control where leads route across owners, agents, and services.
              </p>
            </Link>

            <Link
              href="/admin/master-control/audit-log"
              className="rounded-xl border p-4 transition hover:border-blue-400 hover:bg-blue-50"
            >
              <h3 className="font-semibold text-gray-900">Audit Log</h3>
              <p className="mt-1 text-sm text-gray-600">
                Display immutable admin activity records.
              </p>
            </Link>

            <Link
              href="/admin/human-agents"
              className="rounded-xl border p-4 transition hover:border-blue-400 hover:bg-blue-50"
            >
              <h3 className="font-semibold text-gray-900">HumanAgents</h3>
              <p className="mt-1 text-sm text-gray-600">
                Manage affiliate, referral, and field agents.
              </p>
            </Link>

            <Link
              href="/admin/services"
              className="rounded-xl border p-4 transition hover:border-blue-400 hover:bg-blue-50"
            >
              <h3 className="font-semibold text-gray-900">Services</h3>
              <p className="mt-1 text-sm text-gray-600">
                Manage property-related business services.
              </p>
            </Link>

            <Link
              href="/admin/homepage-sections"
              className="rounded-xl border p-4 transition hover:border-blue-400 hover:bg-blue-50"
            >
              <h3 className="font-semibold text-gray-900">
                Homepage Sections
              </h3>
              <p className="mt-1 text-sm text-gray-600">
                Show, hide, and order safe homepage sections.
              </p>
            </Link>
          </div>
        </section>

'@

$pattern = '(?s)\s*<section className="mt-8 rounded-2xl border bg-white p-6 shadow-sm">.*?</section>\s*(?=<section className="grid gap-3 sm:grid-cols-2 lg:grid-cols-6">)'

if ($content -match $pattern) {
  $content = [regex]::Replace($content, $pattern, "`r`n" + $advancedBlock, 1)
  Set-Content -LiteralPath $file -Value $content -Encoding UTF8
  Write-Host "Main admin page lightly patched successfully."
} else {
  Write-Host "Advanced Admin block pattern not found. No replacement made."
}
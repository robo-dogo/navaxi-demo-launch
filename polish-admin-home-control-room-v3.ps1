$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\demo-admin-hub\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.admin-home-polish-v3-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

# Deep purple admin background
$text = $text.Replace(
  '<main className="min-h-screen bg-slate-950 px-3 py-4 text-white sm:px-4 md:px-6">',
  '<main className="min-h-screen bg-[#160b2e] px-3 py-4 text-white sm:px-4 md:px-6">'
)

# Make top slab more purple instead of slate-only
$text = $text.Replace(
  '<section className="rounded-[1.6rem] border border-orange-300/30 bg-slate-900 p-3 shadow-2xl md:p-4">',
  '<section className="rounded-[1.6rem] border border-orange-300/30 bg-[#241044] p-3 shadow-2xl md:p-4">'
)

$text = $text.Replace(
  '<div className="rounded-[1.25rem] bg-slate-950/70 p-4 ring-1 ring-white/10">',
  '<div className="rounded-[1.25rem] bg-[#120725]/80 p-4 ring-1 ring-white/10">',
  1
)

# Insert Business Briefing strip above stats section if not already present.
$statsMarker = '<section className="grid grid-cols-4 gap-2">'
$briefingBlock = @'
        <section className="rounded-[1.35rem] border border-yellow-300/25 bg-[#2b1452] p-3 shadow-lg">
          <div className="grid gap-3 md:grid-cols-[1fr_14rem]">
            <div>
              <p className="text-[10px] font-black uppercase tracking-[0.24em] text-yellow-200">
                Business Briefing
              </p>

              <h2 className="mt-1 text-lg font-black text-white md:text-2xl">
                Quick boardroom view before numbers
              </h2>

              <p className="mt-1 max-w-4xl text-xs font-semibold leading-5 text-purple-100/75 md:text-sm">
                Use this section when explaining the business quickly: inventory, leads,
                traffic, intent signals, and current opportunity at a glance.
              </p>
            </div>

            <div className="grid gap-2">
              <a
                href="/demo-business-briefing"
                className="rounded-xl bg-yellow-300 px-4 py-2 text-center text-xs font-black text-slate-950"
              >
                Open Briefing
              </a>

              <a
                href="/demo-analytics"
                className="rounded-xl bg-white/10 px-4 py-2 text-center text-xs font-black text-white ring-1 ring-white/15"
              >
                Intent Analytics
              </a>
            </div>
          </div>
        </section>

'@

if (-not $text.Contains("Quick boardroom view before numbers")) {
  $text = $text.Replace($statsMarker, $briefingBlock + $statsMarker)
}

# Replace lower Admin Map + Intent Pulse section with flowchart + compressed intent pulse.
$oldStart = '<section className="grid gap-3 lg:grid-cols-[1.1fr_0.9fr]">'
$oldEnd = '      </section>' + "`r`n" + '    </main>' + "`r`n" + '  );'

$startIndex = $text.IndexOf($oldStart)
$endIndex = $text.LastIndexOf($oldEnd)

if ($startIndex -lt 0 -or $endIndex -lt 0) {
  throw "Could not find Admin Map / Intent Pulse section. Patch stopped safely."
}

$newLowerSection = @'
        <section className="grid gap-3 lg:grid-cols-[1.25fr_0.75fr]">
          <div className="rounded-[1.5rem] border border-white/10 bg-[#241044] p-4">
            <p className="text-[10px] font-black uppercase tracking-[0.24em] text-emerald-300">
              Office Map
            </p>

            <h2 className="mt-1 text-lg font-black md:text-xl">
              Admin flowchart
            </h2>

            <p className="mt-1 text-xs font-semibold leading-5 text-purple-100/65 md:text-sm">
              A simple room-to-room backend map: enter the control room, choose the desk,
              act on data, then return to briefing or analytics.
            </p>

            <div className="mt-4 grid gap-2 md:grid-cols-4">
              {[
                ["HOME", "Control Room", "Start here"],
                ["SITE", "Listing Desk", "Inventory"],
                ["LEAD", "Lead Desk", "Demand"],
                ["SCAN", "Analytics", "Intent"],
              ].map(([icon, title, body], index) => (
                <div key={title} className="relative rounded-xl bg-[#120725]/85 p-3 ring-1 ring-white/10">
                  <div className="flex items-center justify-between gap-2">
                    <span className="inline-flex rounded-md bg-yellow-300 px-2 py-1 text-[10px] font-black tracking-[0.14em] text-slate-950">
                      {icon}
                    </span>

                    {index < 3 && (
                      <span className="hidden text-xs font-black text-yellow-200/70 md:inline">
                        -&gt;
                      </span>
                    )}
                  </div>

                  <h3 className="mt-3 text-sm font-black text-white">{title}</h3>
                  <p className="mt-1 text-xs font-semibold leading-5 text-purple-100/55">
                    {body}
                  </p>
                </div>
              ))}
            </div>

            <div className="mt-3 grid gap-2 md:grid-cols-4">
              {[
                ["BRIEF", "Briefing", "Explain"],
                ["VAULT", "Data Vault", "Backup"],
                ["POST", "Create Listing", "Supply"],
                ["CHECK", "Readiness", "Deploy"],
              ].map(([icon, title, body], index) => (
                <div key={title} className="relative rounded-xl bg-[#120725]/85 p-3 ring-1 ring-white/10">
                  <div className="flex items-center justify-between gap-2">
                    <span className="inline-flex rounded-md bg-sky-300 px-2 py-1 text-[10px] font-black tracking-[0.14em] text-slate-950">
                      {icon}
                    </span>

                    {index < 3 && (
                      <span className="hidden text-xs font-black text-sky-100/70 md:inline">
                        -&gt;
                      </span>
                    )}
                  </div>

                  <h3 className="mt-3 text-sm font-black text-white">{title}</h3>
                  <p className="mt-1 text-xs font-semibold leading-5 text-purple-100/55">
                    {body}
                  </p>
                </div>
              ))}
            </div>
          </div>

          <div className="rounded-[1.5rem] border border-orange-300/20 bg-orange-950/35 p-3">
            <p className="text-[10px] font-black uppercase tracking-[0.24em] text-yellow-200">
              Intent Pulse
            </p>

            <h2 className="mt-1 text-lg font-black capitalize text-yellow-100">
              {summary.topIntent.replaceAll("_", " ")}
            </h2>

            <p className="mt-1 text-xs font-semibold leading-5 text-yellow-100/70">
              Early intent signal from the demo event log. This stays compact and points the
              admin toward deeper analytics when needed.
            </p>

            <div className="mt-3 grid gap-2">
              <a
                href="/demo-analytics"
                className="rounded-xl bg-yellow-300 px-3 py-2 text-center text-xs font-black text-slate-950"
              >
                Analytics
              </a>

              <a
                href="/demo-business-briefing"
                className="rounded-xl bg-white/10 px-3 py-2 text-center text-xs font-black text-white ring-1 ring-white/15"
              >
                Briefing
              </a>
            </div>
          </div>
        </section>
'@

$text = $text.Substring(0, $startIndex) + $newLowerSection + $text.Substring($endIndex)

Set-Content -Path $file -Value $text -Encoding UTF8

Write-Host "Patched Admin Home v3:"
Write-Host "- Deep purple background"
Write-Host "- Briefing section above stats"
Write-Host "- Office map flowchart"
Write-Host "- Compressed intent pulse"
Write-Host "Backup created:"
Write-Host $backup
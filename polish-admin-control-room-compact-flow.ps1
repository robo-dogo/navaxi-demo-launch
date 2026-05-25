$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\demo-admin-hub\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.compact-flow-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

# 1. Title cleanup
$text = $text.Replace("Admin Home / Control Room", "Admin / Control Room")

# 2. Make top button box compact.
$oldButtonBox = @'
            <div className="rounded-[1.25rem] bg-orange-950/70 p-3 ring-1 ring-orange-300/30">
              <p className="mb-2 text-[10px] font-black uppercase tracking-[0.22em] text-yellow-200">
                Buttons
              </p>

              <div className="grid gap-2">
                <button
                  type="button"
                  onClick={loadHubData}
                  className="rounded-xl bg-yellow-300 px-3 py-2 text-xs font-black text-slate-950"
                >
                  Refresh
                </button>

                <a
                  href="/demo-fullscreen"
                  className="rounded-xl bg-white px-3 py-2 text-center text-xs font-black text-slate-950"
                >
                  Fullscreen
                </a>

                <a
                  href="/demo-readiness"
                  className="rounded-xl bg-white/10 px-3 py-2 text-center text-xs font-black text-white ring-1 ring-white/15"
                >
                  Readiness
                </a>
              </div>
            </div>
'@

$newButtonBox = @'
            <div className="rounded-[1.25rem] bg-orange-950/70 p-2 ring-1 ring-orange-300/30">
              <p className="mb-1 text-[9px] font-black uppercase tracking-[0.18em] text-yellow-200">
                Actions
              </p>

              <div className="grid grid-cols-3 gap-1.5">
                <button
                  type="button"
                  onClick={loadHubData}
                  className="min-h-10 rounded-lg bg-yellow-300 px-2 py-2 text-[10px] font-black text-slate-950"
                >
                  Refresh
                </button>

                <a
                  href="/demo-fullscreen"
                  className="grid min-h-10 place-items-center rounded-lg bg-white px-2 py-2 text-center text-[10px] font-black text-slate-950"
                >
                  Full
                </a>

                <a
                  href="/demo-readiness"
                  className="grid min-h-10 place-items-center rounded-lg bg-white/10 px-2 py-2 text-center text-[10px] font-black text-white ring-1 ring-white/15"
                >
                  Check
                </a>
              </div>
            </div>
'@

if ($text.Contains($oldButtonBox)) {
  $text = $text.Replace($oldButtonBox, $newButtonBox)
} else {
  Write-Host "Top button box exact block not found. Title and flow section will still patch."
}

# 3. Replace bulky lower flowchart + intent section with compact pathway.
$oldStart = '<section className="grid gap-3 lg:grid-cols-[1.25fr_0.75fr]">'
$oldEnd = '      </section>' + "`r`n" + '    </main>' + "`r`n" + '  );'

$startIndex = $text.IndexOf($oldStart)
$endIndex = $text.LastIndexOf($oldEnd)

if ($startIndex -lt 0 -or $endIndex -lt 0) {
  throw "Could not find lower Office Map / Intent Pulse section. Patch stopped safely."
}

$newLowerSection = @'
        <section className="grid gap-3 lg:grid-cols-[1.3fr_0.7fr]">
          <div className="rounded-[1.25rem] border border-white/10 bg-[#241044] p-3">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div>
                <p className="text-[9px] font-black uppercase tracking-[0.22em] text-emerald-300">
                  Office Map
                </p>
                <h2 className="text-base font-black md:text-lg">Compact admin pathway</h2>
              </div>

              <span className="rounded-full bg-white/10 px-3 py-1 text-[9px] font-black uppercase tracking-[0.14em] text-white/70">
                Tap a room
              </span>
            </div>

            <div className="mt-3 grid grid-cols-2 gap-2 md:grid-cols-4">
              {[
                ["HOME", "Control", "/demo-admin"],
                ["SITE", "Listings", "/demo-admin-listings"],
                ["LEAD", "Leads", "/demo-admin-data-tools"],
                ["SCAN", "Analytics", "/demo-analytics"],
              ].map(([icon, title, href], index) => (
                <div key={title} className="relative">
                  <a
                    href={href}
                    className="grid min-h-12 grid-cols-[2.8rem_1fr] items-center gap-2 rounded-xl bg-[#120725]/85 px-2 py-2 ring-1 ring-white/10 transition hover:bg-[#1b0b36]"
                  >
                    <span className="grid h-8 place-items-center rounded-lg bg-yellow-300 text-[10px] font-black tracking-[0.12em] text-slate-950">
                      {icon}
                    </span>
                    <span className="text-xs font-black text-white">{title}</span>
                  </a>

                  {index < 3 && (
                    <span className="pointer-events-none absolute left-[calc(100%-0.15rem)] top-1/2 z-10 hidden h-[2px] w-3 -translate-y-1/2 bg-yellow-300/70 md:block" />
                  )}
                </div>
              ))}
            </div>

            <div className="mt-2 grid grid-cols-2 gap-2 md:grid-cols-4">
              {[
                ["BRIEF", "Briefing", "/demo-business-briefing"],
                ["VAULT", "Vault", "/demo-vault"],
                ["POST", "Create", "/demo-listing"],
                ["CHECK", "Ready", "/demo-readiness"],
              ].map(([icon, title, href], index) => (
                <div key={title} className="relative">
                  <a
                    href={href}
                    className="grid min-h-12 grid-cols-[2.8rem_1fr] items-center gap-2 rounded-xl bg-[#120725]/85 px-2 py-2 ring-1 ring-white/10 transition hover:bg-[#1b0b36]"
                  >
                    <span className="grid h-8 place-items-center rounded-lg bg-sky-300 text-[10px] font-black tracking-[0.12em] text-slate-950">
                      {icon}
                    </span>
                    <span className="text-xs font-black text-white">{title}</span>
                  </a>

                  {index < 3 && (
                    <span className="pointer-events-none absolute left-[calc(100%-0.15rem)] top-1/2 z-10 hidden h-[2px] w-3 -translate-y-1/2 bg-sky-300/70 md:block" />
                  )}
                </div>
              ))}
            </div>
          </div>

          <div className="rounded-[1.25rem] border border-orange-300/20 bg-orange-950/35 p-3">
            <div className="flex items-start justify-between gap-2">
              <div>
                <p className="text-[9px] font-black uppercase tracking-[0.22em] text-yellow-200">
                  Intent Pulse
                </p>

                <h2 className="mt-1 line-clamp-1 text-base font-black capitalize text-yellow-100">
                  {summary.topIntent.replaceAll("_", " ")}
                </h2>
              </div>

              <a
                href="/demo-analytics"
                className="rounded-lg bg-yellow-300 px-3 py-2 text-[10px] font-black text-slate-950"
              >
                Open
              </a>
            </div>

            <p className="mt-2 line-clamp-3 text-xs font-semibold leading-5 text-yellow-100/70">
              Early intent signal from demo behavior. Open analytics for full detail.
            </p>

            <a
              href="/demo-business-briefing"
              className="mt-2 grid min-h-9 place-items-center rounded-lg bg-white/10 px-3 py-2 text-center text-[10px] font-black text-white ring-1 ring-white/15"
            >
              Briefing
            </a>
          </div>
        </section>
'@

$text = $text.Substring(0, $startIndex) + $newLowerSection + $text.Substring($endIndex)

Set-Content -Path $file -Value $text -Encoding UTF8

Write-Host "Patched compact admin flow section."
Write-Host "Backup created:"
Write-Host $backup
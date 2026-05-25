$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "components\DemoWorkspaceNav.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.admin-mobile-chrome-guard-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

@'
"use client";

import { usePathname } from "next/navigation";
import DemoEventTracker from "@/components/DemoEventTracker";

const demoLinks = [
  { href: "/demo-readiness", label: "Readiness" },
  { href: "/demo-fullscreen", label: "Fullscreen" },
  { href: "/shellpage", label: "Shellpage" },
  { href: "/demo-listing", label: "Create Listing" },
  { href: "/demo-vault", label: "Demo Vault" },
  { href: "/demo-admin", label: "Admin Home" },
  { href: "/demo-admin-listings", label: "Listing Desk" },
  { href: "/demo-admin-data-tools", label: "Data Tools" },
  { href: "/demo-analytics", label: "Analytics" },
  { href: "/demo-business-briefing", label: "Briefing" },
  { href: "/demo-accounts", label: "Accounts" },
];

function isAdminBackendPath(pathname: string) {
  return (
    pathname === "/demo-admin" ||
    pathname === "/demo-admin-listings" ||
    pathname === "/demo-admin-data-tools" ||
    pathname === "/demo-analytics" ||
    pathname === "/demo-business-briefing" ||
    pathname === "/demo-readiness"
  );
}

export default function DemoWorkspaceNav() {
  const pathname = usePathname();
  const adminBackend = isAdminBackendPath(pathname || "");

  if (pathname === "/demo-fullscreen") {
    return <DemoEventTracker mode="fullscreen" />;
  }

  return (
    <>
      <DemoEventTracker />

      {adminBackend && (
        <style>{`
          @media (max-width: 1024px) {
            body header,
            body footer,
            body nav[aria-label*="business" i],
            body nav[aria-label*="navigation" i],
            body [aria-label*="business" i],
            body [data-business-dock],
            body [data-mobile-nav],
            body [class*="business"]:not(.navaxi-demo-nav-safe),
            body [class*="Business"]:not(.navaxi-demo-nav-safe),
            body [class*="bottom-nav"],
            body [class*="BottomNav"],
            body [class*="mobile-nav"],
            body [class*="MobileNav"] {
              display: none !important;
              visibility: hidden !important;
              pointer-events: none !important;
            }

            body > div > nav[class*="fixed"][class*="bottom"]:not(.navaxi-demo-nav-safe),
            body > div > div[class*="fixed"][class*="bottom"]:not(.navaxi-demo-nav-safe),
            body > div > section[class*="fixed"][class*="bottom"]:not(.navaxi-demo-nav-safe),
            body > nav[class*="fixed"][class*="bottom"]:not(.navaxi-demo-nav-safe),
            body > div[class*="fixed"][class*="bottom"]:not(.navaxi-demo-nav-safe),
            body > section[class*="fixed"][class*="bottom"]:not(.navaxi-demo-nav-safe) {
              display: none !important;
              visibility: hidden !important;
              pointer-events: none !important;
            }

            body {
              padding-bottom: 0 !important;
            }
          }
        `}</style>
      )}

      <nav className="navaxi-demo-nav-safe fixed bottom-3 right-3 z-[9998] max-w-[calc(100vw-1.5rem)] print:hidden">
        <details className="group rounded-2xl border border-white/15 bg-slate-950/90 p-2 text-white shadow-2xl backdrop-blur-xl open:w-[min(24rem,calc(100vw-1.5rem))]">
          <summary className="cursor-pointer list-none rounded-xl bg-emerald-300 px-4 py-3 text-center text-xs font-black uppercase tracking-[0.18em] text-slate-950 transition active:scale-[0.98]">
            Demo Nav
          </summary>

          <div className="mt-2 grid gap-2 rounded-xl bg-white/5 p-2">
            <p className="px-2 py-1 text-[10px] font-black uppercase tracking-[0.2em] text-emerald-200">
              Navaxi Demo Workspace
            </p>

            <div className="grid grid-cols-2 gap-2">
              {demoLinks.map((link) => {
                const active = pathname === link.href;

                return (
                  <a
                    key={link.href}
                    href={link.href}
                    className={`rounded-xl px-3 py-2 text-center text-[11px] font-black transition ${
                      active
                        ? "bg-emerald-300 text-slate-950"
                        : "bg-white/10 text-white hover:bg-white/15"
                    }`}
                  >
                    {link.label}
                  </a>
                );
              })}
            </div>

            <p className="px-2 pt-1 text-[10px] font-semibold leading-4 text-white/45">
              Shared listings use central storage. Local fallback stays protected.
            </p>
          </div>
        </details>
      </nav>
    </>
  );
}
'@ | Set-Content -Path $file -Encoding UTF8

Write-Host "Patched admin mobile chrome guard in DemoWorkspaceNav."
Write-Host "Backup created:"
Write-Host $backup
$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\demo-fullscreen\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.fullscreen-standard-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

@'
"use client";

import { useEffect } from "react";
import ShellPage from "../shellpage/page";
import DemoEventTracker from "@/components/DemoEventTracker";

const quickLinks = [
  { href: "/demo-admin", label: "Admin" },
  { href: "/demo-admin-listings", label: "Listings" },
  { href: "/demo-admin-data-tools", label: "Data" },
  { href: "/demo-vault", label: "Vault" },
  { href: "/demo-listing", label: "Create" },
  { href: "/demo-analytics", label: "Scan" },
  { href: "/demo-business-briefing", label: "Brief" },
];

function exitFullscreen() {
  if (typeof window === "undefined") return;

  if (window.history.length > 1) {
    window.history.back();
    return;
  }

  window.location.href = "/shellpage";
}

export default function DemoFullscreenWorkspacePage() {
  useEffect(() => {
    document.body.classList.add("navaxi-demo-fullscreen-active");

    return () => {
      document.body.classList.remove("navaxi-demo-fullscreen-active");
    };
  }, []);

  return (
    <main className="fixed inset-0 z-[9999] h-[100dvh] w-screen overflow-hidden bg-[#090313] text-white">
      <DemoEventTracker mode="fullscreen" />

      <style>{`
        body.navaxi-demo-fullscreen-active {
          overflow: hidden !important;
        }

        body.navaxi-demo-fullscreen-active header,
        body.navaxi-demo-fullscreen-active aside,
        body.navaxi-demo-fullscreen-active footer {
          display: none !important;
        }

        body.navaxi-demo-fullscreen-active .fullscreen-shell-standard nav.fixed.bottom-3.right-3 {
          display: none !important;
        }

        body.navaxi-demo-fullscreen-active .fullscreen-shell-standard [class*="business"],
        body.navaxi-demo-fullscreen-active .fullscreen-shell-standard [class*="Business"] {
          pointer-events: none;
        }

        .fullscreen-shell-standard > div > main {
          min-height: 100dvh !important;
        }
      `}</style>

      <section className="grid h-[100dvh] grid-rows-[auto_1fr] overflow-hidden">
        <div className="z-[10001] border-b border-white/10 bg-[#130827]/95 px-2 py-1.5 shadow-2xl backdrop-blur-xl">
          <div className="flex items-center justify-between gap-2">
            <div className="flex min-w-0 flex-1 items-center gap-1 overflow-x-auto pr-1">
              <span className="shrink-0 rounded-md bg-yellow-300 px-2 py-1 text-[9px] font-black tracking-[0.14em] text-slate-950">
                FULL
              </span>

              {quickLinks.map((link) => (
                <a
                  key={link.href}
                  href={link.href}
                  className="shrink-0 rounded-md bg-white/10 px-2.5 py-1.5 text-[10px] font-black text-white ring-1 ring-white/10"
                >
                  {link.label}
                </a>
              ))}
            </div>

            <button
              type="button"
              onClick={exitFullscreen}
              className="shrink-0 rounded-md bg-red-400 px-2.5 py-1.5 text-[10px] font-black text-white shadow-lg"
            >
              Exit
            </button>
          </div>
        </div>

        <div
          id="navaxi-fullscreen-shell"
          className="fullscreen-shell-standard min-h-0 overflow-hidden bg-[#090313]"
        >
          <ShellPage />
        </div>
      </section>
    </main>
  );
}
'@ | Set-Content -Path $file -Encoding UTF8

Write-Host "Patched /demo-fullscreen standard."
Write-Host "Backup created:"
Write-Host $backup
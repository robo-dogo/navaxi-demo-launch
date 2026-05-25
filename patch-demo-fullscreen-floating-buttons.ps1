$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\demo-fullscreen\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.floating-buttons-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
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

      <div className="pointer-events-none fixed left-2 right-2 top-2 z-[10001] flex items-start justify-between gap-2">
        <div className="pointer-events-auto flex max-w-[calc(100vw-4.5rem)] items-center gap-1 overflow-x-auto rounded-xl border border-white/10 bg-[#090313]/45 p-1 shadow-2xl backdrop-blur-md">
          <span className="shrink-0 rounded-md bg-yellow-300 px-2 py-1 text-[9px] font-black tracking-[0.14em] text-slate-950">
            FULL
          </span>

          {quickLinks.map((link) => (
            <a
              key={link.href}
              href={link.href}
              className="shrink-0 rounded-md bg-white/12 px-2.5 py-1.5 text-[10px] font-black text-white ring-1 ring-white/10"
            >
              {link.label}
            </a>
          ))}
        </div>

        <button
          type="button"
          onClick={exitFullscreen}
          className="pointer-events-auto shrink-0 rounded-lg bg-red-400/90 px-3 py-2 text-[10px] font-black text-white shadow-lg ring-1 ring-white/15 backdrop-blur-md"
        >
          Exit
        </button>
      </div>

      <div
        id="navaxi-fullscreen-shell"
        className="fullscreen-shell-standard h-[100dvh] w-screen overflow-hidden bg-[#090313]"
      >
        <ShellPage />
      </div>
    </main>
  );
}
'@ | Set-Content -Path $file -Encoding UTF8

Write-Host "Patched /demo-fullscreen with floating quick links."
Write-Host "Removed full-width top strip."
Write-Host "Backup created:"
Write-Host $backup
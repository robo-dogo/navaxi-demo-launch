$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\demo-fullscreen\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.fullscreen-viewer-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

@'
"use client";

import { useEffect, useRef, useState } from "react";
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
  const [activeSrc, setActiveSrc] = useState("/demo-admin");
  const [activeLabel, setActiveLabel] = useState("Admin");
  const frameRef = useRef<HTMLIFrameElement | null>(null);

  useEffect(() => {
    document.body.classList.add("navaxi-demo-fullscreen-active");

    return () => {
      document.body.classList.remove("navaxi-demo-fullscreen-active");
    };
  }, []);

  function openInsideFullscreen(href: string, label: string) {
    setActiveSrc(href);
    setActiveLabel(label);
  }

  function prepareFrame() {
    const frame = frameRef.current;

    if (!frame?.contentDocument) return;

    const doc = frame.contentDocument;
    const existing = doc.getElementById("navaxi-fullscreen-frame-style");

    if (existing) return;

    const style = doc.createElement("style");
    style.id = "navaxi-fullscreen-frame-style";
    style.innerHTML = `
      html,
      body {
        min-height: 100%;
        background: #160b2e !important;
      }

      header,
      footer,
      nav.fixed.bottom-3.right-3 {
        display: none !important;
      }

      body {
        overflow-x: hidden !important;
      }
    `;

    doc.head.appendChild(style);
  }

  return (
    <main className="fixed inset-0 z-[9999] h-[100dvh] w-screen overflow-hidden bg-[#090313] text-white">
      <DemoEventTracker mode="fullscreen" />

      <style>{`
        body.navaxi-demo-fullscreen-active {
          overflow: hidden !important;
        }
      `}</style>

      <div className="pointer-events-none fixed left-2 right-2 top-2 z-[10001] flex items-start justify-between gap-2">
        <div className="pointer-events-auto flex max-w-[calc(100vw-6.5rem)] items-center gap-1 overflow-x-auto rounded-xl border border-white/10 bg-[#090313]/40 p-1 shadow-2xl backdrop-blur-md">
          <span className="shrink-0 rounded-md bg-yellow-300 px-2 py-1 text-[9px] font-black tracking-[0.14em] text-slate-950">
            FULL
          </span>

          {quickLinks.map((link) => (
            <button
              key={link.href}
              type="button"
              onClick={() => openInsideFullscreen(link.href, link.label)}
              className={`shrink-0 rounded-md px-2.5 py-1.5 text-[10px] font-black ring-1 ring-white/10 ${
                activeSrc === link.href
                  ? "bg-yellow-300 text-slate-950"
                  : "bg-white/12 text-white"
              }`}
            >
              {link.label}
            </button>
          ))}

          <button
            type="button"
            onClick={() => openInsideFullscreen("/shellpage", "View")}
            className="shrink-0 rounded-md bg-sky-300 px-2.5 py-1.5 text-[10px] font-black text-slate-950 ring-1 ring-white/10"
          >
            View
          </button>

          <button
            type="button"
            onClick={() => openInsideFullscreen("/shellpage", "Bot")}
            className="grid h-8 w-8 shrink-0 place-items-center rounded-full bg-emerald-300 text-[10px] font-black text-slate-950 ring-1 ring-white/10"
            aria-label="Open bot shell"
          >
            Bot
          </button>
        </div>

        <button
          type="button"
          onClick={exitFullscreen}
          className="pointer-events-auto shrink-0 rounded-lg bg-red-400/90 px-3 py-2 text-[10px] font-black text-white shadow-lg ring-1 ring-white/15 backdrop-blur-md"
        >
          Exit
        </button>
      </div>

      <div className="h-[100dvh] w-screen overflow-hidden bg-[#160b2e]">
        <iframe
          ref={frameRef}
          src={activeSrc}
          title={`Navaxi fullscreen ${activeLabel}`}
          onLoad={prepareFrame}
          className="h-[100dvh] w-screen border-0 bg-[#160b2e]"
        />
      </div>
    </main>
  );
}
'@ | Set-Content -Path $file -Encoding UTF8

Write-Host "Rewrote /demo-fullscreen as fullscreen page viewer."
Write-Host "Backup created:"
Write-Host $backup
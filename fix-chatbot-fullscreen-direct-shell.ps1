$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\demo-fullscreen\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.direct-shell-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

@'
"use client";

import { useEffect, useRef, useState } from "react";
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
  { href: "/shellpage", label: "View" },
  { href: "/shellpage", label: "Bot" },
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
  const [isMenuOpen, setIsMenuOpen] = useState(false);
  const frameRef = useRef<HTMLIFrameElement | null>(null);

  const isBotMode = activeLabel === "Bot";

  useEffect(() => {
    document.body.classList.add("navaxi-demo-fullscreen-active");

    return () => {
      document.body.classList.remove("navaxi-demo-fullscreen-active");
    };
  }, []);

  function openInsideFullscreen(href: string, label: string) {
    setActiveSrc(href);
    setActiveLabel(label);
    setIsMenuOpen(false);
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
        min-height: 100% !important;
        background: #160b2e !important;
        overflow-x: hidden !important;
      }

      header,
      footer,
      body > header,
      body > footer,
      nav.fixed.bottom-3.right-3,
      nav[class*="fixed"][class*="bottom"],
      aside[class*="fixed"][class*="bottom"],
      div[class*="fixed"][class*="bottom"],
      section[class*="fixed"][class*="bottom"],
      button[class*="fixed"][class*="bottom"],
      a[class*="fixed"][class*="bottom"],
      [class*="business"],
      [class*="Business"],
      [class*="demo-nav"],
      [class*="DemoNav"],
      [aria-label*="business" i],
      [aria-label*="navigation" i],
      [aria-label*="bottom" i] {
        display: none !important;
        visibility: hidden !important;
        pointer-events: none !important;
      }

      main {
        min-height: 100dvh !important;
      }

      body {
        padding-bottom: 0 !important;
        margin-bottom: 0 !important;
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

        body.navaxi-demo-fullscreen-active header,
        body.navaxi-demo-fullscreen-active footer {
          display: none !important;
        }

        body.navaxi-demo-fullscreen-active .navaxi-bot-shell-direct nav.fixed.bottom-3.right-3,
        body.navaxi-demo-fullscreen-active .navaxi-bot-shell-direct [class*="business"],
        body.navaxi-demo-fullscreen-active .navaxi-bot-shell-direct [class*="Business"] {
          display: none !important;
          visibility: hidden !important;
          pointer-events: none !important;
        }

        .navaxi-bot-illumination {
          background:
            radial-gradient(circle at top left, rgba(56, 189, 248, 0.9), transparent 28%),
            radial-gradient(circle at top right, rgba(168, 85, 247, 0.85), transparent 28%),
            radial-gradient(circle at bottom left, rgba(99, 102, 241, 0.8), transparent 30%),
            radial-gradient(circle at bottom right, rgba(217, 70, 239, 0.75), transparent 30%),
            linear-gradient(135deg, rgba(56, 189, 248, 0.9), rgba(168, 85, 247, 0.9));
          box-shadow:
            inset 0 0 0 1px rgba(255, 255, 255, 0.18),
            0 0 26px rgba(56, 189, 248, 0.35),
            0 0 42px rgba(168, 85, 247, 0.28);
        }
      `}</style>

      <div className="pointer-events-none fixed left-2 right-2 top-2 z-[10001] flex items-start justify-between gap-2">
        <div className="pointer-events-auto flex items-start gap-2">
          <button
            type="button"
            onClick={() => setIsMenuOpen((current) => !current)}
            className="rounded-lg bg-yellow-300/95 px-3 py-2 text-[10px] font-black text-slate-950 shadow-lg ring-1 ring-white/15 backdrop-blur-md"
          >
            Menu
          </button>

          {!isMenuOpen && (
            <span className="rounded-lg bg-[#090313]/35 px-3 py-2 text-[10px] font-black text-white/80 ring-1 ring-white/10 backdrop-blur-md">
              {activeLabel}
            </span>
          )}
        </div>

        <button
          type="button"
          onClick={exitFullscreen}
          className="pointer-events-auto shrink-0 rounded-lg bg-red-400/90 px-3 py-2 text-[10px] font-black text-white shadow-lg ring-1 ring-white/15 backdrop-blur-md"
        >
          Exit
        </button>
      </div>

      {isMenuOpen && (
        <div className="fixed left-2 top-12 z-[10002] w-[min(22rem,calc(100vw-1rem))] rounded-2xl border border-white/10 bg-[#090313]/80 p-2 shadow-2xl backdrop-blur-xl">
          <p className="px-2 py-1 text-[9px] font-black uppercase tracking-[0.22em] text-yellow-200">
            Fullscreen Portal
          </p>

          <div className="mt-1 grid grid-cols-4 gap-1.5">
            {quickLinks.map((link) => (
              <button
                key={`${link.label}-${link.href}`}
                type="button"
                onClick={() => openInsideFullscreen(link.href, link.label)}
                className={`min-h-10 rounded-lg px-2 py-2 text-[10px] font-black ring-1 ring-white/10 ${
                  activeSrc === link.href && activeLabel === link.label
                    ? "bg-yellow-300 text-slate-950"
                    : "bg-white/10 text-white"
                }`}
              >
                {link.label}
              </button>
            ))}
          </div>
        </div>
      )}

      <div
        className={`h-[100dvh] w-screen overflow-hidden ${
          isBotMode ? "navaxi-bot-illumination p-[3px]" : "bg-[#160b2e]"
        }`}
      >
        <div
          className={`h-full w-full bg-[#160b2e] ${
            isBotMode ? "overflow-y-auto overflow-x-hidden rounded-[1.1rem] ring-1 ring-white/20" : "overflow-hidden"
          }`}
        >
          {isBotMode ? (
            <div className="navaxi-bot-shell-direct min-h-[100dvh] w-full">
              <ShellPage />
            </div>
          ) : (
            <iframe
              ref={frameRef}
              src={activeSrc}
              title={`Navaxi fullscreen ${activeLabel}`}
              onLoad={prepareFrame}
              className="h-full w-full border-0 bg-[#160b2e]"
            />
          )}
        </div>
      </div>
    </main>
  );
}
'@ | Set-Content -Path $file -Encoding UTF8

Write-Host "Patched Bot mode to render ShellPage directly instead of iframe."
Write-Host "Backup created:"
Write-Host $backup
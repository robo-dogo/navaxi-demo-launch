$ErrorActionPreference = "Stop"

$root = Get-Location
$pageDir = Join-Path $root "app\demo-data-tools"
$pageFile = Join-Path $pageDir "page.tsx"

New-Item -ItemType Directory -Force -Path $pageDir | Out-Null

@'
"use client";

import { useEffect, useMemo, useState } from "react";

type StorageSnapshot = {
  exportedAt: string;
  app: "Navaxi AI Demo Data Tools";
  version: 1;
  origin: string;
  storage: Record<string, string>;
};

type StorageRow = {
  key: string;
  size: number;
  preview: string;
  detectedCount: number | null;
};

const IMPORTANT_KEY_HINTS = [
  "demo",
  "vault",
  "listing",
  "lead",
  "admin",
  "activity",
  "navaxi",
  "stayfinder",
];

const ACTIVITY_LOG_KEY = "navaxi-demo-activity-log";

function isImportantStorageKey(key: string) {
  const lower = key.toLowerCase();
  return IMPORTANT_KEY_HINTS.some((hint) => lower.includes(hint));
}

function tryCountItems(raw: string): number | null {
  try {
    const parsed = JSON.parse(raw);

    if (Array.isArray(parsed)) return parsed.length;

    if (parsed && typeof parsed === "object") {
      if (Array.isArray(parsed.items)) return parsed.items.length;
      if (Array.isArray(parsed.listings)) return parsed.listings.length;
      if (Array.isArray(parsed.leads)) return parsed.leads.length;
      if (Array.isArray(parsed.activity)) return parsed.activity.length;

      return Object.keys(parsed).length;
    }

    return null;
  } catch {
    return null;
  }
}

function readImportantStorage(): Record<string, string> {
  const output: Record<string, string> = {};

  if (typeof window === "undefined") return output;

  for (let i = 0; i < window.localStorage.length; i += 1) {
    const key = window.localStorage.key(i);
    if (!key) continue;

    if (isImportantStorageKey(key)) {
      const value = window.localStorage.getItem(key);
      if (value !== null) output[key] = value;
    }
  }

  return output;
}

function addActivityLog(action: string, meta: Record<string, unknown> = {}) {
  if (typeof window === "undefined") return;

  const entry = {
    id: crypto.randomUUID(),
    action,
    meta,
    createdAt: new Date().toISOString(),
  };

  try {
    const currentRaw = window.localStorage.getItem(ACTIVITY_LOG_KEY);
    const current = currentRaw ? JSON.parse(currentRaw) : [];
    const safeCurrent = Array.isArray(current) ? current : [];

    window.localStorage.setItem(
      ACTIVITY_LOG_KEY,
      JSON.stringify([entry, ...safeCurrent].slice(0, 200), null, 2)
    );
  } catch {
    window.localStorage.setItem(ACTIVITY_LOG_KEY, JSON.stringify([entry], null, 2));
  }
}

export default function DemoDataToolsPage() {
  const [rows, setRows] = useState<StorageRow[]>([]);
  const [backupText, setBackupText] = useState("");
  const [importText, setImportText] = useState("");
  const [status, setStatus] = useState("");

  function refreshRows() {
    const storage = readImportantStorage();

    const nextRows = Object.entries(storage)
      .map(([key, value]) => ({
        key,
        size: value.length,
        preview: value.slice(0, 120),
        detectedCount: tryCountItems(value),
      }))
      .sort((a, b) => a.key.localeCompare(b.key));

    setRows(nextRows);
  }

  useEffect(() => {
    refreshRows();
    addActivityLog("demo_data_tools_opened");
  }, []);

  const totalSize = useMemo(() => {
    return rows.reduce((sum, row) => sum + row.size, 0);
  }, [rows]);

  function buildSnapshot(): StorageSnapshot {
    return {
      exportedAt: new Date().toISOString(),
      app: "Navaxi AI Demo Data Tools",
      version: 1,
      origin: window.location.origin,
      storage: readImportantStorage(),
    };
  }

  function handleGenerateBackup() {
    const snapshot = buildSnapshot();
    const text = JSON.stringify(snapshot, null, 2);

    setBackupText(text);
    setStatus("Backup generated. You can copy it or download it.");

    addActivityLog("demo_backup_generated", {
      keyCount: Object.keys(snapshot.storage).length,
    });

    refreshRows();
  }

  async function handleCopyBackup() {
    const text = backupText || JSON.stringify(buildSnapshot(), null, 2);

    await navigator.clipboard.writeText(text);

    setBackupText(text);
    setStatus("Backup copied to clipboard.");

    addActivityLog("demo_backup_copied");
    refreshRows();
  }

  function handleDownloadBackup() {
    const snapshot = buildSnapshot();
    const text = JSON.stringify(snapshot, null, 2);
    const blob = new Blob([text], { type: "application/json" });
    const url = URL.createObjectURL(blob);

    const stamp = new Date().toISOString().replace(/[:.]/g, "-");
    const a = document.createElement("a");

    a.href = url;
    a.download = `navaxi-demo-backup-${stamp}.json`;
    a.click();

    URL.revokeObjectURL(url);

    setBackupText(text);
    setStatus("Backup file downloaded.");

    addActivityLog("demo_backup_downloaded", {
      keyCount: Object.keys(snapshot.storage).length,
    });

    refreshRows();
  }

  function handleRestoreBackup() {
    try {
      const parsed = JSON.parse(importText) as StorageSnapshot;

      if (!parsed || typeof parsed !== "object" || !parsed.storage) {
        setStatus("Import failed: backup file does not contain a storage object.");
        return;
      }

      const entries = Object.entries(parsed.storage);

      for (const [key, value] of entries) {
        if (typeof key === "string" && typeof value === "string") {
          window.localStorage.setItem(key, value);
        }
      }

      addActivityLog("demo_backup_restored", {
        restoredKeyCount: entries.length,
        importedAt: parsed.exportedAt || "unknown",
      });

      setStatus(`Backup restored. Restored ${entries.length} storage keys.`);
      setImportText("");
      refreshRows();
    } catch {
      setStatus("Import failed: invalid JSON.");
    }
  }

  return (
    <main className="min-h-screen bg-slate-950 px-4 py-6 text-slate-100">
      <section className="mx-auto max-w-6xl space-y-6">
        <div className="rounded-3xl border border-emerald-400/20 bg-slate-900/80 p-5 shadow-2xl">
          <p className="text-xs font-semibold uppercase tracking-[0.3em] text-emerald-300">
            Navaxi AI Demo
          </p>

          <h1 className="mt-2 text-3xl font-black tracking-tight">
            Demo Data Tools
          </h1>

          <p className="mt-3 max-w-3xl text-sm leading-6 text-slate-300">
            Use this page to preserve demo listings, demo vault data, admin-visible
            entries, leads, and activity logs stored in this browser. This is a
            safe bridge before the real backend database is added.
          </p>

          <div className="mt-5 grid gap-3 sm:grid-cols-3">
            <div className="rounded-2xl border border-white/10 bg-white/5 p-4">
              <p className="text-xs text-slate-400">Detected keys</p>
              <p className="mt-1 text-2xl font-bold">{rows.length}</p>
            </div>

            <div className="rounded-2xl border border-white/10 bg-white/5 p-4">
              <p className="text-xs text-slate-400">Approx backup size</p>
              <p className="mt-1 text-2xl font-bold">{totalSize} chars</p>
            </div>

            <div className="rounded-2xl border border-white/10 bg-white/5 p-4">
              <p className="text-xs text-slate-400">Storage type</p>
              <p className="mt-1 text-2xl font-bold">Browser localStorage</p>
            </div>
          </div>
        </div>

        <div className="grid gap-6 lg:grid-cols-[1.1fr_0.9fr]">
          <section className="rounded-3xl border border-white/10 bg-slate-900 p-5">
            <h2 className="text-xl font-bold">Detected demo data</h2>

            <div className="mt-4 overflow-hidden rounded-2xl border border-white/10">
              <div className="grid grid-cols-[1.4fr_0.5fr_0.5fr] bg-white/5 px-4 py-3 text-xs font-bold uppercase tracking-wide text-slate-400">
                <span>Key</span>
                <span>Count</span>
                <span>Size</span>
              </div>

              {rows.length === 0 ? (
                <div className="px-4 py-8 text-sm text-slate-400">
                  No demo-related localStorage keys detected yet.
                </div>
              ) : (
                rows.map((row) => (
                  <div
                    key={row.key}
                    className="border-t border-white/10 px-4 py-3 text-sm"
                  >
                    <div className="grid gap-2 sm:grid-cols-[1.4fr_0.5fr_0.5fr]">
                      <div>
                        <p className="font-semibold text-emerald-200">{row.key}</p>
                        <p className="mt-1 break-all text-xs text-slate-500">
                          {row.preview}
                          {row.preview.length >= 120 ? "..." : ""}
                        </p>
                      </div>

                      <p className="text-slate-300">
                        {row.detectedCount === null ? "-" : row.detectedCount}
                      </p>

                      <p className="text-slate-300">{row.size}</p>
                    </div>
                  </div>
                ))
              )}
            </div>
          </section>

          <section className="space-y-6">
            <div className="rounded-3xl border border-white/10 bg-slate-900 p-5">
              <h2 className="text-xl font-bold">Backup</h2>

              <div className="mt-4 grid gap-3">
                <button
                  onClick={handleGenerateBackup}
                  className="rounded-2xl bg-emerald-400 px-4 py-3 text-sm font-black text-slate-950 hover:bg-emerald-300"
                >
                  Generate Backup
                </button>

                <button
                  onClick={handleCopyBackup}
                  className="rounded-2xl border border-emerald-300/40 px-4 py-3 text-sm font-bold text-emerald-200 hover:bg-emerald-300/10"
                >
                  Copy Backup JSON
                </button>

                <button
                  onClick={handleDownloadBackup}
                  className="rounded-2xl border border-white/15 px-4 py-3 text-sm font-bold text-slate-200 hover:bg-white/10"
                >
                  Download Backup File
                </button>

                <button
                  onClick={refreshRows}
                  className="rounded-2xl border border-white/15 px-4 py-3 text-sm font-bold text-slate-300 hover:bg-white/10"
                >
                  Refresh Detected Data
                </button>
              </div>

              {backupText ? (
                <textarea
                  value={backupText}
                  onChange={(event) => setBackupText(event.target.value)}
                  className="mt-4 h-40 w-full rounded-2xl border border-white/10 bg-slate-950 p-3 text-xs text-slate-200 outline-none"
                />
              ) : null}
            </div>

            <div className="rounded-3xl border border-amber-300/20 bg-slate-900 p-5">
              <h2 className="text-xl font-bold">Restore / Import</h2>

              <p className="mt-2 text-sm leading-6 text-slate-400">
                Paste a backup JSON here and restore it into this browser. This
                overwrites matching localStorage keys from the backup.
              </p>

              <textarea
                value={importText}
                onChange={(event) => setImportText(event.target.value)}
                placeholder="Paste backup JSON here..."
                className="mt-4 h-40 w-full rounded-2xl border border-white/10 bg-slate-950 p-3 text-xs text-slate-200 outline-none placeholder:text-slate-600"
              />

              <button
                onClick={handleRestoreBackup}
                className="mt-3 rounded-2xl bg-amber-300 px-4 py-3 text-sm font-black text-slate-950 hover:bg-amber-200"
              >
                Restore Backup
              </button>
            </div>
          </section>
        </div>

        {status ? (
          <div className="rounded-2xl border border-emerald-300/30 bg-emerald-300/10 px-4 py-3 text-sm font-semibold text-emerald-100">
            {status}
          </div>
        ) : null}

        <div className="rounded-3xl border border-white/10 bg-slate-900/70 p-5 text-sm leading-6 text-slate-400">
          <p className="font-bold text-slate-200">Testing protocol</p>
          <p className="mt-2">
            Create one listing, save it, open this page, download a backup, then
            open the backup JSON and confirm it contains demo, vault, listing, or
            admin data. Do not clear browser data until backup/export has been verified.
          </p>
        </div>
      </section>
    </main>
  );
}
'@ | Set-Content -Path $pageFile -Encoding UTF8

Write-Host "Created app\demo-data-tools\page.tsx"
Write-Host "Open: http://localhost:3000/demo-data-tools"
$ErrorActionPreference = "Stop"

$root = Get-Location

$componentDir = Join-Path $root "components"
$componentFile = Join-Path $componentDir "DemoWorkspaceNav.tsx"

New-Item -ItemType Directory -Force -Path $componentDir | Out-Null

@'
"use client";

import { usePathname } from "next/navigation";

const demoLinks = [
  { href: "/demo-fullscreen", label: "Fullscreen" },
  { href: "/shellpage", label: "Shellpage" },
  { href: "/demo-listing", label: "Create Listing" },
  { href: "/demo-vault", label: "Demo Vault" },
  { href: "/demo-admin", label: "Demo Admin" },
  { href: "/demo-admin-data-tools", label: "Data Tools" },
  { href: "/demo-accounts", label: "Accounts" },
];

export default function DemoWorkspaceNav() {
  const pathname = usePathname();

  if (pathname === "/demo-fullscreen") {
    return null;
  }

  return (
    <nav className="fixed bottom-3 right-3 z-[9998] max-w-[calc(100vw-1.5rem)] print:hidden">
      <details className="group rounded-2xl border border-white/15 bg-slate-950/90 p-2 text-white shadow-2xl backdrop-blur-xl open:w-[min(22rem,calc(100vw-1.5rem))]">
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
  );
}
'@ | Set-Content -Path $componentFile -Encoding UTF8

function Mount-DemoNav {
  param(
    [string]$RelativePath
  )

  $file = Join-Path $root $RelativePath

  if (-not (Test-Path $file)) {
    Write-Host "Skipping missing file: $RelativePath"
    return
  }

  $text = Get-Content $file -Raw
  $changed = $false

  if ($text -notlike '*@/components/DemoWorkspaceNav*') {
    if ($text -like '*"use client";*') {
      $text = $text.Replace(
        '"use client";',
        '"use client";' + "`r`n`r`n" + 'import DemoWorkspaceNav from "@/components/DemoWorkspaceNav";'
      )
      $changed = $true
    } else {
      Write-Host "No use client directive found in $RelativePath. Import skipped."
    }
  }

  if ($text -notlike '*<DemoWorkspaceNav />*') {
    $pattern = '(<main\b[^>]*>)'

    if ([regex]::IsMatch($text, $pattern)) {
      $text = [regex]::Replace(
        $text,
        $pattern,
        ('$1' + "`r`n      <DemoWorkspaceNav />"),
        1
      )
      $changed = $true
    } else {
      Write-Host "No <main> tag found in $RelativePath. Mount skipped."
    }
  }

  if ($changed) {
    $backup = "$file.demo-nav-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
    Copy-Item $file $backup
    Set-Content -Path $file -Value $text -Encoding UTF8
    Write-Host "Mounted DemoWorkspaceNav in $RelativePath"
    Write-Host "Backup: $backup"
  } else {
    Write-Host "No changes needed for $RelativePath"
  }
}

$pages = @(
  "app\demo-listing\page.tsx",
  "app\demo-vault\page.tsx",
  "app\demo-admin\page.tsx",
  "app\demo-admin-data-tools\page.tsx",
  "app\demo-accounts\page.tsx",
  "app\shellpage\page.tsx"
)

foreach ($page in $pages) {
  Mount-DemoNav -RelativePath $page
}

$fullscreenFile = Join-Path $root "app\demo-fullscreen\page.tsx"

if (Test-Path $fullscreenFile) {
  $text = Get-Content $fullscreenFile -Raw

  if ($text -notlike '*href="/demo-vault"*') {
    $anchor = @'
        <a
          href="/demo-admin-data-tools"
          className="rounded-full bg-amber-300 px-3 py-2 text-[11px] font-black text-slate-950"
        >
          Data Tools
        </a>
'@

    $vaultLink = @'

        <a
          href="/demo-vault"
          className="rounded-full bg-white/10 px-3 py-2 text-[11px] font-black text-white ring-1 ring-white/15"
        >
          Vault
        </a>
'@

    if ($text -like "*Data Tools*") {
      $backup = "$fullscreenFile.vault-link-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
      Copy-Item $fullscreenFile $backup
      $text = $text.Replace($anchor, $anchor + $vaultLink)
      Set-Content -Path $fullscreenFile -Value $text -Encoding UTF8
      Write-Host "Added Vault link to demo-fullscreen"
      Write-Host "Backup: $backup"
    } else {
      Write-Host "Could not find Data Tools link in demo-fullscreen. Vault link not inserted."
    }
  } else {
    Write-Host "demo-fullscreen already has Vault link."
  }
}

Write-Host ""
Write-Host "Demo workspace wiring patch complete."
Write-Host "Test pages:"
Write-Host "/demo-listing"
Write-Host "/demo-vault"
Write-Host "/demo-admin"
Write-Host "/demo-admin-data-tools"
Write-Host "/demo-accounts"
Write-Host "/shellpage"
Write-Host "/demo-fullscreen"
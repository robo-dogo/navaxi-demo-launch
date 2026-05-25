$ErrorActionPreference = "Stop"

$root = Get-Location

$pageDir = Join-Path $root "app\demo-fullscreen"
$pageFile = Join-Path $pageDir "page.tsx"

New-Item -ItemType Directory -Force -Path $pageDir | Out-Null

@'
"use client";

import ShellPage from "../shellpage/page";

export default function DemoFullscreenWorkspacePage() {
  return (
    <main className="fixed inset-0 z-[9999] h-screen w-screen overflow-hidden bg-slate-950 text-white">
      <div className="absolute left-3 top-3 z-[10000] flex flex-wrap items-center gap-2 rounded-full border border-white/10 bg-slate-950/75 px-3 py-2 shadow-2xl backdrop-blur-xl">
        <a
          href="/demo-admin"
          className="rounded-full bg-white px-3 py-2 text-[11px] font-black text-slate-950"
        >
          Admin
        </a>

        <a
          href="/demo-admin-data-tools"
          className="rounded-full bg-amber-300 px-3 py-2 text-[11px] font-black text-slate-950"
        >
          Data Tools
        </a>

        <a
          href="/demo-listing"
          className="rounded-full bg-emerald-300 px-3 py-2 text-[11px] font-black text-slate-950"
        >
          Create Listing
        </a>

        <a
          href="/shellpage"
          className="rounded-full bg-white/10 px-3 py-2 text-[11px] font-black text-white ring-1 ring-white/15"
        >
          Exit Fullscreen
        </a>
      </div>

      <div className="h-screen w-screen overflow-hidden">
        <ShellPage />
      </div>
    </main>
  );
}
'@ | Set-Content -Path $pageFile -Encoding UTF8

function Add-Link-AfterText {
  param(
    [string]$FilePath,
    [string]$Needle,
    [string]$LinkBlock,
    [string]$AlreadyNeedle
  )

  if (-not (Test-Path $FilePath)) {
    Write-Host "Skipping missing file: $FilePath"
    return
  }

  $text = Get-Content $FilePath -Raw

  if ($text -like "*$AlreadyNeedle*") {
    Write-Host "Link already exists in $FilePath"
    return
  }

  $index = $text.IndexOf($Needle)

  if ($index -lt 0) {
    Write-Host "Could not find insertion point in $FilePath"
    return
  }

  $insertAt = $index + $Needle.Length
  $text = $text.Insert($insertAt, $LinkBlock)

  $backup = "$FilePath.fullscreen-link-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
  Copy-Item $FilePath $backup

  Set-Content -Path $FilePath -Value $text -Encoding UTF8

  Write-Host "Patched link into: $FilePath"
  Write-Host "Backup: $backup"
}

$fullscreenLinkWhite = @'

            <a
              href="/demo-fullscreen"
              className="rounded-full bg-emerald-300 px-4 py-2 text-xs font-black text-slate-950 shadow-sm"
            >
              Fullscreen Workspace
            </a>
'@

$fullscreenLinkDark = @'

            <a
              href="/demo-fullscreen"
              className="rounded-full bg-emerald-300 px-4 py-2 text-xs font-black text-slate-950 shadow-sm"
            >
              Fullscreen Workspace
            </a>
'@

$demoAdmin = Join-Path $root "app\demo-admin\page.tsx"
$demoVault = Join-Path $root "app\demo-vault\page.tsx"
$demoListing = Join-Path $root "app\demo-listing\page.tsx"
$demoDataTools = Join-Path $root "app\demo-admin-data-tools\page.tsx"

Add-Link-AfterText `
  -FilePath $demoAdmin `
  -Needle @'
            <a
              href="/shellpage"
              className="rounded-full bg-white/10 px-4 py-2 text-xs font-black text-white ring-1 ring-white/15"
            >
              Open Shellpage
            </a>
'@ `
  -LinkBlock $fullscreenLinkWhite `
  -AlreadyNeedle 'href="/demo-fullscreen"'

Add-Link-AfterText `
  -FilePath $demoVault `
  -Needle @'
            <a
              href="/demo-admin"
              className="rounded-full bg-yellow-300 px-4 py-2 text-xs font-black text-slate-950 shadow-sm"
            >
              Open Admin Preview
            </a>
'@ `
  -LinkBlock $fullscreenLinkDark `
  -AlreadyNeedle 'href="/demo-fullscreen"'

Add-Link-AfterText `
  -FilePath $demoListing `
  -Needle @'
            <a
              href="/demo-admin"
              className="rounded-full bg-yellow-300 px-4 py-2 text-xs font-black text-slate-950 shadow-sm"
            >
              Open Admin Preview
            </a>
'@ `
  -LinkBlock $fullscreenLinkDark `
  -AlreadyNeedle 'href="/demo-fullscreen"'

Add-Link-AfterText `
  -FilePath $demoDataTools `
  -Needle @'
            <a
              href="/demo-listing"
              className="rounded-full bg-emerald-400 px-4 py-2 text-xs font-black text-slate-950"
            >
              Create Listing
            </a>
'@ `
  -LinkBlock $fullscreenLinkDark `
  -AlreadyNeedle 'href="/demo-fullscreen"'

Write-Host ""
Write-Host "Created:"
Write-Host "app\demo-fullscreen\page.tsx"
Write-Host ""
Write-Host "Open:"
Write-Host "http://localhost:3000/demo-fullscreen"
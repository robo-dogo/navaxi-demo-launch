$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "components\Navbar.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "navbar-before-business-icons-v2-$stamp.tsx"
$buildOut = Join-Path $outDir "navbar-business-icons-v2-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Upgrade gradient palette only.
$content = [regex]::Replace(
  $content,
  '(?s)function portalIconGradient\(label: string\) \{.*?\n\}',
@'
function portalIconGradient(label: string) {
  switch (label) {
    case "Properties":
      return "from-emerald-400 via-teal-500 to-cyan-500";
    case "Hotels":
      return "from-sky-400 via-blue-500 to-indigo-600";
    case "B&B":
      return "from-rose-400 via-orange-400 to-amber-400";
    case "PG":
      return "from-violet-400 via-purple-500 to-fuchsia-500";
    case "Services":
      return "from-amber-300 via-orange-500 to-red-500";
    default:
      return "from-slate-400 via-slate-500 to-slate-700";
  }
}
'@,
  1
)

# 2) Upgrade icon shapes to clearer, more expressive versions.
$content = [regex]::Replace(
  $content,
  '(?s)function PortalIcon\(\{ label \}: \{ label: string \}\) \{.*?\n\}',
@'
function PortalIcon({ label }: { label: string }) {
  const iconClass = "h-4.5 w-4.5";

  if (label === "Properties") {
    return (
      <svg className={iconClass} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.15" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
        <path d="M5 21V7a2 2 0 0 1 2-2h7a2 2 0 0 1 2 2v14" />
        <path d="M16 10h3a1 1 0 0 1 1 1v10" />
        <path d="M8 9h.01" />
        <path d="M11 9h.01" />
        <path d="M8 12h.01" />
        <path d="M11 12h.01" />
        <path d="M10 21v-4h2v4" />
      </svg>
    );
  }

  if (label === "Hotels") {
    return (
      <svg className={iconClass} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.1" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
        <path d="M4 21V6a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2v15" />
        <path d="M16 10h3a1 1 0 0 1 1 1v10" />
        <path d="M8 8h.01" />
        <path d="M11 8h.01" />
        <path d="M8 11h.01" />
        <path d="M11 11h.01" />
        <path d="m18.5 4 .55 1.15L20.2 5.4l-.82.83.18 1.17-1.06-.58-1.06.58.18-1.17-.82-.83 1.15-.25Z" />
      </svg>
    );
  }

  if (label === "B&B") {
    return (
      <svg className={iconClass} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.05" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
        <path d="M4.5 11.5 12 5.5l7.5 6" />
        <path d="M6.5 10.5V19h11V10.5" />
        <path d="M8.5 14h3.6v1.8a2.2 2.2 0 0 1-2.2 2.2H8.5Z" />
        <path d="M12.1 14h1a1.1 1.1 0 0 1 0 2.2h-1" />
        <path d="M9.3 12.2c0-.7.6-1 .6-1.6" />
        <path d="M11 12.2c0-.7.6-1 .6-1.6" />
      </svg>
    );
  }

  if (label === "PG") {
    return (
      <svg className={iconClass} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.1" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
        <path d="M5 10V7a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2v3" />
        <path d="M5 21v-8h14v8" />
        <path d="M5 17h14" />
        <path d="M8 13V9h8v4" />
        <path d="M7.5 7h.01" />
        <path d="M16.5 7h.01" />
      </svg>
    );
  }

  if (label === "Services") {
    return (
      <svg className={iconClass} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.05" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
        <path d="M4 10.5h16v8a1.5 1.5 0 0 1-1.5 1.5h-13A1.5 1.5 0 0 1 4 18.5Z" />
        <path d="M9 10.5V8.8A1.8 1.8 0 0 1 10.8 7h2.4A1.8 1.8 0 0 1 15 8.8v1.7" />
        <path d="M9.3 14.2 11 15.9l3.7-3.7" />
      </svg>
    );
  }

  return <span className="text-[10px] font-black">{label.slice(0, 2)}</span>;
}
'@,
  1
)

# 3) Slightly improve badge styling only where PortalIcon is rendered.
$content = $content.Replace(
  'className={`grid h-7 w-7 place-items-center rounded-full bg-gradient-to-br ${portalIconGradient(link.label)} text-white shadow-sm ring-1 ring-white/35 transition group-hover:scale-105`}',
  'className={`grid h-8 w-8 place-items-center rounded-[1rem] bg-gradient-to-br ${portalIconGradient(link.label)} text-white shadow-[0_10px_18px_rgba(15,23,42,0.18)] ring-1 ring-white/40 transition duration-200 group-hover:scale-105 group-hover:shadow-[0_14px_22px_rgba(15,23,42,0.24)]`}'
)

Set-Content -LiteralPath $file -Value $content -Encoding UTF8

npm run build *> $buildOut
$code = $LASTEXITCODE

Write-Host ""
Write-Host "Backup:"
Write-Host $backup
Write-Host ""
Write-Host "Build output:"
Write-Host $buildOut
Write-Host ""

if ($code -ne 0) {
  Write-Host "Build failed. Send the build output file."
  exit $code
}

Write-Host "Business icons v2 applied. Build green."
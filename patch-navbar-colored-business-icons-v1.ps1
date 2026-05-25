$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "components\Navbar.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "navbar-before-colored-business-icons-$stamp.tsx"
$buildOut = Join-Path $outDir "navbar-colored-business-icons-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Add inline SVG icon helpers after portalLinks.
# No external icon package. No navbar layout rewrite.
if ($content -notmatch "function PortalIcon") {
  $insertAfter = @'
const portalLinks: NavLink[] = [
  {
    label: "Properties",
    shortLabel: "P",
    href: "/#properties",
  },
  {
    label: "Hotels",
    shortLabel: "Ho",
    href: "/#hotels",
  },
  {
    label: "B&B",
    shortLabel: "B",
    href: "/#bnb",
  },
  {
    label: "PG",
    shortLabel: "PG",
    href: "/#pg",
  },
  {
    label: "Services",
    shortLabel: "S",
    href: "/#services",
  },
];
'@

  $helpers = @'
const portalLinks: NavLink[] = [
  {
    label: "Properties",
    shortLabel: "P",
    href: "/#properties",
  },
  {
    label: "Hotels",
    shortLabel: "Ho",
    href: "/#hotels",
  },
  {
    label: "B&B",
    shortLabel: "B",
    href: "/#bnb",
  },
  {
    label: "PG",
    shortLabel: "PG",
    href: "/#pg",
  },
  {
    label: "Services",
    shortLabel: "S",
    href: "/#services",
  },
];

function portalIconGradient(label: string) {
  switch (label) {
    case "Properties":
      return "from-emerald-400 via-teal-500 to-cyan-500";
    case "Hotels":
      return "from-sky-400 via-blue-500 to-indigo-500";
    case "B&B":
      return "from-pink-400 via-rose-500 to-orange-400";
    case "PG":
      return "from-violet-400 via-purple-500 to-fuchsia-500";
    case "Services":
      return "from-amber-300 via-orange-400 to-red-500";
    default:
      return "from-slate-400 via-slate-500 to-slate-700";
  }
}

function PortalIcon({ label }: { label: string }) {
  const iconClass = "h-4 w-4";

  if (label === "Properties") {
    return (
      <svg className={iconClass} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
        <path d="M3 11.5 12 4l9 7.5" />
        <path d="M5 10.5V20h14v-9.5" />
        <path d="M9.5 20v-5h5v5" />
      </svg>
    );
  }

  if (label === "Hotels") {
    return (
      <svg className={iconClass} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
        <path d="M4 21V5a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v16" />
        <path d="M8 7h.01" />
        <path d="M13 7h.01" />
        <path d="M8 11h.01" />
        <path d="M13 11h.01" />
        <path d="M8 15h.01" />
        <path d="M13 15h.01" />
        <path d="M19 21V10h1a1 1 0 0 1 1 1v10" />
        <path d="M2 21h20" />
      </svg>
    );
  }

  if (label === "B&B") {
    return (
      <svg className={iconClass} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
        <path d="M4 11.5 12 5l8 6.5" />
        <path d="M6 10.5V20h12v-9.5" />
        <path d="M9 20v-5h6v5" />
        <path d="M9 9.5h6" />
      </svg>
    );
  }

  if (label === "PG") {
    return (
      <svg className={iconClass} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
        <path d="M4 11V7a2 2 0 0 1 2-2h12a2 2 0 0 1 2 2v4" />
        <path d="M4 21v-8h16v8" />
        <path d="M4 17h16" />
        <path d="M8 13V9h8v4" />
      </svg>
    );
  }

  if (label === "Services") {
    return (
      <svg className={iconClass} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
        <path d="M14.7 6.3a4 4 0 0 0-5 5L4 17v3h3l5.7-5.7a4 4 0 0 0 5-5l-2.8 2.8-2.1-2.1 2.9-2.7Z" />
        <path d="M18 16l2 2" />
      </svg>
    );
  }

  return <span className="text-xs font-black">{label.slice(0, 2)}</span>;
}
'@

  if (-not $content.Contains($insertAfter)) {
    throw "Could not find portalLinks block exactly. Stop before patching."
  }

  $content = $content.Replace($insertAfter, $helpers)
}

# 2) Replace existing shortLabel text pills inside portalLinks with colored icon buttons.
# This catches desktop and mobile portal icon renders without changing the Link layout.
$iconSpan = @'
<span className={`grid h-7 w-7 place-items-center rounded-full bg-gradient-to-br ${portalIconGradient(link.label)} text-white shadow-sm ring-1 ring-white/35 transition group-hover:scale-105`}>
                    <PortalIcon label={link.label} />
                  </span>
'@

$content = [regex]::Replace(
  $content,
  '<span className="[^"]*">\{link\.shortLabel\}</span>',
  $iconSpan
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

Write-Host "Navbar colored business icons applied. Build green."
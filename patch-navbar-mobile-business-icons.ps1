$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "components\Navbar.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "navbar-before-mobile-business-icons-$stamp.tsx"
$buildOut = Join-Path $outDir "navbar-mobile-business-icons-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

$old = @'
<span className="grid h-8 min-w-8 place-items-center rounded-full border border-current px-2 text-[10px] font-black">
                {link.shortLabel}
              </span>
'@

$new = @'
<span className={`stayfinder-business-icon-badge grid h-8 w-8 transform-gpu place-items-center rounded-[1rem] bg-gradient-to-br ${portalIconGradient(link.label)} text-white shadow-[0_10px_18px_rgba(15,23,42,0.18)] ring-1 ring-white/40 transition duration-300 ease-out active:scale-95`}>
                <PortalIcon label={link.label} />
              </span>
'@

if (-not $content.Contains($old)) {
  throw "Could not find mobile/tablet shortLabel icon span. Stop before patching."
}

$content = $content.Replace($old, $new)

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

Write-Host "Mobile/tablet business dock now uses colored business icons. Build green."
$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "components\Navbar.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "navbar-before-icon-pop-v4-flex-$stamp.tsx"
$buildOut = Join-Path $outDir "navbar-icon-pop-v4-flex-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

$pattern = 'className=\{`grid h-8 w-8[^`]*portalIconGradient\(link\.label\)[^`]*`\}'

$new = 'className={`grid h-8 w-8 transform-gpu place-items-center rounded-[1rem] bg-gradient-to-br ${portalIconGradient(link.label)} text-white shadow-[0_10px_18px_rgba(15,23,42,0.18)] ring-1 ring-white/40 transition duration-300 ease-out group-hover:-translate-y-1 group-hover:scale-125 group-hover:ring-2 group-hover:ring-white/80 group-hover:shadow-[0_24px_38px_rgba(15,23,42,0.42)] active:translate-y-0 active:scale-95`}'

if (-not [regex]::IsMatch($content, $pattern)) {
  throw "Could not find navbar icon badge class using flexible search. Stop before patching."
}

$content = [regex]::Replace($content, $pattern, $new, 1)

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

Write-Host "Navbar business icons now pop harder. Build green."
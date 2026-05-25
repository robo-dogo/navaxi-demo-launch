$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\demo-admin-listings\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.full-list-text-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

# Top Listings row: remove truncation and reduce text.
$text = $text.Replace(
  'className="grid min-h-9 grid-cols-[1.5rem_1fr_3rem] items-center gap-2 rounded-lg bg-[#120725]/85 px-2 py-1.5 ring-1 ring-white/10"',
  'className="grid min-h-9 grid-cols-[1.25rem_1fr_3.5rem] items-center gap-1.5 rounded-lg bg-[#120725]/85 px-2 py-1.5 ring-1 ring-white/10"'
)

$text = $text.Replace(
  'className="truncate text-xs font-black text-white"',
  'className="text-[10px] font-black leading-3 text-white"'
)

$text = $text.Replace(
  'className="truncate text-right text-[10px] font-bold text-purple-100/55"',
  'className="text-right text-[9px] font-bold leading-3 text-purple-100/55"'
)

# Recent Activity row: remove truncation and reduce text.
$text = $text.Replace(
  'className="grid min-h-9 grid-cols-[1fr_5rem] items-center gap-2 rounded-lg bg-[#120725]/85 px-2 py-1.5 ring-1 ring-white/10"',
  'className="grid min-h-9 grid-cols-[1fr_5.25rem] items-center gap-1.5 rounded-lg bg-[#120725]/85 px-2 py-1.5 ring-1 ring-white/10"'
)

$text = $text.Replace(
  'className="truncate text-xs font-black text-white"',
  'className="text-[10px] font-black leading-3 text-white"'
)

$text = $text.Replace(
  'className="truncate text-right text-[10px] font-bold text-purple-100/55"',
  'className="text-right text-[9px] font-bold leading-3 text-purple-100/55"'
)

# City Count row: remove truncation and reduce text.
$text = $text.Replace(
  'className="grid min-h-9 grid-cols-[1fr_2.5rem] items-center gap-2 rounded-lg bg-[#120725]/85 px-2 py-1.5 ring-1 ring-white/10"',
  'className="grid min-h-9 grid-cols-[1fr_2.5rem] items-center gap-1.5 rounded-lg bg-[#120725]/85 px-2 py-1.5 ring-1 ring-white/10"'
)

$text = $text.Replace(
  'className="truncate text-xs font-black text-white">{city.name}</span>',
  'className="text-[10px] font-black leading-3 text-white">{city.name}</span>'
)

# Listing main rows: keep info-left/image-right but reduce hidden text behavior.
$text = $text.Replace(
  'className="truncate text-sm font-black text-white md:text-base"',
  'className="text-[11px] font-black leading-4 text-white md:text-sm"'
)

$text = $text.Replace(
  'className="mt-1 truncate text-xs font-semibold text-purple-100/60"',
  'className="mt-1 text-[10px] font-semibold leading-3 text-purple-100/60"'
)

$text = $text.Replace(
  'className="mt-2 grid grid-cols-3 gap-1 text-[10px] font-bold text-purple-100/70"',
  'className="mt-2 grid grid-cols-3 gap-1 text-[9px] font-bold leading-3 text-purple-100/70"'
)

$text = $text.Replace(
  '<p className="truncate">Price: {getListingPrice(listing)}</p>',
  '<p>Price: {getListingPrice(listing)}</p>'
)

$text = $text.Replace(
  '<p className="truncate">Type: {getListingType(listing)}</p>',
  '<p>Type: {getListingType(listing)}</p>'
)

$text = $text.Replace(
  '<p className="truncate">By: {getListingPoster(listing)}</p>',
  '<p>By: {getListingPoster(listing)}</p>'
)

$text = $text.Replace(
  'className="mt-1 truncate text-[10px] font-semibold text-purple-100/35"',
  'className="mt-1 text-[9px] font-semibold leading-3 text-purple-100/35"'
)

Set-Content -Path $file -Value $text -Encoding UTF8

Write-Host "Patched Listing Desk list text visibility."
Write-Host "Removed ellipsis/truncate behavior from compact list sections."
Write-Host "Backup created:"
Write-Host $backup
$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\demo-vault\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.fullscreen-link-v2-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

if ($text -like '*href="/demo-fullscreen"*') {
  Write-Host "Fullscreen Workspace link already exists in demo-vault. No patch needed."
  exit 0
}

$linkBlock = @'

            <a
              href="/demo-fullscreen"
              className="rounded-full bg-emerald-300 px-4 py-2 text-xs font-black text-slate-950 shadow-sm"
            >
              Fullscreen Workspace
            </a>
'@

function Insert-After-VisibleText {
  param(
    [string]$Source,
    [string]$VisibleText,
    [string]$InsertBlock
  )

  $textIndex = $Source.IndexOf($VisibleText)

  if ($textIndex -lt 0) {
    return $null
  }

  $closeIndex = $Source.IndexOf("</a>", $textIndex)

  if ($closeIndex -lt 0) {
    return $null
  }

  $insertAt = $closeIndex + 4

  return $Source.Insert($insertAt, $InsertBlock)
}

$patched = $null

$anchors = @(
  "Open Admin Preview",
  "Open Admin",
  "Demo Admin",
  "Open Demo Vault",
  "Create Listing",
  "Add Seed Listing"
)

foreach ($anchor in $anchors) {
  if ($null -eq $patched) {
    $patched = Insert-After-VisibleText -Source $text -VisibleText $anchor -InsertBlock $linkBlock
  }
}

if ($null -eq $patched) {
  $flexMarker = '<div className="mt-5 flex flex-wrap gap-2">'

  $markerIndex = $text.IndexOf($flexMarker)

  if ($markerIndex -ge 0) {
    $insertAt = $markerIndex + $flexMarker.Length
    $patched = $text.Insert($insertAt, $linkBlock)
  }
}

if ($null -eq $patched) {
  throw "Could not find a safe insertion point in demo-vault. Patch stopped safely."
}

Set-Content -Path $file -Value $patched -Encoding UTF8

Write-Host "Patched app\demo-vault\page.tsx"
Write-Host "Added Fullscreen Workspace link."
Write-Host "Backup created:"
Write-Host $backup
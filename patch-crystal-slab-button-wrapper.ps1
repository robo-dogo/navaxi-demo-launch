$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\runtime-button"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "crystal-slab-button-wrapper-patch-$stamp.txt"
$backup = Join-Path $outDir "page.before-crystal-slab-button-wrapper-patch-$stamp.tsx.txt"

"=== CRYSTAL SLAB BUTTON WRAPPER PATCH ===" | Out-File $report
"Date: $(Get-Date)" | Out-File $report -Append
"File: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  "ERROR: app\list-property\page.tsx not found." | Out-File $report -Append
  notepad $report
  exit
}

Copy-Item $file $backup -Force
"Backup created: $backup" | Out-File $report -Append
"" | Out-File $report -Append

$content = Get-Content $file -Raw

$start = $content.IndexOf("function CrystalSlab")
if ($start -lt 0) {
  "ERROR: function CrystalSlab not found." | Out-File $report -Append
  notepad $report
  exit
}

$end = $content.IndexOf("function SwitchPill", $start)
if ($end -lt 0) {
  "ERROR: function SwitchPill not found after CrystalSlab." | Out-File $report -Append
  notepad $report
  exit
}

$before = $content.Substring(0, $start)
$block = $content.Substring($start, $end - $start)
$after = $content.Substring($end)

"=== Original CrystalSlab button scan ===" | Out-File $report -Append
if ($block -match "<button") {
  "CrystalSlab contains <button>. Patching wrapper to <div>." | Out-File $report -Append
} else {
  "CrystalSlab does not contain <button>. No wrapper patch applied." | Out-File $report -Append
}

if ($block -match "<button") {
  $patchedBlock = $block

  # Replace first opening <button with <div.
  $patchedBlock = [regex]::Replace($patchedBlock, "<button", "<div", 1)

  # Remove first root-level type='button' line if it exists inside CrystalSlab.
  $patchedBlock = [regex]::Replace(
    $patchedBlock,
    "\r?\n\s*type=""button""",
    "",
    1
  )

  # Replace the last closing </button> in CrystalSlab with </div>.
  $lastClose = $patchedBlock.LastIndexOf("</button>")
  if ($lastClose -ge 0) {
    $patchedBlock =
      $patchedBlock.Substring(0, $lastClose) +
      "</div>" +
      $patchedBlock.Substring($lastClose + "</button>".Length)
  } else {
    "WARNING: Could not find closing </button> inside CrystalSlab." | Out-File $report -Append
  }

  $newContent = $before + $patchedBlock + $after

  $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllText($file, $newContent, $utf8NoBom)

  "Patch applied." | Out-File $report -Append
} else {
  "No patch applied because CrystalSlab had no <button> wrapper." | Out-File $report -Append
}

"" | Out-File $report -Append
"=== Build check ===" | Out-File $report -Append
cmd /c "npm run build" >> $report 2>&1

"" | Out-File $report -Append
"=== END REPORT ===" | Out-File $report -Append

Write-Host ""
Write-Host "Done. Upload this report:"
Write-Host $report
Write-Host ""

notepad $report
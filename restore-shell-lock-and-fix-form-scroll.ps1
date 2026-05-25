$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"

$shell = Join-Path $root "components\PublicAIShell.tsx"
$tab = Join-Path $root "components\journey\MobileListingJourneyTab.tsx"

$outDir = Join-Path $root "debug-output\journey-schema"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "restore-shell-lock-and-fix-form-scroll-$stamp.txt"
$shellCurrentBackup = Join-Path $outDir "PublicAIShell.rejected-shell-sizing-$stamp.tsx.txt"
$tabBackup = Join-Path $outDir "MobileListingJourneyTab.before-scroll-fix-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-restore-shell-lock-and-fix-form-scroll-$stamp.txt"

"=== RESTORE SHELL LOCK + FIX FORM SCROLL ===" | Out-File $report
"Date: $(Get-Date)" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $shell)) {
  "ERROR: components\PublicAIShell.tsx not found." | Out-File $report -Append
  notepad $report
  exit
}

if (!(Test-Path $tab)) {
  "ERROR: components\journey\MobileListingJourneyTab.tsx not found." | Out-File $report -Append
  notepad $report
  exit
}

# ------------------------------------------------------------
# 1. Restore PublicAIShell from before shell-sizing/position edits.
#    Prefer backup from before listing-tab-scroll-primary because that patch changed shell sizing.
# ------------------------------------------------------------
$preferredShellBackup = Get-ChildItem $outDir -Filter "PublicAIShell.before-listing-tab-scroll-primary-*.tsx.txt" |
  Sort-Object LastWriteTime -Descending |
  Select-Object -First 1

$fallbackShellBackup = Get-ChildItem $outDir -Filter "PublicAIShell.before-lock-listing-form-tab-shell-size-*.tsx.txt" |
  Sort-Object LastWriteTime -Descending |
  Select-Object -First 1

if ($null -ne $preferredShellBackup) {
  $restoreShell = $preferredShellBackup
  "Using preferred shell backup before listing-tab-scroll-primary." | Out-File $report -Append
} elseif ($null -ne $fallbackShellBackup) {
  $restoreShell = $fallbackShellBackup
  "WARNING: Preferred shell backup not found. Using fallback before lock-shell-size." | Out-File $report -Append
} else {
  "ERROR: No suitable PublicAIShell backup found." | Out-File $report -Append
  notepad $report
  exit
}

Copy-Item $shell $shellCurrentBackup -Force
Copy-Item $restoreShell.FullName $shell -Force

"Current rejected shell backed up to:" | Out-File $report -Append
$shellCurrentBackup | Out-File $report -Append
"PublicAIShell restored from:" | Out-File $report -Append
$restoreShell.FullName | Out-File $report -Append
"" | Out-File $report -Append

# ------------------------------------------------------------
# 2. Patch restored PublicAIShell ONLY for Listing Form panel overflow.
#    Do NOT touch shell size, position, top, bottom, fixed classes, or geometry.
# ------------------------------------------------------------
$shellContent = Get-Content $shell -Raw

# Ensure Listing Form panel itself is not the scroll layer.
# The child Form Pill will be the only vertical scroll container.
$panelRegex = New-Object System.Text.RegularExpressions.Regex(
  'className="listing-form-shell-panel[^"]*"',
  [System.Text.RegularExpressions.RegexOptions]::Singleline
)

$panelMatches = $panelRegex.Matches($shellContent)

if ($panelMatches.Count -gt 0) {
  $oldPanelClass = $panelMatches[0].Value
  $newPanelClass = $oldPanelClass

  $newPanelClass = $newPanelClass.Replace("overflow-y-auto", "overflow-hidden")

  if ($newPanelClass -notmatch "overflow-hidden") {
    $newPanelClass = $newPanelClass.Replace("w-full", "w-full overflow-hidden")
  }

  if ($newPanelClass -notmatch "min-h-0") {
    $newPanelClass = $newPanelClass.Replace("h-full", "h-full min-h-0")
  }

  $shellContent = $shellContent.Remove($panelMatches[0].Index, $oldPanelClass.Length)
  $shellContent = $shellContent.Insert($panelMatches[0].Index, $newPanelClass)

  "Listing Form shell panel overflow forced to hidden without changing shell geometry." | Out-File $report -Append
} else {
  "WARNING: listing-form-shell-panel class not found. Shell restored but panel overflow not patched." | Out-File $report -Append
}

[System.IO.File]::WriteAllText($shell, $shellContent, (New-Object System.Text.UTF8Encoding($false)))

# ------------------------------------------------------------
# 3. Keep the chatbot-themed MobileListingJourneyTab,
#    but force scroll to live only inside the Form Pill body.
# ------------------------------------------------------------
Copy-Item $tab $tabBackup -Force
"MobileListingJourneyTab backup created: $tabBackup" | Out-File $report -Append

$tabContent = Get-Content $tab -Raw

# Root container: never scroll.
$tabContent = [regex]::Replace(
  $tabContent,
  'className="flex h-full min-h-0 flex-col[^"]*bg-slate-950 text-white"',
  'className="flex h-full min-h-0 flex-col overflow-hidden rounded-[1.15rem] bg-slate-950 text-white"',
  1
)

# Header/label area: never vertical scroll.
$tabContent = [regex]::Replace(
  $tabContent,
  'className="shrink-0 border-b border-white/10 bg-slate-950 p-[^"]*"',
  'className="shrink-0 overflow-hidden border-b border-white/10 bg-slate-950 p-1.5"',
  1
)

# Stage strip: horizontal scroll only.
$tabContent = [regex]::Replace(
  $tabContent,
  'className="mt-1\.5 overflow-x-auto pb-0\.5"',
  'className="mt-1.5 overflow-x-auto overflow-y-hidden pb-0.5"',
  1
)

# Form Pill body: the ONLY vertical scroll layer.
$tabContent = [regex]::Replace(
  $tabContent,
  'className="min-h-0 flex-1[^"]*p-1\.5"',
  'className="min-h-0 flex-1 overflow-y-auto overscroll-contain p-1.5"',
  1
)

# Prevent accidental duplicate overflow strings.
$tabContent = $tabContent.Replace("overflow-y-auto overflow-y-auto", "overflow-y-auto")
$tabContent = $tabContent.Replace("overscroll-contain overscroll-contain", "overscroll-contain")
$tabContent = $tabContent.Replace("overflow-hidden overflow-hidden", "overflow-hidden")

[System.IO.File]::WriteAllText($tab, $tabContent, (New-Object System.Text.UTF8Encoding($false)))

"MobileListingJourneyTab scroll fixed: root/header hidden, form body scroll only." | Out-File $report -Append
"" | Out-File $report -Append

# ------------------------------------------------------------
# 4. Build check.
# ------------------------------------------------------------
"=== BUILD CHECK ===" | Out-File $report -Append

$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = "cmd.exe"
$psi.Arguments = "/c npm run build"
$psi.WorkingDirectory = $root
$psi.RedirectStandardOutput = $true
$psi.RedirectStandardError = $true
$psi.UseShellExecute = $false
$psi.CreateNoWindow = $true

$process = New-Object System.Diagnostics.Process
$process.StartInfo = $psi
$process.Start() | Out-Null

$stdout = $process.StandardOutput.ReadToEnd()
$stderr = $process.StandardError.ReadToEnd()

$process.WaitForExit()

$stdout | Out-File $buildOut
$stderr | Out-File $buildOut -Append

"Build exit code: $($process.ExitCode)" | Out-File $report -Append
"Build output file: $buildOut" | Out-File $report -Append
"" | Out-File $report -Append

Get-Content $buildOut | Out-File $report -Append

"" | Out-File $report -Append
"=== END REPORT ===" | Out-File $report -Append

Write-Host ""
Write-Host "Done. Upload this report:"
Write-Host $report
Write-Host ""

notepad $report
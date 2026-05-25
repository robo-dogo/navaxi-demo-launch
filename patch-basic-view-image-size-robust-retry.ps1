$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "patch-basic-view-image-size-robust-retry-$stamp.txt"
$file = Join-Path $root "app\demo-view\page.tsx"

"PATCH Basic View image size robust retry" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing app\demo-view\page.tsx"
}

Copy-Item $file "$file.bak-basic-image-size-robust-retry-$stamp" -Force
"BACKUP: $file.bak-basic-image-size-robust-retry-$stamp" | Out-File $report -Append

$content = Get-Content -Raw -Path $file

$startMarker = "function renderBasicCard(property: DemoProperty)"
$endMarker = "function renderBasicView()"

$start = $content.IndexOf($startMarker)
if ($start -lt 0) {
  throw "Could not find renderBasicCard."
}

$end = $content.IndexOf($endMarker, $start)
if ($end -lt 0) {
  throw "Could not find renderBasicView after renderBasicCard."
}

$before = $content.Substring(0, $start)
$block = $content.Substring($start, $end - $start)
$after = $content.Substring($end)

$originalBlock = $block

$newHeroClass = 'className="relative h-[66svh] min-h-[21rem] max-h-[30rem] overflow-hidden rounded-t-[1.65rem] bg-slate-900 shadow-xl sm:h-[62svh] sm:min-h-[21rem] sm:max-h-[30rem] md:h-[48svh] md:min-h-[19rem] md:max-h-[26rem] lg:h-[42svh] lg:min-h-[20rem] lg:max-h-[28rem] xl:h-[40svh] xl:max-h-[30rem]"'

# Find the Basic View image hero wrapper class:
# must contain rounded-t-[1.65rem], bg-slate-900, and shadow-xl.
$heroPattern = 'className="(?=[^"]*rounded-t-\[1\.65rem\])(?=[^"]*bg-slate-900)(?=[^"]*shadow-xl)[^"]*"'

$match = [regex]::Match($block, $heroPattern)

if (!$match.Success) {
  "FAILED: Could not find the Basic View hero class." | Out-File $report -Append
  "" | Out-File $report -Append
  "Classes inside renderBasicCard containing rounded/bg/shadow clues:" | Out-File $report -Append

  [regex]::Matches($block, 'className="[^"]*"') |
    ForEach-Object {
      $line = $_.Value
      if ($line -match 'rounded|bg-slate-900|shadow-xl|h-\[|min-h-\[|70svh|66svh|1\.65rem') {
        $line | Out-File $report -Append
      }
    }

  throw "Could not find Basic View image hero class. Open the report and send the class clues."
}

"OLD HERO CLASS:" | Out-File $report -Append
$match.Value | Out-File $report -Append
"" | Out-File $report -Append

$block = $block.Substring(0, $match.Index) + $newHeroClass + $block.Substring($match.Index + $match.Length)

if ($block -eq $originalBlock) {
  throw "No change made to Basic View hero block."
}

$newContent = $before + $block + $after

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $newContent, $utf8NoBom)

"PATCHED: Basic View image hero class replaced." | Out-File $report -Append
"" | Out-File $report -Append
"NEW HERO CLASS:" | Out-File $report -Append
$newHeroClass | Out-File $report -Append

Write-Host ""
Write-Host "Basic View image-size robust retry complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-basic-image-size-robust.txt"
$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "patch-basic-view-image-size-only-$stamp.txt"
$file = Join-Path $root "app\demo-view\page.tsx"

"PATCH Basic View image size only" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing app\demo-view\page.tsx"
}

Copy-Item $file "$file.bak-basic-image-size-only-$stamp" -Force
"BACKUP: $file.bak-basic-image-size-only-$stamp" | Out-File $report -Append

$content = Get-Content -Raw -Path $file
$originalContent = $content

$pattern = '(?s)(\r?\n\s*function\s+renderBasicCard\(property:\s*DemoProperty\)\s*\{.*?)(\r?\n\s*function\s+renderBasicView\(\)\s*\{)'
$match = [regex]::Match($content, $pattern)

if (!$match.Success) {
  "FAILED: Could not find renderBasicCard -> renderBasicView block." | Out-File $report -Append
  Select-String -Path $file -Pattern 'function renderBasicCard|function renderBasicView|h-\[70svh\]|min-h-\[25rem\]|rounded-t-\[1\.65rem\]' -Context 3,8 |
    Out-File $report -Append
  throw "Could not find Basic View card block. Send report."
}

$basicBlock = $match.Groups[1].Value
$renderBasicViewStart = $match.Groups[2].Value
$originalBlock = $basicBlock

$newHeroClass = 'className="relative h-[66svh] min-h-[21rem] max-h-[30rem] overflow-hidden rounded-t-[1.65rem] bg-slate-900 shadow-xl sm:h-[62svh] sm:min-h-[22rem] sm:max-h-[32rem] md:h-[56svh] md:min-h-[23rem] md:max-h-[34rem] lg:h-[50svh] lg:min-h-[24rem] lg:max-h-[36rem] xl:h-[48svh] xl:max-h-[38rem]"'

$basicBlock = $basicBlock.Replace(
  'className="relative h-[70svh] min-h-[25rem] overflow-hidden rounded-t-[1.65rem] bg-slate-900 shadow-xl"',
  $newHeroClass
)

if ($basicBlock -eq $originalBlock) {
  $basicBlock = [regex]::Replace(
    $basicBlock,
    'className="relative\s+h-\[[^\]]+svh\]\s+min-h-\[[^\]]+rem\][^"]*overflow-hidden\s+rounded-t-\[1\.65rem\]\s+bg-slate-900\s+shadow-xl[^"]*"',
    $newHeroClass,
    1
  )
}

if ($basicBlock -eq $originalBlock) {
  "FAILED: Basic View hero image class was not changed." | Out-File $report -Append
  Select-String -Path $file -Pattern 'h-\[[0-9]+svh\]|min-h-\[[0-9]+rem\]|rounded-t-\[1\.65rem\]' -Context 3,6 |
    Out-File $report -Append
  throw "Could not patch Basic View image slab class. Send report."
}

$content =
  $content.Substring(0, $match.Index) +
  $basicBlock +
  $renderBasicViewStart +
  $content.Substring($match.Index + $match.Length)

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $content, $utf8NoBom)

"PATCHED: Basic View image slab responsive height only." | Out-File $report -Append
"" | Out-File $report -Append
"New sizing:" | Out-File $report -Append
"mobile: h-[66svh] min-h-[21rem] max-h-[30rem]" | Out-File $report -Append
"small:  sm:h-[62svh] sm:min-h-[22rem] sm:max-h-[32rem]" | Out-File $report -Append
"tablet: md:h-[56svh] md:min-h-[23rem] md:max-h-[34rem]" | Out-File $report -Append
"desktop: lg:h-[50svh] lg:min-h-[24rem] lg:max-h-[36rem]" | Out-File $report -Append
"wide:    xl:h-[48svh] xl:max-h-[38rem]" | Out-File $report -Append

"" | Out-File $report -Append
"Post-check:" | Out-File $report -Append
Select-String -Path $file -Pattern 'function renderBasicCard|function renderBasicView|h-\[66svh\]|md:h-\[56svh\]|lg:h-\[50svh\]|xl:h-\[48svh\]|rounded-t-\[1\.65rem\]' -Context 2,6 |
  Out-File $report -Append

Write-Host ""
Write-Host "Basic View image-size-only patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-basic-image-size.txt"

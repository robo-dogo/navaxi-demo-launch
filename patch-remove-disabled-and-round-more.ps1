$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\carousel-card"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "remove-disabled-round-more-$stamp.txt"
$backup = Join-Path $outDir "page.before-remove-disabled-round-more-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-remove-disabled-round-more-$stamp.txt"

"=== REMOVE DISABLED + ROUND MORE PATCH ===" | Out-File $report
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

# 1. Remove agreement-related disabled attributes from fields.
# This prevents hydration warnings around disabled input/select state.
$patterns = @(
  'disabled={!isMounted || !agreementAccepted}',
  'disabled={!agreementAccepted}'
)

foreach ($pattern in $patterns) {
  $count = ([regex]::Matches($content, [regex]::Escape($pattern))).Count
  $content = $content.Replace($pattern, "")
  "Removed $pattern : $count occurrence(s)" | Out-File $report -Append
}

# 2. Remove now-unnecessary isMounted state/effect if present.
$content = $content.Replace('  const [isMounted, setIsMounted] = useState(false);' + "`r`n", "")

$mountEffectPattern = '(?s)\s*useEffect\(\(\) => \{\s*setIsMounted\(true\);\s*\}, \[\]\);\s*'
$mountEffectRegex = New-Object System.Text.RegularExpressions.Regex($mountEffectPattern)
$mountEffectCount = $mountEffectRegex.Matches($content).Count
$content = $mountEffectRegex.Replace($content, "`r`n", 1)
"Removed isMounted mount effect: $mountEffectCount occurrence(s)" | Out-File $report -Append

# 3. Make rounded edges more obvious.
$roundReplacements = [ordered]@{
  'rounded-[1.9rem]'  = 'rounded-[2.35rem]'
  'rounded-[1.8rem]'  = 'rounded-[2.25rem]'
  'rounded-[2.4rem]'  = 'rounded-[2.75rem]'
  'rounded-[2.15rem]' = 'rounded-[2.75rem]'
  'rounded-[1.55rem]' = 'rounded-[2.25rem]'
  'rounded-[1.45rem]' = 'rounded-[2.1rem]'
  'rounded-[1.05rem]' = 'rounded-[2rem]'
  'rounded-[1.25rem]' = 'rounded-[2rem]'
  'rounded-[1.35rem]' = 'rounded-[2rem]'
}

foreach ($old in $roundReplacements.Keys) {
  $count = ([regex]::Matches($content, [regex]::Escape($old))).Count
  $content = $content.Replace($old, $roundReplacements[$old])
  "$old -> $($roundReplacements[$old]) : $count occurrence(s)" | Out-File $report -Append
}

# 4. Make common form/card inner panels more rounded too.
$content = $content.Replace('rounded-3xl', 'rounded-[2rem]')
$content = $content.Replace('rounded-2xl', 'rounded-[1.35rem]')

"Also softened rounded-3xl and rounded-2xl utility corners." | Out-File $report -Append

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $content, $utf8NoBom)

"" | Out-File $report -Append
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
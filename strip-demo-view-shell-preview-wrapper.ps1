$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "strip-demo-view-shell-preview-wrapper-$stamp.txt"
$file = Join-Path $root "app\demo-view\page.tsx"

"STRIP demo-view shell preview wrapper" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing app\demo-view\page.tsx"
}

Copy-Item $file "$file.bak-strip-shell-preview-wrapper-$stamp" -Force
"BACKUP: $file.bak-strip-shell-preview-wrapper-$stamp" | Out-File $report -Append

$content = Get-Content -Raw -Path $file
$original = $content

# 1. Remove DemoWorkspaceNav import from /demo-view only.
$content = [regex]::Replace(
  $content,
  '^\s*import\s+DemoWorkspaceNav\s+from\s+["'']@/components/DemoWorkspaceNav["''];\s*\r?\n',
  '',
  [System.Text.RegularExpressions.RegexOptions]::Multiline
)

# 2. Start demo page with AI shell closed.
$content = $content.Replace(
  'const [isOpen, setIsOpen] = useState(true);',
  'const [isOpen, setIsOpen] = useState(false);'
)

# 3. Replace the bottom shellpage-style return wrapper.
#    This removes:
#    - <DemoWorkspaceNav />
#    - Shellpage canvas / Regular website preview area
#    - AI shell mode active pill
#    - faded pointer-events:none preview article
#    - fixed shellpage-chatbot-screen block
#    It keeps renderPageCanvas() as the real page body.
$newReturn = @'
  return (
    <main className="navaxi-demo-view-free-content navaxi-demo-view-free-page min-h-screen bg-[#f8fafc] text-slate-950">
      <section
        className={`mx-auto min-h-screen max-w-7xl pb-28 ${
          isBrowseBasicMode
            ? "pt-[4.35rem] md:pt-[4.35rem] lg:pt-[4.7rem]"
            : ["detail", "regularDetail"].includes(activeMode)
              ? "pt-[2.35rem] md:pt-[2.35rem] lg:pt-[2.65rem]"
              : "pt-24"
        } ${["browse", "detail", "regularDetail"].includes(activeMode) ? "px-0 lg:px-4" : "px-4"}`}
      >
        {renderPageCanvas()}
      </section>
    </main>
  );
}
'@

$pattern = '(?s)\s*return\s*\(\s*<main\s+className="navaxi-demo-view-free-content\s+navaxi-demo-view-free-page[^"]*">.*?\r?\n\s*\);\s*\r?\n}\s*$'

if ([regex]::IsMatch($content, $pattern)) {
  $content = [regex]::Replace($content, $pattern, "`r`n$newReturn`r`n", 1)
  "PATCHED: replaced bottom shell-preview return wrapper with direct renderPageCanvas return." | Out-File $report -Append
} else {
  "FAILED: could not find bottom shell-preview return wrapper." | Out-File $report -Append
  "" | Out-File $report -Append
  "Nearby main return candidates:" | Out-File $report -Append
  Select-String -Path $file -Pattern 'navaxi-demo-view-free-content|Shellpage canvas|Regular website preview area|AI shell mode active|shellpage-chatbot-screen|renderPageCanvas' -Context 4,8 |
    Out-File $report -Append

  throw "Could not find bottom shell-preview return wrapper. Send report nearby main return candidates."
}

if ($content -ne $original) {
  $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllText($file, $content, $utf8NoBom)
} else {
  "NO CHANGE: content unchanged." | Out-File $report -Append
}

"" | Out-File $report -Append
"Post-check:" | Out-File $report -Append
Select-String -Path $file -Pattern 'DemoWorkspaceNav|Shellpage canvas|Regular website preview area|AI shell mode active|pointer-events: none|shellpage-chatbot-screen|renderPageCanvas|const \[isOpen' -Context 2,5 |
  Out-File $report -Append

Write-Host ""
Write-Host "Shell preview wrapper strip complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-strip-shell-wrapper.txt"
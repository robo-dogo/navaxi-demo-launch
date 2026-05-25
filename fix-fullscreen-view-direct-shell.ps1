$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\demo-fullscreen\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.view-direct-shell-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

# Add direct shell flag after isBotMode.
$text = $text.Replace(
  '  const isBotMode = activeLabel === "Bot";',
@'
  const isBotMode = activeLabel === "Bot";
  const isShellDirectMode = activeLabel === "Bot" || activeLabel === "View";
'@
)

# Keep blue/purple illumination only for Bot, not View.
# But allow View to render directly instead of iframe.
$text = $text.Replace(
  'isBotMode ? "overflow-y-auto overflow-x-hidden rounded-[1.1rem] ring-1 ring-white/20" : "overflow-hidden"',
  'isShellDirectMode ? "overflow-y-auto overflow-x-hidden rounded-[1.1rem] ring-1 ring-white/20" : "overflow-hidden"'
)

$text = $text.Replace(
@'
          {isBotMode ? (
            <div className="navaxi-bot-shell-direct min-h-[100dvh] w-full">
              <ShellPage />
            </div>
          ) : (
            <iframe
              ref={frameRef}
              src={activeSrc}
              title={`Navaxi fullscreen ${activeLabel}`}
              onLoad={prepareFrame}
              className="h-full w-full border-0 bg-[#160b2e]"
            />
          )}
'@,
@'
          {isShellDirectMode ? (
            <div className="navaxi-bot-shell-direct min-h-[100dvh] w-full">
              <ShellPage />
            </div>
          ) : (
            <iframe
              ref={frameRef}
              src={activeSrc}
              title={`Navaxi fullscreen ${activeLabel}`}
              onLoad={prepareFrame}
              className="h-full w-full border-0 bg-[#160b2e]"
            />
          )}
'@
)

Set-Content -Path $file -Value $text -Encoding UTF8

Write-Host "Patched fullscreen View mode to render ShellPage directly."
Write-Host "Bot mode remains illuminated."
Write-Host "Backup created:"
Write-Host $backup
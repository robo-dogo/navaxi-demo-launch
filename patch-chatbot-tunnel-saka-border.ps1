$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\app\page.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (Test-Path $file) {
  Copy-Item $file "$backupDir\page.before-chatbot-tunnel-saka-border-$timestamp.tsx" -Force
}

$content = Get-Content $file -Raw

# 1. Fix corrupted gear character inside the tiny lever switch.
$content = $content -replace '(?s)(<span className="absolute top-1[^>]*>\s*)(?:âš™|⚙)(\s*</span>)', '$1{"\u2699"}$2'

# 2. Make the chatbot/prompt section sticky in both open and minimized states.
$oldSectionClass = @'
      <section
        className={`mx-auto w-full max-w-5xl px-3 transition-all duration-300 md:px-6 ${
          isChatOpen ? "pb-8 pt-8 md:pb-12" : "sticky top-24 z-40 pb-4 pt-2"
        }`}
      >
'@

$newSectionClass = @'
      <section
        className={`sticky top-[4.65rem] z-40 mx-auto w-full max-w-5xl px-3 transition-all duration-300 md:top-24 md:px-6 ${
          isChatOpen ? "pb-3 pt-2 md:pb-4" : "pb-3 pt-2"
        }`}
      >
'@

$content = $content.Replace($oldSectionClass, $newSectionClass)

# 3. Add a sleek SAKA chromatic border around the full open chatbot.
$oldOpenFrame = @'
          <div className="w-full max-w-full overflow-hidden rounded-[2rem] bg-slate-950 p-2 shadow-2xl ring-1 ring-white/10 md:p-3">
'@

$newOpenFrame = @'
          <div
            className="w-full max-w-full overflow-hidden rounded-[2rem] p-[1.5px] shadow-2xl"
            style={{
              background:
                "linear-gradient(135deg,#ef4444,#f97316,#eab308,#22c55e,#06b6d4,#3b82f6,#8b5cf6,#ec4899)",
            }}
          >
'@

$content = $content.Replace($oldOpenFrame, $newOpenFrame)

# 4. Remove the old top rainbow line from the open chatbot.
$oldOpenTopLine = @'
              <div className="pointer-events-none absolute inset-x-0 top-0 h-1">
                <div
                  className="h-full w-full animate-pulse"
                  style={{
                    background:
                      "linear-gradient(90deg,#ef4444,#f97316,#eab308,#22c55e,#06b6d4,#3b82f6,#8b5cf6,#ec4899)",
                  }}
                />
              </div>

'@

$content = $content.Replace($oldOpenTopLine, "")

# 5. Keep the open chatbot inside the visible tunnel viewport.
$oldOpenInner = @'
            <div className="relative flex w-full max-w-full flex-col overflow-hidden rounded-[1.5rem] bg-slate-950 text-white md:min-h-[calc(100svh-11rem)]">
'@

$newOpenInner = @'
            <div className="relative flex w-full max-w-full max-h-[calc(100svh-7.5rem)] flex-col overflow-hidden rounded-[1.5rem] bg-slate-950 text-white md:min-h-[calc(100svh-11rem)] md:max-h-[calc(100svh-7rem)]">
'@

$content = $content.Replace($oldOpenInner, $newOpenInner)

# 6. Add a sleek SAKA chromatic border around the minimized prompt bar and remove the old line.
$oldMinimizedFrame = @'
          <div className="mx-auto w-full max-w-3xl rounded-[2rem] bg-slate-950 p-2 shadow-2xl ring-1 ring-white/10">
            <div className="pointer-events-none h-1 overflow-hidden rounded-full bg-white/10">
              <div
                className="h-full w-full animate-pulse"
                style={{
                  background:
                    "linear-gradient(90deg,#22c55e,#06b6d4,#3b82f6,#8b5cf6,#ec4899)",
                }}
              />
            </div>

            <div className="mt-2">{composer}</div>
          </div>
'@

$newMinimizedFrame = @'
          <div
            className="mx-auto w-full max-w-3xl rounded-[2rem] p-[1.5px] shadow-2xl"
            style={{
              background:
                "linear-gradient(135deg,#ef4444,#f97316,#eab308,#22c55e,#06b6d4,#3b82f6,#8b5cf6,#ec4899)",
            }}
          >
            <div className="rounded-[1.85rem] bg-slate-950 p-2">
              {composer}
            </div>
          </div>
'@

$content = $content.Replace($oldMinimizedFrame, $newMinimizedFrame)

# 7. Make the listing feed visually pass under the sticky tunnel layer.
$oldPropertiesSection = @'
      <section id="properties" className="mx-auto max-w-7xl scroll-mt-32 px-4 pb-16 md:px-6">
'@

$newPropertiesSection = @'
      <section id="properties" className="relative z-0 mx-auto max-w-7xl scroll-mt-40 px-4 pb-16 pt-3 md:px-6 md:pt-6">
'@

$content = $content.Replace($oldPropertiesSection, $newPropertiesSection)

Set-Content -Path $file -Value $content -Encoding UTF8

Write-Host ""
Write-Host "Chatbot tunnel + SAKA border patch complete."
Write-Host "Updated:"
Write-Host $file
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir
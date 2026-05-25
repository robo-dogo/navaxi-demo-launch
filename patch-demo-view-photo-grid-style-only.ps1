$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "patch-demo-view-photo-grid-style-only-$stamp.txt"
$file = Join-Path $root "app\demo-view\page.tsx"

"PATCH demo-view photo grid style only" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing app\demo-view\page.tsx"
}

Copy-Item $file "$file.bak-photo-grid-style-only-$stamp" -Force
"BACKUP: $file.bak-photo-grid-style-only-$stamp" | Out-File $report -Append

$content = Get-Content -Raw -Path $file
$original = $content

$newGridBlock = @'
  function renderGridCard(property: DemoProperty) {
    const areaText = property.area || "Area not provided";
    const locationText = property.location || property.city || "Location not provided";
    const priceText = property.price || "Price on request";

    const bedroomSource = property.bedrooms || property.type || "";
    const bedroomMatch = bedroomSource.match(/\d+/);
    const bhkText = bedroomMatch ? `${bedroomMatch[0]} BHK` : "BHK";

    return (
      <button
        key={property.id}
        type="button"
        data-demo-property-card="true"
        onClick={() => openProperty(property)}
        className="group relative aspect-square overflow-hidden bg-slate-200 focus:outline-none"
        aria-label={`Open ${property.title}`}
        title={property.title}
      >
        <img
          src={property.image}
          alt={property.title}
          className="h-full w-full object-cover transition duration-300 group-hover:scale-105 group-focus:scale-105 group-active:scale-105"
        />

        <div className="absolute bottom-0 left-0 z-20 max-w-[82%] rounded-tr-xl bg-slate-950/55 px-1.5 py-1 text-left shadow-[0_2px_8px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
          <p className="line-clamp-1 text-left text-[9px] font-black leading-none text-white/85 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
            {areaText}
          </p>
          <p className="mt-0.5 line-clamp-1 text-[10px] font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
            {locationText}
          </p>
        </div>

        <div className="absolute left-1.5 top-1.5 flex items-center gap-1">
          <span
            className="grid h-4 w-4 place-items-center rounded-full bg-emerald-400 text-[9px] font-black text-slate-950 shadow-md"
            title="Verified / verification-ready"
          >
            {"\u2713"}
          </span>
        </div>

        <div className="absolute right-0 top-0 z-20 text-right">
          <div className="inline-grid justify-items-end rounded-bl-xl bg-blue-700/50 px-1.5 py-1 shadow-[0_2px_8px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
            <p className="max-w-[5.75rem] truncate text-[10px] font-black leading-none text-yellow-300 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
              {priceText}
            </p>
            <p className="mt-1 text-[10px] font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
              {bhkText}
            </p>
          </div>
        </div>
      </button>
    );
  }

  function renderGridView() {
    return (
      <section className="min-h-screen bg-[#f8fafc] pb-32">
        <div className="px-2 pb-2 pt-2">
          <div className="rounded-[1.25rem] bg-white/95 px-3 py-2 shadow-sm ring-1 ring-slate-200">
            <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
              Browse Grid
            </p>
            <div className="mt-1 flex items-end justify-between gap-3">
              <h1 className="text-lg font-black tracking-tight text-slate-950">
                {visibleListings.length} visible listings
              </h1>
              <p className="text-[10px] font-black uppercase tracking-[0.16em] text-slate-400">
                Photo Grid
              </p>
            </div>
          </div>
        </div>

        <div className="navaxi-mobile-edge-photo-grid grid grid-cols-3 gap-[2px] px-0 sm:gap-[6px] lg:grid-cols-5 lg:gap-2 lg:px-0">
          {visibleListings.map(renderGridCard)}
        </div>
      </section>
    );
  }
'@

$pattern = '(?s)\r?\n\s*function\s+renderGridCard\(property:\s*DemoProperty\)\s*\{.*?\r?\n\s*function\s+renderBasicCard\(property:\s*DemoProperty\)\s*\{'

if (-not [regex]::IsMatch($content, $pattern)) {
  "FAILED: Could not find renderGridCard -> renderBasicCard block." | Out-File $report -Append
  "" | Out-File $report -Append
  "Nearby matches:" | Out-File $report -Append
  Select-String -Path $file -Pattern 'function renderGridCard|function renderGridView|function renderBasicCard|navaxi-mobile-edge-photo-grid|grid-cols-2|grid-cols-3|aspect-square|aspect-\[4/5\]' -Context 3,6 |
    Out-File $report -Append

  throw "Could not find grid function block. Send report nearby matches."
}

$content = [regex]::Replace(
  $content,
  $pattern,
  "`r`n$newGridBlock`r`n`r`n  function renderBasicCard(property: DemoProperty) {",
  1
)

if ($content -eq $original) {
  throw "No changes made to app\demo-view\page.tsx"
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $content, $utf8NoBom)

"PATCHED: replaced renderGridCard/renderGridView only." | Out-File $report -Append

"" | Out-File $report -Append
"Post-check:" | Out-File $report -Append
Select-String -Path $file -Pattern 'function renderGridCard|function renderGridView|navaxi-mobile-edge-photo-grid|grid-cols-3|aspect-square|Verified / verification-ready|\\u2713|function renderBasicCard' -Context 2,6 |
  Out-File $report -Append

Write-Host ""
Write-Host "Photo grid styling patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-photo-grid-style.txt"
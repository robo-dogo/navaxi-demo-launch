$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$pageFile = "$project\app\page.tsx"
$navbarFile = "$project\components\Navbar.tsx"
$backupDir = "$project\debug-output\backups"
$debugDir = "$project\debug-output"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
New-Item -ItemType Directory -Path $debugDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (Test-Path $pageFile) {
  Copy-Item $pageFile "$backupDir\page.before-shell-doctrine-lock-$timestamp.tsx" -Force
}

if (Test-Path $navbarFile) {
  Copy-Item $navbarFile "$backupDir\Navbar.before-shell-doctrine-lock-$timestamp.tsx" -Force
}

$page = Get-Content $pageFile -Raw
$navbar = Get-Content $navbarFile -Raw
$warnings = @()

# ------------------------------------------------------------
# 1. Kill navbar seam/border permanently.
#    Transparent header must not reveal a hard visual line.
# ------------------------------------------------------------

$navbar = [regex]::Replace(
  $navbar,
  '<header[^>]*className="[^"]*"',
  '<header className="fixed left-0 top-0 z-50 w-full border-0 bg-transparent shadow-none outline-none"'
)

# If older border classes survived anywhere on header/nav wrappers, neutralize them.
$navbar = $navbar.Replace("border-b border-white/20 ", "")
$navbar = $navbar.Replace("border-b border-slate-200 ", "")
$navbar = $navbar.Replace("shadow-sm backdrop-blur-xl", "backdrop-blur-xl")
$navbar = $navbar.Replace("shadow-sm backdrop-blur", "backdrop-blur")

# ------------------------------------------------------------
# 2. Unified background atmosphere.
#    Avoid off-white seam under transparent navbar.
# ------------------------------------------------------------

$page = [regex]::Replace(
  $page,
  'className="min-h-screen overflow-x-hidden bg-slate-50 pb-28 text-slate-950 dark:bg-slate-950 dark:text-white md:pb-0"',
  'className="min-h-screen overflow-x-hidden bg-[#f8fafc] pb-28 text-slate-950 dark:bg-slate-950 dark:text-white md:pb-0"'
)

# If previous replacement doesn't match because breakpoint is lg now, still normalize the bg.
$page = $page.Replace(
  "min-h-screen overflow-x-hidden bg-slate-50 pb-28 text-slate-950",
  "min-h-screen overflow-x-hidden bg-[#f8fafc] pb-28 text-slate-950"
)

# ------------------------------------------------------------
# 3. Fine shell spacing:
#    Keep 390px locked, add subtle 5-7px breathing room from small tablet upward.
# ------------------------------------------------------------

$page = [regex]::Replace(
  $page,
  '<section id="properties" className="relative z-0 mx-auto max-w-7xl scroll-mt-40 px-4 pb-16[^"]*">',
  '<section id="properties" className="relative z-0 mx-auto max-w-7xl scroll-mt-40 px-4 pb-16 pt-1 sm:pt-[6px] md:px-6">'
)

# Keep minimized prompt clearance stable. This prevents the view switch/feed from hiding under prompt.
$page = [regex]::Replace(
  $page,
  'className=\{isChatOpen \? "h-\[calc\(100svh-4rem\)\] md:h-\[calc\(100svh-3\.5rem\)\]" : "h-\[[^"]+\] md:h-[^"]+"\}',
  'className={isChatOpen ? "h-[calc(100svh-4rem)] md:h-[calc(100svh-3.5rem)]" : "h-[8.6rem] sm:h-[8.95rem] md:h-36"}'
)

# ------------------------------------------------------------
# 4. Make mobile 3-photo tiles remain locked, but ensure overlays are visible.
# ------------------------------------------------------------

$newPropertyPhotoTileCard = @'
function PropertyPhotoTileCard({ property }: { property: Property }) {
  return (
    <Link
      href={`/property/${property.id}`}
      className="group relative aspect-square overflow-hidden bg-slate-200 focus:outline-none"
      title={displayText(property.title) || "Property"}
    >
      <img
        src={normalizeImageSrc(property.image)}
        alt={displayText(property.title) || "Property image"}
        className="h-full w-full object-cover transition duration-300 group-hover:scale-105 group-focus:scale-105 group-active:scale-105"
      />

      <div className="absolute right-1 top-1 z-10 grid justify-items-end gap-1">
        <span className="max-w-24 truncate rounded-full bg-white/95 px-2 py-1 text-[9px] font-black text-slate-950 shadow-md backdrop-blur">
          {displayText(property.price) || "Ask"}
        </span>

        {property.bedrooms && (
          <span className="rounded-full bg-white/90 px-2 py-0.5 text-[9px] font-black text-slate-950 shadow-md backdrop-blur">
            {displayText(property.bedrooms)} Beds
          </span>
        )}
      </div>

      <p className="absolute inset-x-1 bottom-1 z-10 truncate rounded-full bg-slate-950/72 px-2 py-1 text-[9px] font-black text-white shadow-md backdrop-blur">
        {displayText(property.location) || displayText(property.city) || "Location"}
      </p>

      <div className="absolute inset-0 flex flex-col justify-end bg-slate-950/0 p-2 opacity-0 transition duration-200 group-hover:bg-slate-950/72 group-hover:opacity-100 group-focus:bg-slate-950/72 group-focus:opacity-100 group-active:bg-slate-950/72 group-active:opacity-100">
        <p className="truncate text-[10px] font-black text-white">
          {displayText(property.title) || "Untitled"}
        </p>

        <p className="truncate text-[9px] font-semibold text-white/75">
          {displayText(property.type) || "Property"}
        </p>
      </div>
    </Link>
  );
}
'@

$page2 = [regex]::Replace(
  $page,
  'function PropertyPhotoTileCard\(\{ property \}: \{ property: Property \}\) \{[\s\S]*?\n\}\r?\n\r?\nfunction PropertyTileCard',
  $newPropertyPhotoTileCard + "`r`n`r`nfunction PropertyTileCard"
)

if ($page2 -eq $page) {
  $warnings += "PropertyPhotoTileCard replacement did not match. Mobile tile overlays may remain unchanged."
} else {
  $page = $page2
}

# ------------------------------------------------------------
# 5. Desktop/tablet Tiles: restore stable rich card style,
#    but keep it visually related to mobile image-first card family.
# ------------------------------------------------------------

$newPropertyTileCard = @'
function PropertyTileCard({ property }: { property: Property }) {
  return (
    <Link
      href={`/property/${property.id}`}
      className="group overflow-hidden rounded-3xl border border-slate-200 bg-white shadow-sm transition hover:-translate-y-1 hover:shadow-xl dark:border-white/10 dark:bg-slate-950"
    >
      <div className="relative h-64 overflow-hidden bg-slate-100 lg:h-72">
        <img
          src={normalizeImageSrc(property.image)}
          alt={displayText(property.title) || "Property image"}
          className="h-full w-full object-cover transition duration-500 group-hover:scale-105"
        />

        <div className="absolute right-4 top-4 grid justify-items-end gap-2">
          <span className="rounded-full bg-white px-3 py-2 text-sm font-black text-slate-950 shadow-lg">
            {displayText(property.price) || "Ask"}
          </span>

          {property.bedrooms && (
            <span className="rounded-full bg-white/90 px-3 py-1.5 text-xs font-black text-slate-950 shadow-lg backdrop-blur">
              {displayText(property.bedrooms)} Beds
            </span>
          )}
        </div>

        {property.isVerified && (
          <span className="absolute left-4 top-4 rounded-full bg-white/90 px-3 py-1 text-xs font-black text-slate-950 shadow-sm backdrop-blur">
            Verified
          </span>
        )}

        <div className="absolute inset-x-0 bottom-0 bg-gradient-to-t from-slate-950/85 via-slate-950/35 to-transparent p-4 text-white">
          <div className="min-w-0">
            <p className="text-xs font-bold uppercase tracking-[0.2em] text-white/70">
              {displayText(property.type) || "Property"}
            </p>

            <h3 className="mt-1 truncate text-lg font-black">
              {displayText(property.title) || "Untitled Property"}
            </h3>

            <p className="mt-1 truncate text-sm text-white/85">
              {[property.location, property.city].map(displayText).filter(Boolean).join(", ") ||
                "Location not added"}
            </p>
          </div>
        </div>
      </div>

      <div className="space-y-4 p-4">
        <div className="flex flex-wrap gap-2 text-xs text-slate-700 dark:text-slate-300">
          {property.bathrooms && (
            <span className="rounded-full bg-slate-100 px-3 py-1 dark:bg-white/10">
              Baths: {displayText(property.bathrooms)}
            </span>
          )}

          {property.area && (
            <span className="rounded-full bg-slate-100 px-3 py-1 dark:bg-white/10">
              {displayText(property.area)}
            </span>
          )}

          {property.status && (
            <span className="rounded-full bg-emerald-50 px-3 py-1 font-bold text-emerald-700 dark:bg-emerald-400/10 dark:text-emerald-200">
              {displayText(property.status)}
            </span>
          )}
        </div>

        <div className="flex items-center justify-between border-t border-slate-100 pt-3 dark:border-white/10">
          <p className="min-w-0 truncate text-sm text-slate-600 dark:text-slate-400">
            {displayText(property.description) || "Property details available on request."}
          </p>

          <span className="ml-3 shrink-0 text-sm font-black text-slate-950 group-hover:text-emerald-700 dark:text-white">
            View {"\u2192"}
          </span>
        </div>
      </div>
    </Link>
  );
}
'@

$page2 = [regex]::Replace(
  $page,
  'function PropertyTileCard\(\{ property \}: \{ property: Property \}\) \{[\s\S]*?\n\}\r?\n\r?\nfunction BasicPropertyCard',
  $newPropertyTileCard + "`r`n`r`nfunction BasicPropertyCard"
)

if ($page2 -eq $page) {
  $warnings += "PropertyTileCard replacement did not match. Desktop tile card may remain unchanged."
} else {
  $page = $page2
}

# ------------------------------------------------------------
# 6. Card density grid:
#    Mobile tiles locked as 3-photo grid.
#    Tablet/Desktop use richer cards; large desktop can show more cards.
# ------------------------------------------------------------

$page = $page.Replace(
  'className="hidden gap-4 md:grid md:grid-cols-2 lg:grid-cols-3"',
  'className="hidden gap-4 md:grid md:grid-cols-2 lg:grid-cols-3 2xl:grid-cols-4"'
)

# ------------------------------------------------------------
# 7. Desktop left rail: keep as desktop/large tablet only.
#    Phone + smaller tablet keep bottom dock.
# ------------------------------------------------------------

$navbar = $navbar.Replace(
  'hidden -translate-y-1/2 rounded-[2rem] border border-white/30 bg-slate-950/82 p-2 shadow-2xl backdrop-blur-xl md:flex md:flex-col md:gap-2',
  'hidden -translate-y-1/2 rounded-[2rem] border border-white/30 bg-slate-950/82 p-2 shadow-2xl backdrop-blur-xl lg:flex lg:flex-col lg:gap-2'
)

$navbar = $navbar.Replace(
  'fixed inset-x-0 bottom-0 z-50 border-t border-white/20 bg-slate-950/92 px-1 py-1 shadow-2xl backdrop-blur-xl md:hidden',
  'fixed inset-x-0 bottom-0 z-50 border-t border-white/20 bg-slate-950/92 px-1 py-1 shadow-2xl backdrop-blur-xl lg:hidden'
)

# ------------------------------------------------------------
# 8. Warnings if needed.
# ------------------------------------------------------------

if ($warnings.Count -gt 0) {
  $warnings | Out-File "$debugDir\patch-shell-doctrine-lock-warnings.txt"
  Write-Host ""
  Write-Host "Warnings saved to:"
  Write-Host "$debugDir\patch-shell-doctrine-lock-warnings.txt"
}

Set-Content -Path $pageFile -Value $page -Encoding UTF8
Set-Content -Path $navbarFile -Value $navbar -Encoding UTF8

Write-Host ""
Write-Host "Shell doctrine lock patch complete."
Write-Host "Updated:"
Write-Host $pageFile
Write-Host $navbarFile
Write-Host ""
Write-Host "Backups saved in:"
Write-Host $backupDir
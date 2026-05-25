$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$pageFile = "$project\app\page.tsx"
$navbarFile = "$project\components\Navbar.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (Test-Path $pageFile) {
  Copy-Item $pageFile "$backupDir\page.before-spacing-mobile-tiles-$timestamp.tsx" -Force
}

if (Test-Path $navbarFile) {
  Copy-Item $navbarFile "$backupDir\Navbar.before-spacing-mobile-tiles-$timestamp.tsx" -Force
}

$page = Get-Content $pageFile -Raw
$navbar = Get-Content $navbarFile -Raw

# ------------------------------------------------------------
# 1. Make navbar visually shorter without resizing icons/buttons.
# ------------------------------------------------------------

$navbar = $navbar.Replace(
  'isScrolled ? "py-2" : "py-4"',
  'isScrolled ? "py-1.5" : "py-2"'
)

# ------------------------------------------------------------
# 2. Move AI shell closer to navbar.
# ------------------------------------------------------------

$page = $page.Replace(
  'fixed inset-x-0 top-[4.65rem] z-40 mx-auto w-full px-3 md:top-[5.7rem] md:px-6',
  'fixed inset-x-0 top-[4.05rem] z-40 mx-auto w-full px-3 md:top-[5rem] md:px-6'
)

# ------------------------------------------------------------
# 3. Slightly lengthen mobile chatbot only.
# Desktop height remains effectively the same.
# ------------------------------------------------------------

$page = $page.Replace(
  'max-h-[calc(100svh-9.25rem)] flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white md:min-h-[calc(100svh-11rem)] md:max-h-[calc(100svh-8rem)]',
  'max-h-[calc(100svh-8.85rem)] flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white md:min-h-[calc(100svh-11rem)] md:max-h-[calc(100svh-8rem)]'
)

$page = $page.Replace(
  'flex min-h-[calc(100svh-18.75rem)] flex-1 overflow-y-auto px-2 py-4 md:min-h-[calc(100svh-20.5rem)] md:px-4',
  'flex min-h-[calc(100svh-18.35rem)] flex-1 overflow-y-auto px-2 py-4 md:min-h-[calc(100svh-20.5rem)] md:px-4'
)

# ------------------------------------------------------------
# 4. Reduce minimized prompt clearance so more listings are visible.
# ------------------------------------------------------------

$page = $page.Replace(
  'className={isChatOpen ? "h-[calc(100svh-4rem)] md:h-[calc(100svh-3.5rem)]" : "h-32 md:h-36"}',
  'className={isChatOpen ? "h-[calc(100svh-4rem)] md:h-[calc(100svh-3.5rem)]" : "h-[7.25rem] md:h-32"}'
)

# ------------------------------------------------------------
# 5. Add mobile Instagram-style photo tile card.
# ------------------------------------------------------------

$photoTileComponent = @'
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

      <div className="absolute inset-0 flex flex-col justify-end bg-slate-950/0 p-2 opacity-0 transition duration-200 group-hover:bg-slate-950/70 group-hover:opacity-100 group-focus:bg-slate-950/70 group-focus:opacity-100 group-active:bg-slate-950/70 group-active:opacity-100">
        <p className="truncate text-[10px] font-black text-white">
          {displayText(property.price) || "Ask"}
        </p>
        <p className="truncate text-[10px] font-bold text-white/85">
          {displayText(property.title) || "Untitled"}
        </p>
        <p className="truncate text-[9px] font-semibold text-white/70">
          {displayText(property.location) || displayText(property.city) || "Location"}
        </p>
      </div>
    </Link>
  );
}

'@

$page = $page.Replace(
  'function BasicPropertyCard({ property }: { property: Property }) {',
  $photoTileComponent + 'function BasicPropertyCard({ property }: { property: Property }) {'
)

# ------------------------------------------------------------
# 6. Desktop Tiles stays as current rich card grid.
# Mobile Tiles becomes 3-photo Instagram grid.
# ------------------------------------------------------------

$oldTileRender = @'
          listingView === "tiles" ? (
            <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
              {visibleProperties.map((property) => (
                <PropertyTileCard key={String(property.id)} property={property} />
              ))}
            </div>
          ) : (
'@

$newTileRender = @'
          listingView === "tiles" ? (
            <>
              <div className="grid grid-cols-3 gap-[2px] md:hidden">
                {visibleProperties.map((property) => (
                  <PropertyPhotoTileCard key={String(property.id)} property={property} />
                ))}
              </div>

              <div className="hidden gap-4 md:grid md:grid-cols-2 lg:grid-cols-3">
                {visibleProperties.map((property) => (
                  <PropertyTileCard key={String(property.id)} property={property} />
                ))}
              </div>
            </>
          ) : (
'@

$page = $page.Replace($oldTileRender, $newTileRender)

Set-Content -Path $pageFile -Value $page -Encoding UTF8
Set-Content -Path $navbarFile -Value $navbar -Encoding UTF8

Write-Host ""
Write-Host "Spacing + mobile tiles patch complete."
Write-Host "Updated:"
Write-Host $pageFile
Write-Host $navbarFile
Write-Host ""
Write-Host "Backups saved in:"
Write-Host $backupDir
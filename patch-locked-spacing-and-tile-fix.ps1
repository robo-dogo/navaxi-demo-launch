$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$pageFile = "$project\app\page.tsx"
$navbarFile = "$project\components\Navbar.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (Test-Path $pageFile) {
  Copy-Item $pageFile "$backupDir\page.before-locked-spacing-tile-fix-$timestamp.tsx" -Force
}

if (Test-Path $navbarFile) {
  Copy-Item $navbarFile "$backupDir\Navbar.before-locked-spacing-tile-fix-$timestamp.tsx" -Force
}

$page = Get-Content $pageFile -Raw
$navbar = Get-Content $navbarFile -Raw

# ------------------------------------------------------------
# 1. Desktop navbar spacing should match the locked mobile feel.
#    Keep icon/button sizes; shave container padding only.
# ------------------------------------------------------------

$navbar = $navbar.Replace(
  'isScrolled ? "py-1" : "py-1.5"',
  'isScrolled ? "py-0.5" : "py-1"'
)

# ------------------------------------------------------------
# 2. Move chatbot shell up slightly.
# ------------------------------------------------------------

$page = $page.Replace(
  'fixed inset-x-0 top-[3.75rem] z-40 mx-auto w-full px-3 md:top-[4.65rem] md:px-6',
  'fixed inset-x-0 top-[3.55rem] z-40 mx-auto w-full px-3 md:top-[4.45rem] md:px-6'
)

# ------------------------------------------------------------
# 3. Stretch chatbot bottom slightly and add breathing room
#    between AI button and illuminated border.
# ------------------------------------------------------------

$page = $page.Replace(
  'max-h-[calc(100svh-8.85rem)] flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white md:min-h-[calc(100svh-11rem)] md:max-h-[calc(100svh-8rem)]',
  'max-h-[calc(100svh-8.35rem)] flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white md:min-h-[calc(100svh-10.65rem)] md:max-h-[calc(100svh-7.55rem)]'
)

$page = $page.Replace(
  'flex min-h-[calc(100svh-18.35rem)] flex-1 overflow-y-auto px-2 py-4 md:min-h-[calc(100svh-20.5rem)] md:px-4',
  'flex min-h-[calc(100svh-18rem)] flex-1 overflow-y-auto px-2 py-4 md:min-h-[calc(100svh-20rem)] md:px-4'
)

$page = $page.Replace(
  'className="grid grid-cols-[1fr_auto_1fr] items-center gap-2 px-1 pt-2"',
  'className="grid grid-cols-[1fr_auto_1fr] items-center gap-2 px-1 pb-1.5 pt-3"'
)

# ------------------------------------------------------------
# 4. Ensure amenity helper exists.
# ------------------------------------------------------------

if ($page -notmatch 'function amenityBadgeLabel') {
  $helper = @'
function amenityBadgeLabel(amenity: string) {
  const clean = amenity.toLowerCase();

  if (clean.includes("wifi")) return "Wi";
  if (clean.includes("parking")) return "P";
  if (clean.includes("ac")) return "AC";
  if (clean.includes("lift")) return "L";
  if (clean.includes("security")) return "Sec";
  if (clean.includes("cctv")) return "Cam";
  if (clean.includes("backup")) return "Pow";
  if (clean.includes("water")) return "Wat";
  if (clean.includes("kitchen")) return "Kit";
  if (clean.includes("machine")) return "Wash";
  if (clean.includes("fridge")) return "Fr";
  if (clean.includes("gym")) return "Gym";
  if (clean.includes("pool")) return "Pool";
  if (clean.includes("garden")) return "Grd";
  if (clean.includes("housekeeping")) return "HK";
  if (clean.includes("laundry")) return "Lau";

  return amenity.slice(0, 3);
}

'@

  $page = $page.Replace(
    'function PropertyPhotoTileCard({ property }: { property: Property }) {',
    $helper + 'function PropertyPhotoTileCard({ property }: { property: Property }) {'
  )
}

# ------------------------------------------------------------
# 5. Force-fix desktop PropertyTileCard.
# ------------------------------------------------------------

$newPropertyTileCard = @'
function PropertyTileCard({ property }: { property: Property }) {
  const amenities = Array.isArray(property.amenities)
    ? property.amenities.map(displayText).filter(Boolean)
    : [];

  const shownAmenities = amenities.slice(0, 10);
  const hasMoreAmenities = amenities.length > shownAmenities.length;

  const facts = [
    property.type ? displayText(property.type) : "",
    property.purpose ? displayText(property.purpose) : "",
    property.bathrooms ? `${displayText(property.bathrooms)} Baths` : "",
    property.area ? displayText(property.area) : "",
    property.status ? displayText(property.status) : "",
    property.furnishingStatus ? displayText(property.furnishingStatus) : "",
  ].filter(Boolean);

  return (
    <Link
      href={`/property/${property.id}`}
      className="group relative block h-80 overflow-hidden rounded-3xl border border-slate-200 bg-slate-900 shadow-sm transition hover:-translate-y-1 hover:shadow-xl dark:border-white/10"
    >
      <img
        src={normalizeImageSrc(property.image)}
        alt={displayText(property.title) || "Property image"}
        className="h-full w-full object-cover transition duration-500 group-hover:scale-105"
      />

      <div className="absolute inset-0 bg-gradient-to-t from-slate-950/85 via-slate-950/15 to-slate-950/20" />

      {property.isVerified && (
        <span className="absolute left-4 top-4 rounded-full bg-white/90 px-3 py-1 text-xs font-black text-slate-950 shadow-sm backdrop-blur">
          Verified
        </span>
      )}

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

      <div className="absolute inset-x-0 bottom-0 p-4">
        <p className="truncate rounded-full bg-slate-950/60 px-3 py-2 text-sm font-black text-white backdrop-blur">
          {[property.location, property.city].map(displayText).filter(Boolean).join(", ") ||
            "Location not added"}
        </p>
      </div>

      <div className="absolute inset-x-3 bottom-14 max-h-[12rem] translate-y-3 rounded-3xl border border-white/10 bg-slate-950/82 p-4 opacity-0 shadow-2xl backdrop-blur-xl transition duration-300 group-hover:translate-y-0 group-hover:opacity-100 group-focus-within:translate-y-0 group-focus-within:opacity-100">
        <h3 className="truncate text-lg font-black text-white">
          {displayText(property.title) || "Untitled Property"}
        </h3>

        <div className="mt-3 flex flex-wrap gap-2">
          {facts.slice(0, 6).map((fact) => (
            <span
              key={fact}
              className="rounded-full bg-white/10 px-2.5 py-1 text-[10px] font-black text-white ring-1 ring-white/10"
            >
              {fact}
            </span>
          ))}
        </div>

        {shownAmenities.length > 0 && (
          <div className="mt-3 flex flex-wrap gap-1.5">
            {shownAmenities.map((amenity) => (
              <span
                key={amenity}
                title={amenity}
                className="grid h-7 min-w-7 place-items-center rounded-full bg-white px-2 text-[9px] font-black text-slate-950"
              >
                {amenityBadgeLabel(amenity)}
              </span>
            ))}

            {hasMoreAmenities && (
              <span className="grid h-7 min-w-7 place-items-center rounded-full bg-white/15 px-2 text-[10px] font-black text-white">
                ...
              </span>
            )}
          </div>
        )}
      </div>
    </Link>
  );
}
'@

$page = [regex]::Replace(
  $page,
  'function PropertyTileCard\(\{ property \}: \{ property: Property \}\) \{[\s\S]*?\n\}\r?\n\r?\nfunction BasicPropertyCard',
  $newPropertyTileCard + "`r`n`r`nfunction BasicPropertyCard"
)

# ------------------------------------------------------------
# 6. If regex failed because file got structurally odd,
#    write a debug note for upload.
# ------------------------------------------------------------

if ($page -notmatch 'bottom-14 max-h-\[12rem\]') {
  $debug = "$project\debug-output\tile-card-replace-warning.txt"
  "WARNING: PropertyTileCard replacement may not have applied cleanly. Upload app/page.tsx or this warning." | Out-File $debug
  Write-Host "Warning saved to:"
  Write-Host $debug
}

Set-Content -Path $pageFile -Value $page -Encoding UTF8
Set-Content -Path $navbarFile -Value $navbar -Encoding UTF8

Write-Host ""
Write-Host "Locked spacing + tile fix patch complete."
Write-Host "Updated:"
Write-Host $pageFile
Write-Host $navbarFile
Write-Host ""
Write-Host "Backups saved in:"
Write-Host $backupDir
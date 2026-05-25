$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$pageFile = "$project\app\page.tsx"
$navbarFile = "$project\components\Navbar.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (Test-Path $pageFile) {
  Copy-Item $pageFile "$backupDir\page.before-final-homepage-polish-$timestamp.tsx" -Force
}

if (Test-Path $navbarFile) {
  Copy-Item $navbarFile "$backupDir\Navbar.before-final-homepage-polish-$timestamp.tsx" -Force
}

$page = Get-Content $pageFile -Raw
$navbar = Get-Content $navbarFile -Raw

# ------------------------------------------------------------
# NAVBAR POLISH
# ------------------------------------------------------------

# Shave another small amount of vertical spacing without changing icon/button size.
$navbar = $navbar.Replace(
  'isScrolled ? "py-1.5" : "py-2"',
  'isScrolled ? "py-1" : "py-1.5"'
)

# Remove separate desktop Home pill if present; brand/home icon remains the home/origin.
$navbar = [regex]::Replace(
  $navbar,
  '\s*<Link\s+href="/"\s+onClick=\{\(\) => setMenuOpen\(false\)\}\s+className="hidden rounded-full bg-slate-950 px-4 py-2 text-sm font-black text-white shadow-sm transition hover:bg-slate-800 dark:bg-white dark:text-slate-950 md:inline-flex"\s*>\s*Home\s*</Link>',
  ''
)

# Mobile controls: City + List + Menu, not Home + List + Menu.
$navbar = $navbar.Replace(
  @'
            <Link
              href="/"
              onClick={() => setMenuOpen(false)}
              className="rounded-full bg-slate-950 px-3 py-2 text-xs font-black text-white shadow-sm transition hover:bg-slate-800 dark:bg-white dark:text-slate-950"
            >
              Home
            </Link>
'@,
  @'
            <button
              type="button"
              className="rounded-full bg-slate-950 px-3 py-2 text-xs font-black text-white shadow-sm transition hover:bg-slate-800 dark:bg-white dark:text-slate-950"
            >
              Goa
            </button>
'@
)

# ------------------------------------------------------------
# PAGE SPACING / AI TOGGLE LABEL
# ------------------------------------------------------------

# Move AI shell closer to the transparent navbar.
$page = $page.Replace(
  'fixed inset-x-0 top-[4.05rem] z-40 mx-auto w-full px-3 md:top-[5rem] md:px-6',
  'fixed inset-x-0 top-[3.75rem] z-40 mx-auto w-full px-3 md:top-[4.65rem] md:px-6'
)

# AI minimized label to standby.
$page = $page.Replace('AI Minimized', 'AI on standby')

# Slightly reduce minimized spacer so listings show sooner.
$page = $page.Replace(
  'className={isChatOpen ? "h-[calc(100svh-4rem)] md:h-[calc(100svh-3.5rem)]" : "h-[7.25rem] md:h-32"}',
  'className={isChatOpen ? "h-[calc(100svh-4rem)] md:h-[calc(100svh-3.5rem)]" : "h-[6.75rem] md:h-28"}'
)

# ------------------------------------------------------------
# ADD AMENITY ICON HELPER
# ------------------------------------------------------------

$amenityHelper = @'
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
  $amenityHelper + 'function PropertyPhotoTileCard({ property }: { property: Property }) {'
)

# ------------------------------------------------------------
# REPLACE DESKTOP TILE CARD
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

      <div className="absolute inset-0 bg-gradient-to-t from-slate-950/80 via-slate-950/10 to-slate-950/20" />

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
        <p className="truncate rounded-full bg-slate-950/55 px-3 py-2 text-sm font-black text-white backdrop-blur">
          {[property.location, property.city].map(displayText).filter(Boolean).join(", ") ||
            "Location not added"}
        </p>
      </div>

      <div className="absolute inset-x-3 bottom-14 max-h-[11.5rem] translate-y-3 rounded-3xl border border-white/10 bg-slate-950/78 p-4 opacity-0 shadow-2xl backdrop-blur-xl transition duration-300 group-hover:translate-y-0 group-hover:opacity-100 group-focus-within:translate-y-0 group-focus-within:opacity-100">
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
# REPLACE BASIC CARD WITH SOCIAL-FEED STYLE REGULAR CARD
# ------------------------------------------------------------

$newBasicPropertyCard = @'
function BasicPropertyCard({ property }: { property: Property }) {
  return (
    <Link
      href={`/property/${property.id}`}
      className="mx-auto block w-full max-w-xl overflow-hidden rounded-3xl border border-slate-200 bg-white shadow-sm transition hover:shadow-lg dark:border-white/10 dark:bg-white/5"
    >
      <div className="relative h-[22rem] overflow-hidden bg-slate-100 sm:h-[26rem]">
        <img
          src={normalizeImageSrc(property.image)}
          alt={displayText(property.title) || "Property image"}
          className="h-full w-full object-cover"
        />

        {property.isVerified && (
          <span className="absolute left-4 top-4 rounded-full bg-white/90 px-3 py-1 text-xs font-black text-slate-950 shadow-sm backdrop-blur">
            Verified
          </span>
        )}
      </div>

      <div className="space-y-4 p-5">
        <div className="flex items-start justify-between gap-3">
          <div className="min-w-0">
            <p className="text-xs font-black uppercase tracking-[0.18em] text-slate-500 dark:text-slate-400">
              {displayText(property.type) || "Property"}
            </p>

            <h3 className="mt-1 text-xl font-black text-slate-950 dark:text-white">
              {displayText(property.title) || "Untitled Property"}
            </h3>

            <p className="mt-1 text-sm font-semibold text-slate-600 dark:text-slate-300">
              {[property.location, property.city].map(displayText).filter(Boolean).join(", ") ||
                "Location not added"}
            </p>
          </div>

          <p className="shrink-0 rounded-full bg-slate-950 px-3 py-2 text-sm font-black text-white dark:bg-white dark:text-slate-950">
            {displayText(property.price) || "Ask"}
          </p>
        </div>

        <div className="flex flex-wrap gap-2 text-xs text-slate-700 dark:text-slate-300">
          {property.bedrooms && (
            <span className="rounded-full bg-slate-100 px-3 py-1 dark:bg-white/10">
              {displayText(property.bedrooms)} Beds
            </span>
          )}

          {property.bathrooms && (
            <span className="rounded-full bg-slate-100 px-3 py-1 dark:bg-white/10">
              {displayText(property.bathrooms)} Baths
            </span>
          )}

          {property.area && (
            <span className="rounded-full bg-slate-100 px-3 py-1 dark:bg-white/10">
              {displayText(property.area)}
            </span>
          )}

          {property.status && (
            <span className="rounded-full bg-emerald-50 px-3 py-1 font-black text-emerald-700 dark:bg-emerald-400/10 dark:text-emerald-200">
              {displayText(property.status)}
            </span>
          )}
        </div>

        <div className="flex items-center justify-between border-t border-slate-100 pt-3 dark:border-white/10">
          <p className="text-sm font-semibold text-slate-500 dark:text-slate-400">
            Tap to view full property page
          </p>

          <span className="text-sm font-black text-slate-950 dark:text-white">
            View {"\u2192"}
          </span>
        </div>
      </div>
    </Link>
  );
}
'@

$page = [regex]::Replace(
  $page,
  'function BasicPropertyCard\(\{ property \}: \{ property: Property \}\) \{[\s\S]*?\n\}\r?\n\r?\nexport default function HomePage',
  $newBasicPropertyCard + "`r`n`r`nexport default function HomePage"
)

# ------------------------------------------------------------
# MOVE VIEW SWITCH LEFT
# ------------------------------------------------------------

$page = $page.Replace(
  '        <div className="mb-4 flex justify-end">',
  '        <div className="mb-4 flex justify-start">'
)

# ------------------------------------------------------------
# REMOVE VISIBLE CONTACT BLOCK, KEEP HIDDEN ANCHOR
# ------------------------------------------------------------

$page = [regex]::Replace(
  $page,
  '\s*<section id="contact" className="mx-auto max-w-7xl scroll-mt-28 px-4 pb-20 md:px-6">[\s\S]*?</section>\s*</main>',
  "`r`n      <span id=`"contact`" className=`"block h-0 scroll-mt-28`" />`r`n    </main>"
)

Set-Content -Path $pageFile -Value $page -Encoding UTF8
Set-Content -Path $navbarFile -Value $navbar -Encoding UTF8

Write-Host ""
Write-Host "Final homepage polish patch complete."
Write-Host "Updated:"
Write-Host $pageFile
Write-Host $navbarFile
Write-Host ""
Write-Host "Backups saved in:"
Write-Host $backupDir
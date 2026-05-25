$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.city-filter-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

if ($text -like "*selectedCity, setSelectedCity*") {
  Write-Host "City filter state already exists. Patch may already be applied."
  exit 0
}

# 1. Add city state near demoListings state.
$oldState = @'
  const [demoListingSuccess, setDemoListingSuccess] = useState("");
'@

$newState = @'
  const [demoListingSuccess, setDemoListingSuccess] = useState("");
  const [selectedCity, setSelectedCity] = useState("All Cities");
  const [isCitySelectorOpen, setIsCitySelectorOpen] = useState(false);
'@

if ($text -notlike "*const [demoListingSuccess, setDemoListingSuccess]*") {
  throw "Could not find demoListingSuccess state. Patch stopped safely."
}

$text = $text.Replace($oldState, $newState)

# 2. Replace combinedProperties block with city-aware derived data.
$oldCombined = @'
  const combinedProperties = [...mergeShellDisplayListings(centralListings, demoListings), ...demoListings, ...shellProperties];
'@

if ($text -notlike "*mergeShellDisplayListings(centralListings, demoListings)*") {
  $oldCombined = @'
  const combinedProperties = [...demoListings, ...shellProperties];
'@
}

$newCombined = @'
  const combinedProperties = [...mergeShellDisplayListings(centralListings, demoListings), ...demoListings, ...shellProperties];

  const availableCities = Array.from(
    new Set(
      combinedProperties
        .map((property) => safeText(property.city) || safeText(property.location))
        .map((city) => city.trim())
        .filter(Boolean)
    )
  ).sort((a, b) => a.localeCompare(b));

  const visibleProperties =
    selectedCity === "All Cities"
      ? combinedProperties
      : combinedProperties.filter((property) => {
          const city = safeText(property.city).toLowerCase();
          const location = safeText(property.location).toLowerCase();
          const selected = selectedCity.toLowerCase();

          return city.includes(selected) || location.includes(selected);
        });
'@

if ($text -notlike "*const combinedProperties =*") {
  throw "Could not find combinedProperties line. Patch stopped safely."
}

$text = $text.Replace($oldCombined, $newCombined)

# 3. Add renderCitySelector function before Basic View renderer.
$anchor = @'
  function renderBrowseBasicView(surface: "chatbot" | "regular" = "chatbot") {
'@

$cityFunction = @'
  function renderCitySelector(surface: "chatbot" | "regular" = "chatbot") {
    const shellMode = surface === "chatbot";

    return (
      <div
        className={`rounded-[1.25rem] ${
          shellMode
            ? "bg-white/8 p-3 text-white ring-1 ring-white/10"
            : "bg-white p-4 text-slate-950 shadow-sm ring-1 ring-slate-200"
        }`}
      >
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div>
            <p
              className={`text-[10px] font-black uppercase tracking-[0.2em] ${
                shellMode ? "text-emerald-200" : "text-emerald-600"
              }`}
            >
              City Selector
            </p>
            <p
              className={`mt-1 text-sm font-black ${
                shellMode ? "text-white" : "text-slate-950"
              }`}
            >
              {selectedCity === "All Cities" ? "Showing all cities" : `Showing ${selectedCity}`}
            </p>
            <p
              className={`mt-1 text-xs font-bold ${
                shellMode ? "text-white/50" : "text-slate-500"
              }`}
            >
              {visibleProperties.length} visible listing{visibleProperties.length === 1 ? "" : "s"}
            </p>
          </div>

          <button
            type="button"
            onClick={() => setIsCitySelectorOpen((current) => !current)}
            className={`rounded-full px-3 py-2 text-xs font-black transition active:scale-95 ${
              shellMode
                ? "bg-emerald-300 text-slate-950"
                : "bg-slate-950 text-white"
            }`}
          >
            {isCitySelectorOpen ? "Hide Cities" : "Choose City"}
          </button>
        </div>

        {isCitySelectorOpen && (
          <div className="mt-3 flex max-h-36 flex-wrap gap-2 overflow-y-auto pr-1">
            {["All Cities", ...availableCities].map((city) => {
              const active = selectedCity === city;

              return (
                <button
                  key={city}
                  type="button"
                  onClick={() => {
                    setSelectedCity(city);
                    setIsCitySelectorOpen(false);
                  }}
                  className={`rounded-full px-3 py-2 text-[11px] font-black transition active:scale-95 ${
                    active
                      ? "bg-emerald-300 text-slate-950"
                      : shellMode
                        ? "bg-white/10 text-white hover:bg-white/15"
                        : "bg-slate-100 text-slate-700 hover:bg-slate-200"
                  }`}
                >
                  {city}
                </button>
              );
            })}
          </div>
        )}
      </div>
    );
  }

'@

if ($text -notlike "*function renderBrowseBasicView*") {
  throw "Could not find renderBrowseBasicView. Patch stopped safely."
}

$text = $text.Replace($anchor, $cityFunction + $anchor)

# 4. Make Basic View use filtered properties and show selector.
$text = $text.Replace(
  '<div className={`${surface === "regular" ? "grid gap-12 px-0 pb-12" : "grid gap-5 pb-4"}`}>',
  '<div className={`${surface === "regular" ? "grid gap-12 px-0 pb-12" : "grid gap-5 pb-4"}`}>`r`n          {renderCitySelector(surface)}'
)

$text = $text.Replace(
  "{combinedProperties.slice(0, 12).map((property, index) => {",
  "{visibleProperties.slice(0, 12).map((property, index) => {"
)

# 5. Add selector to photo grid Browse and make grid use filtered properties.
$gridHeaderAnchor = @'
        <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
'@

$gridSelectorInsert = @'
        <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
          <div className="mb-2">
            {renderCitySelector("chatbot")}
          </div>
'@

if ($text -like "*Instagram-style property grid*" -and $text -like "*navaxi-mobile-edge-photo-grid*") {
  $text = $text.Replace($gridHeaderAnchor, $gridSelectorInsert)
}

$text = $text.Replace(
  "{combinedProperties.slice(0, 20).map((property) => {",
  "{visibleProperties.slice(0, 20).map((property) => {"
)

# 6. Update helper text.
$text = $text.Replace(
  "Central shared listings and local demo listings appear first. Tap a tile to open Detail.",
  "Central shared listings, local demo listings, and city filtering work together. Tap a tile to open Detail."
)

Set-Content -Path $file -Value $text -Encoding UTF8

Write-Host "Patched shellpage city selector/filter."
Write-Host "Backup created:"
Write-Host $backup
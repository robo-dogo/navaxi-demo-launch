$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.city-selector-visible-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

# 1. Add dedicated shell city state.
if ($text -notlike '*selectedShellCity, setSelectedShellCity*') {
  $oldState = '  const [demoListingSuccess, setDemoListingSuccess] = useState("");'

  $newState = @'
  const [demoListingSuccess, setDemoListingSuccess] = useState("");
  const [selectedShellCity, setSelectedShellCity] = useState("All Cities");
  const [isShellCitySelectorOpen, setIsShellCitySelectorOpen] = useState(false);
'@

  if ($text -notlike "*$oldState*") {
    throw "Could not find demoListingSuccess state. Patch stopped safely."
  }

  $text = $text.Replace($oldState, $newState)
}

# 2. Add supported city/filter derived data after combinedProperties.
if ($text -notlike '*const shellVisibleProperties =*') {
  $combinedPattern = '  const combinedProperties = .+?;'
  $combinedMatch = [regex]::Match($text, $combinedPattern)

  if (-not $combinedMatch.Success) {
    throw "Could not find combinedProperties line. Patch stopped safely."
  }

  $derivedBlock = @'

  const supportedShellCities = [
    "Jamshedpur",
    "Bistupur",
    "Sakchi",
    "Mango",
    "Adityapur",
    "Ranchi",
  ];

  const listingCitiesFromFeed = combinedProperties
    .map((property) => safeText(property.city) || safeText(property.location))
    .map((city) => city.trim())
    .filter(Boolean);

  const shellCityOptions = [
    "All Cities",
    ...Array.from(new Set([...supportedShellCities, ...listingCitiesFromFeed])),
  ];

  function shellCityMatch(property: ShellProperty, city: string) {
    const selected = city.toLowerCase();
    const propertyCity = safeText(property.city).toLowerCase();
    const propertyLocation = safeText(property.location).toLowerCase();

    return propertyCity.includes(selected) || propertyLocation.includes(selected);
  }

  function shellCityCount(city: string) {
    if (city === "All Cities") return combinedProperties.length;

    return combinedProperties.filter((property) => shellCityMatch(property, city)).length;
  }

  const shellVisibleProperties =
    selectedShellCity === "All Cities"
      ? combinedProperties
      : combinedProperties.filter((property) => shellCityMatch(property, selectedShellCity));
'@

  $insertAt = $combinedMatch.Index + $combinedMatch.Length
  $text = $text.Insert($insertAt, $derivedBlock)
}

# 3. Add visible city selector renderer inside the component.
if ($text -notlike '*function renderShellCitySelector*') {
  $anchor = '  function openMode(mode: ShellMode) {'

  if ($text -notlike "*$anchor*") {
    throw "Could not find openMode function. Patch stopped safely."
  }

  $citySelectorFunction = @'
  function renderShellCitySelector(surface: "chatbot" | "regular" = "chatbot") {
    const isChatbotSurface = surface === "chatbot";

    return (
      <div
        className={`mb-2 rounded-[1.25rem] ${
          isChatbotSurface
            ? "bg-white/8 p-3 text-white ring-1 ring-white/10"
            : "bg-white p-4 text-slate-950 shadow-sm ring-1 ring-slate-200"
        }`}
      >
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div>
            <p
              className={`text-[10px] font-black uppercase tracking-[0.2em] ${
                isChatbotSurface ? "text-emerald-200" : "text-emerald-600"
              }`}
            >
              City Selector
            </p>

            <p
              className={`mt-1 text-sm font-black ${
                isChatbotSurface ? "text-white" : "text-slate-950"
              }`}
            >
              {selectedShellCity === "All Cities"
                ? "Showing all supported cities"
                : `Showing ${selectedShellCity}`}
            </p>

            <p
              className={`mt-1 text-xs font-bold ${
                isChatbotSurface ? "text-white/50" : "text-slate-500"
              }`}
            >
              {shellVisibleProperties.length} visible listing{shellVisibleProperties.length === 1 ? "" : "s"}
            </p>
          </div>

          <button
            type="button"
            onClick={() => setIsShellCitySelectorOpen((current) => !current)}
            className={`rounded-full px-3 py-2 text-xs font-black transition active:scale-95 ${
              isChatbotSurface
                ? "bg-emerald-300 text-slate-950"
                : "bg-slate-950 text-white"
            }`}
          >
            {isShellCitySelectorOpen ? "Hide Cities" : "Choose City"}
          </button>
        </div>

        {isShellCitySelectorOpen && (
          <div className="mt-3 flex max-h-44 flex-wrap gap-2 overflow-y-auto pr-1">
            {shellCityOptions.map((city) => {
              const active = selectedShellCity === city;
              const count = shellCityCount(city);

              return (
                <button
                  key={city}
                  type="button"
                  onClick={() => {
                    setSelectedShellCity(city);
                    setIsShellCitySelectorOpen(false);
                  }}
                  className={`rounded-full px-3 py-2 text-[11px] font-black transition active:scale-95 ${
                    active
                      ? "bg-emerald-300 text-slate-950"
                      : isChatbotSurface
                        ? "bg-white/10 text-white hover:bg-white/15"
                        : "bg-slate-100 text-slate-700 hover:bg-slate-200"
                  } ${count === 0 && city !== "All Cities" ? "opacity-50" : ""}`}
                >
                  {city} ({count})
                </button>
              );
            })}
          </div>
        )}
      </div>
    );
  }

'@

  $text = $text.Replace($anchor, $citySelectorFunction + $anchor)
}

# 4. Make Browse/Grid and Basic use filtered properties.
$text = $text.Replace(
  "{combinedProperties.slice(0, 20).map((property) => {",
  "{shellVisibleProperties.slice(0, 20).map((property) => {"
)

$text = $text.Replace(
  "{visibleProperties.slice(0, 20).map((property) => {",
  "{shellVisibleProperties.slice(0, 20).map((property) => {"
)

$text = $text.Replace(
  "{combinedProperties.slice(0, 12).map((property, index) => {",
  "{shellVisibleProperties.slice(0, 12).map((property, index) => {"
)

$text = $text.Replace(
  "{visibleProperties.slice(0, 12).map((property, index) => {",
  "{shellVisibleProperties.slice(0, 12).map((property, index) => {"
)

# 5. Insert visible selector directly before the photo grid.
$gridMarker = '<div className="navaxi-mobile-edge-photo-grid grid grid-cols-3 gap-[2px] sm:gap-[6px] lg:grid-cols-5 lg:gap-2">'

if ($text -like "*$gridMarker*" -and $text -notlike '*{renderShellCitySelector("chatbot")}*') {
  $text = $text.Replace(
    $gridMarker,
    '{renderShellCitySelector("chatbot")}' + "`r`n`r`n          " + $gridMarker
  )
}

# 6. Insert visible selector into Basic View if not already present there.
$basicGridMarker = '<div className={`${surface === "regular" ? "grid gap-12 px-0 pb-12" : "grid gap-5 pb-4"}`}>'

if ($text -like "*$basicGridMarker*" -and $text -notlike '*{renderShellCitySelector(surface)}*') {
  $text = $text.Replace(
    $basicGridMarker,
    $basicGridMarker + "`r`n          {renderShellCitySelector(surface)}"
  )
}

# 7. Update helper text.
$text = $text.Replace(
  "Central shared listings, local demo listings, and city filtering work together. Tap a tile to open Detail.",
  "Central shared listings, local demo listings, and supported city filtering work together. Tap a tile to open Detail."
)

$text = $text.Replace(
  "Demo listings appear first. Tap a tile to open Detail.",
  "Central shared listings, local demo listings, and supported city filtering work together. Tap a tile to open Detail."
)

Set-Content -Path $file -Value $text -Encoding UTF8

Write-Host "Patched visible shellpage city selector."
Write-Host "Backup created:"
Write-Host $backup
Write-Host ""
Write-Host "Supported city model:"
Write-Host "City selector shows supported cities first, plus cities found from active listings."
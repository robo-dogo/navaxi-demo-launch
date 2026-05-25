$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.city-area-selector-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

# 1. Add area selector state safely.
if ($text -notlike '*selectedArea, setSelectedArea*') {
  if ($text -like '*const [isCitySelectorOpen, setIsCitySelectorOpen] = useState(false);*') {
    $text = $text.Replace(
      '  const [isCitySelectorOpen, setIsCitySelectorOpen] = useState(false);',
      @'
  const [isCitySelectorOpen, setIsCitySelectorOpen] = useState(false);
  const [selectedArea, setSelectedArea] = useState("All Areas");
  const [isAreaSelectorOpen, setIsAreaSelectorOpen] = useState(false);
'@
    )
  } elseif ($text -like '*const [selectedCity, setSelectedCity] = useState("All Cities");*') {
    $text = $text.Replace(
      '  const [selectedCity, setSelectedCity] = useState("All Cities");',
      @'
  const [selectedCity, setSelectedCity] = useState("All Cities");
  const [isCitySelectorOpen, setIsCitySelectorOpen] = useState(false);
  const [selectedArea, setSelectedArea] = useState("All Areas");
  const [isAreaSelectorOpen, setIsAreaSelectorOpen] = useState(false);
'@
    )
  } else {
    throw "Could not find selectedCity/isCitySelectorOpen state. Patch stopped safely."
  }
}

# 2. Add city/area derived model after the existing visibleProperties block.
if ($text -notlike '*const shellVisibleProperties =*') {
  $pattern = '(?s)(  const visibleProperties =.*?;\s*)\r?\n  const selectedProperty ='

  if (-not [regex]::IsMatch($text, $pattern)) {
    throw "Could not find visibleProperties block before selectedProperty. Patch stopped safely."
  }

  $locationModel = @'

  const supportedIndianCityGroups = [
    {
      state: "Jharkhand",
      city: "Jamshedpur",
      areas: ["Sakchi", "Bistupur", "Mango", "Adityapur"],
    },
    {
      state: "Jharkhand",
      city: "Ranchi",
      areas: [],
    },
    {
      state: "Delhi",
      city: "Delhi",
      areas: [],
    },
    {
      state: "Maharashtra",
      city: "Mumbai",
      areas: [],
    },
    {
      state: "Karnataka",
      city: "Bengaluru",
      areas: [],
    },
    {
      state: "West Bengal",
      city: "Kolkata",
      areas: [],
    },
  ];

  const knownAreaNames = new Set(
    supportedIndianCityGroups
      .flatMap((group) => group.areas)
      .map((area) => area.toLowerCase())
  );

  const listingCitiesFromFeed = combinedProperties
    .map((property) => safeText(property.city).trim())
    .filter(Boolean)
    .filter((city) => !knownAreaNames.has(city.toLowerCase()));

  const cityOptions = [
    "All Cities",
    ...Array.from(
      new Set([
        ...supportedIndianCityGroups.map((group) => group.city),
        ...listingCitiesFromFeed,
      ])
    ),
  ];

  const selectedCityGroup = supportedIndianCityGroups.find(
    (group) => group.city === selectedCity
  );

  function propertyLocationText(property: ShellProperty) {
    return `${safeText(property.city)} ${safeText(property.location)} ${safeText(
      property.title
    )}`.toLowerCase();
  }

  function propertyMatchesCity(property: ShellProperty, city: string) {
    if (city === "All Cities") return true;

    const text = propertyLocationText(property);
    const cityGroup = supportedIndianCityGroups.find((group) => group.city === city);

    if (text.includes(city.toLowerCase())) return true;

    if (cityGroup) {
      return cityGroup.areas.some((area) => text.includes(area.toLowerCase()));
    }

    return false;
  }

  const cityFilteredProperties =
    selectedCity === "All Cities"
      ? combinedProperties
      : combinedProperties.filter((property) => propertyMatchesCity(property, selectedCity));

  const detectedAreasForSelectedCity =
    selectedCity === "All Cities"
      ? []
      : (selectedCityGroup?.areas || []).filter((area) =>
          combinedProperties.some((property) =>
            propertyLocationText(property).includes(area.toLowerCase())
          )
        );

  const areaOptions =
    selectedCity === "All Cities"
      ? []
      : [
          "All Areas",
          ...Array.from(
            new Set([...(selectedCityGroup?.areas || []), ...detectedAreasForSelectedCity])
          ),
        ];

  function propertyMatchesArea(property: ShellProperty, area: string) {
    if (area === "All Areas") return true;

    return propertyLocationText(property).includes(area.toLowerCase());
  }

  const shellVisibleProperties =
    selectedCity === "All Cities" || selectedArea === "All Areas"
      ? cityFilteredProperties
      : cityFilteredProperties.filter((property) => propertyMatchesArea(property, selectedArea));

  function cityListingCount(city: string) {
    if (city === "All Cities") return combinedProperties.length;

    return combinedProperties.filter((property) => propertyMatchesCity(property, city)).length;
  }

  function areaListingCount(area: string) {
    if (area === "All Areas") return cityFilteredProperties.length;

    return cityFilteredProperties.filter((property) => propertyMatchesArea(property, area)).length;
  }

'@

  $text = [regex]::Replace(
    $text,
    $pattern,
    ('$1' + $locationModel + "`r`n  const selectedProperty ="),
    1
  )
}

# 3. Add new visible Location Selector renderer. Leave old renderCitySelector unused.
if ($text -notlike '*function renderLocationSelector*') {
  $anchor = '  function openMode(mode: ShellMode) {'

  if ($text -notlike "*$anchor*") {
    throw "Could not find openMode anchor. Patch stopped safely."
  }

  $selectorFunction = @'
  function renderLocationSelector(surface: "chatbot" | "regular" = "chatbot") {
    const isChatbotSurface = surface === "chatbot";
    const selectedCityCount = cityListingCount(selectedCity);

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
              {selectedCity === "All Cities"
                ? "Showing all supported cities"
                : `Showing ${selectedCity}`}
            </p>

            <p
              className={`mt-1 text-xs font-bold ${
                isChatbotSurface ? "text-white/50" : "text-slate-500"
              }`}
            >
              {shellVisibleProperties.length} visible listing{shellVisibleProperties.length === 1 ? "" : "s"}
              {selectedCity !== "All Cities" ? ` · ${selectedCityCount} in ${selectedCity}` : ""}
            </p>
          </div>

          <button
            type="button"
            onClick={() => setIsCitySelectorOpen((current) => !current)}
            className={`rounded-full px-3 py-2 text-xs font-black transition active:scale-95 ${
              isChatbotSurface
                ? "bg-emerald-300 text-slate-950"
                : "bg-slate-950 text-white"
            }`}
          >
            {isCitySelectorOpen ? "Hide Cities" : "Choose City"}
          </button>
        </div>

        {isCitySelectorOpen && (
          <div className="mt-3 flex max-h-44 flex-wrap gap-2 overflow-y-auto pr-1">
            {cityOptions.map((city) => {
              const count = cityListingCount(city);
              const active = selectedCity === city;
              const cityGroup = supportedIndianCityGroups.find((group) => group.city === city);
              const label = cityGroup ? `${city}, ${cityGroup.state}` : city;

              return (
                <button
                  key={city}
                  type="button"
                  onClick={() => {
                    setSelectedCity(city);
                    setSelectedArea("All Areas");
                    setIsCitySelectorOpen(false);
                  }}
                  className={`rounded-full px-3 py-2 text-[11px] font-black transition active:scale-95 ${
                    active
                      ? "bg-emerald-300 text-slate-950"
                      : isChatbotSurface
                        ? "bg-white/10 text-white hover:bg-white/15"
                        : "bg-slate-100 text-slate-700 hover:bg-slate-200"
                  } ${count === 0 && city !== "All Cities" ? "opacity-50" : ""}`}
                >
                  {label} ({count})
                </button>
              );
            })}
          </div>
        )}

        {selectedCity !== "All Cities" && areaOptions.length > 0 && (
          <div className="mt-3 rounded-2xl bg-black/10 p-3 ring-1 ring-white/10">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div>
                <p
                  className={`text-[10px] font-black uppercase tracking-[0.2em] ${
                    isChatbotSurface ? "text-amber-200" : "text-amber-600"
                  }`}
                >
                  Area / Locality
                </p>
                <p
                  className={`mt-1 text-xs font-bold ${
                    isChatbotSurface ? "text-white/60" : "text-slate-500"
                  }`}
                >
                  {selectedArea === "All Areas" ? `All areas in ${selectedCity}` : selectedArea}
                </p>
              </div>

              <button
                type="button"
                onClick={() => setIsAreaSelectorOpen((current) => !current)}
                className={`rounded-full px-3 py-2 text-xs font-black transition active:scale-95 ${
                  isChatbotSurface
                    ? "bg-amber-300 text-slate-950"
                    : "bg-amber-300 text-slate-950"
                }`}
              >
                {isAreaSelectorOpen ? "Hide Areas" : "Choose Area"}
              </button>
            </div>

            {isAreaSelectorOpen && (
              <div className="mt-3 flex max-h-36 flex-wrap gap-2 overflow-y-auto pr-1">
                {areaOptions.map((area) => {
                  const count = areaListingCount(area);
                  const active = selectedArea === area;

                  return (
                    <button
                      key={area}
                      type="button"
                      onClick={() => {
                        setSelectedArea(area);
                        setIsAreaSelectorOpen(false);
                      }}
                      className={`rounded-full px-3 py-2 text-[11px] font-black transition active:scale-95 ${
                        active
                          ? "bg-amber-300 text-slate-950"
                          : isChatbotSurface
                            ? "bg-white/10 text-white hover:bg-white/15"
                            : "bg-slate-100 text-slate-700 hover:bg-slate-200"
                      } ${count === 0 && area !== "All Areas" ? "opacity-50" : ""}`}
                    >
                      {area} ({count})
                    </button>
                  );
                })}
              </div>
            )}
          </div>
        )}
      </div>
    );
  }

'@

  $text = $text.Replace($anchor, $selectorFunction + $anchor)
}

# 4. Replace old selector calls with new selector calls.
$text = $text.Replace('{renderCitySelector("chatbot")}', '{renderLocationSelector("chatbot")}')
$text = $text.Replace('{renderCitySelector(surface)}', '{renderLocationSelector(surface)}')

# 5. Make all active browse grids use the corrected filtered list.
$text = $text.Replace('visibleProperties.slice(0, 20).map', 'shellVisibleProperties.slice(0, 20).map')
$text = $text.Replace('visibleProperties.slice(0, 12).map', 'shellVisibleProperties.slice(0, 12).map')
$text = $text.Replace('combinedProperties.slice(0, 20).map', 'shellVisibleProperties.slice(0, 20).map')
$text = $text.Replace('combinedProperties.slice(0, 12).map', 'shellVisibleProperties.slice(0, 12).map')

# 6. Update count badges/helper text where obvious.
$text = $text.Replace(
  '{combinedProperties.length} listings',
  '{shellVisibleProperties.length} listings'
)

$text = $text.Replace(
  "Central shared listings, local demo listings, and city filtering work together. Tap a tile to open Detail.",
  "Central shared listings, local demo listings, city filtering, and area filtering work together. Tap a tile to open Detail."
)

Set-Content -Path $file -Value $text -Encoding UTF8

Write-Host "Patched shellpage City -> Area/Locality selector."
Write-Host "Backup created:"
Write-Host $backup
Write-Host ""
Write-Host "Model:"
Write-Host "India -> State -> City -> Area/Locality"
Write-Host "Cities: Jamshedpur, Ranchi, Delhi, Mumbai, Bengaluru, Kolkata"
Write-Host "Jamshedpur areas: Sakchi, Bistupur, Mango, Adityapur"
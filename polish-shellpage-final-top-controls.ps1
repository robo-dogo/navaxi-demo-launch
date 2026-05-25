$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.final-top-controls-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

# ============================================================
# 1. Revert sky-blue chatbot browse top bar back to dark.
# ============================================================

$text = $text.Replace(
  'className="shrink-0 rounded-xl bg-sky-200/95 p-2 text-slate-950 ring-1 ring-sky-100"',
  'className="shrink-0 rounded-xl bg-white/8 p-2 text-white ring-1 ring-white/10"'
)

# ============================================================
# 2. Remove the text "Minimize" button on the left.
# Keep only the actual small minus/minimize control elsewhere.
# ============================================================

$minimizeTextPattern = '(?s)<div className="min-w-0">\s*<button\s+type="button"\s+onClick=\{\(\) => setIsOpen\(false\)\}\s+className="[^"]*">\s*Minimize\s*</button>\s*</div>'

if ([regex]::IsMatch($text, $minimizeTextPattern)) {
  $text = [regex]::Replace($text, $minimizeTextPattern, '<div className="min-w-0" />', 1)
  Write-Host "Removed text Minimize button."
} else {
  Write-Host "Text Minimize button block not found. Skipped."
}

# ============================================================
# 3. Enlarge ASCII "-" minimize button if present.
# ============================================================

$minusButtonPattern = '(<button[^>]*className=")([^"]*)("[^>]*>\s*-\s*</button>)'

if ([regex]::IsMatch($text, $minusButtonPattern)) {
  $text = [regex]::Replace(
    $text,
    $minusButtonPattern,
    {
      param($m)
      $prefix = $m.Groups[1].Value
      $classes = $m.Groups[2].Value
      $suffix = $m.Groups[3].Value

      if ($classes -notlike "*h-10*") {
        $classes = "$classes h-10 w-10 text-lg"
      }

      return "$prefix$classes$suffix"
    },
    1
  )
  Write-Host "Enlarged ASCII minus minimize button."
} else {
  Write-Host "ASCII '-' minimize button not found. If the button still looks small, send its snippet."
}

# ============================================================
# 4. Replace renderCitySelector function:
# chatbot mode becomes button-only.
# No City Selector text, no Showing all supported cities text, no visible listings text.
# Regular/basic mode keeps full information.
# ============================================================

$start = $text.IndexOf('  function renderCitySelector(')
$end = $text.IndexOf('  function renderBrowseBasicView(', $start)

if ($start -lt 0 -or $end -lt 0) {
  throw "Could not find renderCitySelector function boundaries. Patch stopped safely."
}

$newCityFunction = @'
  function renderCitySelector(surface: "chatbot" | "regular" = "chatbot") {
    const shellMode = surface === "chatbot";

    if (shellMode) {
      return (
        <div className="relative flex justify-end gap-1.5">
          <button
            type="button"
            onClick={() => setIsCitySelectorOpen((current) => !current)}
            className="rounded-lg bg-emerald-300 px-2.5 py-1.5 text-[10px] font-black text-slate-950 transition active:scale-95"
          >
            Choose City
          </button>

          {selectedCity !== "All Cities" && areaOptions.length > 0 && (
            <button
              type="button"
              onClick={() => setIsAreaSelectorOpen((current) => !current)}
              className="rounded-lg bg-amber-300 px-2.5 py-1.5 text-[10px] font-black text-slate-950 transition active:scale-95"
            >
              Area
            </button>
          )}

          {isCitySelectorOpen && (
            <div className="absolute right-0 top-10 z-40 w-[min(18rem,calc(100vw-2rem))] rounded-xl bg-slate-950/95 p-2 shadow-2xl ring-1 ring-white/10">
              <div className="grid max-h-44 grid-cols-2 gap-1.5 overflow-y-auto pr-1">
                {cityOptions.map((city) => {
                  const active = selectedCity === city;
                  const count = cityListingCount(city);
                  const cityGroup = supportedIndianCityGroups.find((group) => group.city === city);
                  const label = cityGroup ? `${city}` : city;

                  return (
                    <button
                      key={city}
                      type="button"
                      onClick={() => {
                        trackShellEvent({
                          event_type: "city_selected",
                          journey: "browse_journey",
                          stage: "city_filter_selected",
                          metadata: {
                            selectedCity: city,
                            listingCount: cityListingCount(city),
                          },
                        });

                        setSelectedCity(city);
                        setSelectedArea("All Areas");
                        setIsCitySelectorOpen(false);
                      }}
                      className={`rounded-lg px-2 py-2 text-[10px] font-black transition active:scale-95 ${
                        active
                          ? "bg-emerald-300 text-slate-950"
                          : "bg-white/10 text-white hover:bg-white/15"
                      } ${count === 0 && city !== "All Cities" ? "opacity-50" : ""}`}
                    >
                      {label} ({count})
                    </button>
                  );
                })}
              </div>
            </div>
          )}

          {isAreaSelectorOpen && selectedCity !== "All Cities" && areaOptions.length > 0 && (
            <div className="absolute right-0 top-10 z-40 w-[min(16rem,calc(100vw-2rem))] rounded-xl bg-slate-950/95 p-2 shadow-2xl ring-1 ring-white/10">
              <div className="grid max-h-36 grid-cols-2 gap-1.5 overflow-y-auto pr-1">
                {areaOptions.map((area) => {
                  const active = selectedArea === area;
                  const count = areaListingCount(area);

                  return (
                    <button
                      key={area}
                      type="button"
                      onClick={() => {
                        trackShellEvent({
                          event_type: "area_selected",
                          journey: "browse_journey",
                          stage: "area_filter_selected",
                          metadata: {
                            selectedCity,
                            selectedArea: area,
                            listingCount: areaListingCount(area),
                          },
                        });

                        setSelectedArea(area);
                        setIsAreaSelectorOpen(false);
                      }}
                      className={`rounded-lg px-2 py-2 text-[10px] font-black transition active:scale-95 ${
                        active
                          ? "bg-amber-300 text-slate-950"
                          : "bg-white/10 text-white hover:bg-white/15"
                      } ${count === 0 && area !== "All Areas" ? "opacity-50" : ""}`}
                    >
                      {area} ({count})
                    </button>
                  );
                })}
              </div>
            </div>
          )}
        </div>
      );
    }

    return (
      <div className="rounded-xl bg-white p-4 text-slate-950 shadow-sm ring-1 ring-slate-200">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div>
            <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
              City Selector
            </p>
            <p className="mt-1 text-sm font-black text-slate-950">
              {selectedCity === "All Cities" ? "Showing all cities" : `Showing ${selectedCity}`}
            </p>
            <p className="mt-1 text-xs font-bold text-slate-500">
              {visibleProperties.length} visible listing{visibleProperties.length === 1 ? "" : "s"}
            </p>
          </div>

          <button
            type="button"
            onClick={() => setIsCitySelectorOpen((current) => !current)}
            className="rounded-lg bg-slate-950 px-2.5 py-1.5 text-[10px] font-black text-white transition active:scale-95"
          >
            {isCitySelectorOpen ? "Hide Cities" : "Choose City"}
          </button>
        </div>

        {isCitySelectorOpen && (
          <div className="mt-3 flex max-h-44 flex-wrap gap-2 overflow-y-auto pr-1">
            {cityOptions.map((city) => {
              const active = selectedCity === city;
              const count = cityListingCount(city);
              const cityGroup = supportedIndianCityGroups.find((group) => group.city === city);
              const label = cityGroup ? `${city}, ${cityGroup.state}` : city;

              return (
                <button
                  key={city}
                  type="button"
                  onClick={() => {
                    trackShellEvent({
                      event_type: "city_selected",
                      journey: "browse_journey",
                      stage: "city_filter_selected",
                      metadata: {
                        selectedCity: city,
                        listingCount: cityListingCount(city),
                      },
                    });

                    setSelectedCity(city);
                    setSelectedArea("All Areas");
                    setIsCitySelectorOpen(false);
                  }}
                  className={`rounded-full px-3 py-2 text-[11px] font-black transition active:scale-95 ${
                    active
                      ? "bg-emerald-300 text-slate-950"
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
          <div className="mt-3 rounded-2xl bg-slate-50 p-3 ring-1 ring-slate-100">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div>
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-amber-600">
                  Area / Locality
                </p>
                <p className="mt-1 text-xs font-bold text-slate-500">
                  {selectedArea === "All Areas" ? `All areas in ${selectedCity}` : selectedArea}
                </p>
              </div>

              <button
                type="button"
                onClick={() => setIsAreaSelectorOpen((current) => !current)}
                className="rounded-full bg-amber-300 px-3 py-2 text-xs font-black text-slate-950 transition active:scale-95"
              >
                {isAreaSelectorOpen ? "Hide Areas" : "Choose Area"}
              </button>
            </div>

            {isAreaSelectorOpen && (
              <div className="mt-3 flex max-h-36 flex-wrap gap-2 overflow-y-auto pr-1">
                {areaOptions.map((area) => {
                  const active = selectedArea === area;
                  const count = areaListingCount(area);

                  return (
                    <button
                      key={area}
                      type="button"
                      onClick={() => {
                        trackShellEvent({
                          event_type: "area_selected",
                          journey: "browse_journey",
                          stage: "area_filter_selected",
                          metadata: {
                            selectedCity,
                            selectedArea: area,
                            listingCount: areaListingCount(area),
                          },
                        });

                        setSelectedArea(area);
                        setIsAreaSelectorOpen(false);
                      }}
                      className={`rounded-full px-3 py-2 text-[11px] font-black transition active:scale-95 ${
                        active
                          ? "bg-amber-300 text-slate-950"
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

$text = $text.Substring(0, $start) + $newCityFunction + $text.Substring($end)

Set-Content -Path $file -Value $text -Encoding UTF8

Write-Host "Patched shellpage final top controls."
Write-Host "Backup created:"
Write-Host $backup
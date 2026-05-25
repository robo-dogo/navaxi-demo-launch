$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "patch-demo-view-detail-style-only-$stamp.txt"
$file = Join-Path $root "app\demo-view\page.tsx"

"PATCH demo-view property detail styling only" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing app\demo-view\page.tsx"
}

Copy-Item $file "$file.bak-detail-style-only-$stamp" -Force
"BACKUP: $file.bak-detail-style-only-$stamp" | Out-File $report -Append

$content = Get-Content -Raw -Path $file
$original = $content

# -------------------------------------------------------------------
# 1. Add detail media index state if missing.
#    This is only for property detail media arrows.
# -------------------------------------------------------------------

if ($content -notmatch "detailMediaIndexById") {
  if ($content -match 'const \[basicMediaIndexById, setBasicMediaIndexById\]') {
    $needle = '  const [basicMediaIndexById, setBasicMediaIndexById] = useState<Record<string, number>>({});'
    $insert = @'
  const [basicMediaIndexById, setBasicMediaIndexById] = useState<Record<string, number>>({});
  const [detailMediaIndexById, setDetailMediaIndexById] = useState<Record<string, number>>({});
'@
  } else {
    $needle = '  const [savedIds, setSavedIds] = useState<Set<string>>(() => new Set());'
    $insert = @'
  const [savedIds, setSavedIds] = useState<Set<string>>(() => new Set());
  const [detailMediaIndexById, setDetailMediaIndexById] = useState<Record<string, number>>({});
'@
  }

  if (!$content.Contains($needle)) {
    throw "Could not find state insertion point for detailMediaIndexById."
  }

  $content = $content.Replace($needle, $insert)
  "PATCHED: added detailMediaIndexById state." | Out-File $report -Append
} else {
  "SKIPPED: detailMediaIndexById state already exists." | Out-File $report -Append
}

# -------------------------------------------------------------------
# 2. Replace only renderDetail().
#    Do not touch:
#    - returnToListings()
#    - openProperty()
#    - renderGridCard/renderGridView()
#    - renderBasicCard/renderBasicView()
# -------------------------------------------------------------------

$newRenderDetail = @'
  function renderDetail() {
    const property = selectedProperty;

    if (!property) return null;

    const liked = likedIds.has(property.id);
    const saved = savedIds.has(property.id);

    const raw = asRecord(property.raw);
    const titleText = property.title || "Property detail";
    const areaText = property.area || "Area not provided";
    const locationText = property.location || property.city || "Location not provided";
    const priceText = property.price || "Price on request";
    const descriptionText =
      property.description ||
      "This is a demo listing. Verification notes, consultant routing, location context, and AI intelligence can be layered after the clean browsing journey is stable.";

    const demoFallbackImages = [
      property.image,
      ...property.images,
      "/property1.jpg",
      "/property2.jpg",
      "/property3.jpg",
      "/property4.jpg",
      "/property5.jpg",
      "/property6.jpg",
      "/property7.jpg",
      "/property8.jpg",
      "/property9.jpg",
    ];

    const mediaItems = Array.from(
      new Set(demoFallbackImages.map(safeText).filter(Boolean))
    );

    const activeMediaIndex = Math.min(
      detailMediaIndexById[property.id] || 0,
      Math.max(mediaItems.length - 1, 0)
    );

    const activeMedia = mediaItems[activeMediaIndex] || property.image || "/property1.jpg";

    const cycleDetailMedia = (direction: -1 | 1) => {
      if (mediaItems.length <= 1) return;

      setDetailMediaIndexById((current) => {
        const currentIndex = current[property.id] || 0;
        const nextIndex =
          (currentIndex + direction + mediaItems.length) % mediaItems.length;

        return {
          ...current,
          [property.id]: nextIndex,
        };
      });
    };

    const bedroomSource = property.bedrooms || property.type || "";
    const bedroomMatch = bedroomSource.match(/\d+/);
    const bedroomCount = bedroomMatch ? bedroomMatch[0] : "2";
    const bhkText = bedroomMatch ? `${bedroomMatch[0]} BHK` : "BHK";

    const bathroomSource =
      property.bathrooms ||
      firstValue(raw, ["bathroom", "bathrooms", "baths", "bath"]) ||
      "";
    const bathroomMatch = bathroomSource.match(/\d+/);
    const bathroomCount = bathroomMatch ? bathroomMatch[0] : "2";

    const parkingSource =
      firstValue(raw, ["parking", "parking_count", "car_parking"]) || "";
    const parkingMatch = parkingSource.match(/\d+/);
    const parkingCount = parkingMatch ? parkingMatch[0] : "1";

    const floorSource =
      firstValue(raw, ["floor", "floor_no", "floor_number", "level"]) || "";
    const floorMatch = floorSource.match(/\d+/);
    const floorCount = floorMatch ? floorMatch[0] : "1";

    const detailTableRows: Array<[string, string]> = [
      ["Title", titleText],
      ["Location", locationText],
      ["Price", priceText],
      ["Type", property.type || "Property"],
      ["Bedrooms", bedroomCount],
      ["Bathrooms", bathroomCount],
      ["Parking", parkingCount],
      ["Area", areaText],
      ["Status", property.status || "Available"],
    ];

    const statIconClass =
      "relative grid h-8 w-8 place-items-center rounded-xl bg-slate-950/60 text-[10px] font-black text-white shadow-xl ring-1 ring-white/15 backdrop-blur";
    const statBadgeClass =
      "absolute -right-1 -top-1 grid h-4 min-w-4 place-items-center rounded-full bg-emerald-400 px-1 text-[9px] font-black text-slate-950 ring-2 ring-slate-950";
    const actionButtonClass =
      "grid h-9 w-9 shrink-0 place-items-center rounded-full bg-white text-slate-950 shadow-sm ring-1 ring-slate-200 transition hover:bg-slate-50 active:scale-95";

    return (
      <section
        data-demo-detail-card="true"
        className="min-h-screen bg-[#f8fafc] pb-32 text-slate-950"
      >
        <div className="sticky top-[4.25rem] z-40 border-b border-slate-200 bg-white/95 px-3 py-2 backdrop-blur">
          <button
            type="button"
            onClick={returnToListings}
            className="rounded-full bg-slate-950 px-4 py-3 text-xs font-black uppercase tracking-[0.16em] text-white shadow-lg active:scale-95"
          >
            {"<- Back to Listings"}
          </button>
        </div>

        <section className="relative h-[56svh] min-h-[22rem] overflow-hidden bg-slate-950">
          <img
            alt={titleText}
            className="h-full w-full object-cover"
            src={activeMedia}
          />

          <div className="absolute inset-0 bg-gradient-to-b from-slate-950/45 via-transparent to-slate-950/80" />

          <button
            type="button"
            className="absolute left-2 top-[44%] z-30 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-xl font-black text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/70 active:scale-95"
            aria-label="Previous media"
            onClick={(event) => {
              event.preventDefault();
              event.stopPropagation();
              cycleDetailMedia(-1);
            }}
          >
            <svg
              viewBox="0 0 24 24"
              className="h-5 w-5"
              fill="none"
              stroke="currentColor"
              strokeWidth="2.6"
              strokeLinecap="round"
              strokeLinejoin="round"
              aria-hidden="true"
            >
              <path d="M15.5 4.5 8 12l7.5 7.5" />
            </svg>
          </button>

          <button
            type="button"
            className="absolute right-2 top-[44%] z-30 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-xl font-black text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/70 active:scale-95"
            aria-label="Next media"
            onClick={(event) => {
              event.preventDefault();
              event.stopPropagation();
              cycleDetailMedia(1);
            }}
          >
            <svg
              viewBox="0 0 24 24"
              className="h-5 w-5"
              fill="none"
              stroke="currentColor"
              strokeWidth="2.6"
              strokeLinecap="round"
              strokeLinejoin="round"
              aria-hidden="true"
            >
              <path d="M8.5 4.5 16 12l-7.5 7.5" />
            </svg>
          </button>

          <div className="absolute left-2 top-2 z-20 flex flex-wrap items-center gap-1">
            <span
              className="grid h-6 w-6 place-items-center rounded-full bg-emerald-400 text-slate-950 shadow-md"
              title="Verified"
              aria-label="Verified"
            >
              <svg
                viewBox="0 0 24 24"
                className="h-3.5 w-3.5"
                fill="none"
                stroke="currentColor"
                strokeWidth="3"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
              >
                <path d="M5 12.5 9.5 17 19 7" />
              </svg>
            </span>
          </div>

          <div className="absolute right-0 top-0 z-20 text-right">
            <div className="inline-grid justify-items-end rounded-bl-2xl bg-blue-700/50 px-3 py-2 shadow-[0_2px_10px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
              <p className="max-w-[8rem] truncate text-sm font-black leading-none text-yellow-300 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                {priceText}
              </p>
              <p className="mt-1 text-xs font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                {bhkText}
              </p>
            </div>
          </div>

          <div className="absolute bottom-0 left-0 z-20 max-w-[54%] rounded-tr-2xl bg-slate-950/55 px-3 py-2 shadow-[0_2px_10px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
            <p className="line-clamp-1 text-lg font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
              {titleText}
            </p>
            <p className="mt-1 line-clamp-1 text-xs font-black leading-none text-white/85 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
              {areaText} {locationText}
            </p>
          </div>

          <div className="absolute bottom-2 right-1 z-20 grid grid-cols-2 gap-1">
            <div className={statIconClass} title="Bedrooms">
              <svg
                viewBox="0 0 24 24"
                className="h-4 w-4"
                fill="none"
                stroke="currentColor"
                strokeWidth="2.2"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
              >
                <path d="M4 11V6" />
                <path d="M20 11V8a2 2 0 0 0-2-2h-7v5" />
                <path d="M4 11h16v7" />
                <path d="M4 18v-3" />
                <path d="M8 11V8h3" />
              </svg>
              <span className={statBadgeClass}>{bedroomCount}</span>
            </div>

            <div className={statIconClass} title="Bathrooms">
              <svg
                viewBox="0 0 24 24"
                className="h-4 w-4"
                fill="none"
                stroke="currentColor"
                strokeWidth="2.2"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
              >
                <path d="M5 11h14v3a5 5 0 0 1-5 5H10a5 5 0 0 1-5-5v-3Z" />
                <path d="M8 11V6a3 3 0 0 1 6 0" />
                <path d="M4 21h16" />
              </svg>
              <span className={statBadgeClass}>{bathroomCount}</span>
            </div>

            <div className={statIconClass} title="Parking">
              <svg
                viewBox="0 0 24 24"
                className="h-4 w-4"
                fill="none"
                stroke="currentColor"
                strokeWidth="2.2"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
              >
                <path d="M7 20V4h7a4 4 0 0 1 0 8H7" />
                <path d="M7 12h7" />
              </svg>
              <span className={statBadgeClass}>{parkingCount}</span>
            </div>

            <div className={statIconClass} title="Floor">
              <svg
                viewBox="0 0 24 24"
                className="h-4 w-4"
                fill="none"
                stroke="currentColor"
                strokeWidth="2.2"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
              >
                <path d="M4 20h16" />
                <path d="M6 16h12" />
                <path d="M8 12h8" />
                <path d="M10 8h4" />
              </svg>
              <span className={statBadgeClass}>{floorCount}</span>
            </div>
          </div>
        </section>

        <section className="px-3 pb-8 pt-3 md:px-4">
          <div className="flex flex-nowrap items-center gap-2 overflow-x-auto">
            <button
              type="button"
              className={`${actionButtonClass} ${liked ? "text-rose-500" : ""}`}
              title="Like"
              aria-label="Like"
              onClick={() => toggleLike(property.id)}
            >
              <svg
                viewBox="0 0 24 24"
                className="h-5 w-5"
                fill={liked ? "currentColor" : "none"}
                stroke="currentColor"
                strokeWidth="2.2"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
              >
                <path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.6l-1-1a5.5 5.5 0 0 0-7.8 7.8l1 1L12 21l7.8-7.6 1-1a5.5 5.5 0 0 0 0-7.8Z" />
              </svg>
            </button>

            <button
              type="button"
              className={actionButtonClass}
              title="Share"
              aria-label="Share"
              onClick={() => shareProperty(property)}
            >
              <svg
                viewBox="0 0 24 24"
                className="h-5 w-5"
                fill="none"
                stroke="currentColor"
                strokeWidth="2.2"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
              >
                <path d="M22 2 11 13" />
                <path d="M22 2 15 22l-4-9-9-4 20-7Z" />
              </svg>
            </button>

            <button
              type="button"
              className={`${actionButtonClass} ${saved ? "text-emerald-600" : ""}`}
              title="Save"
              aria-label="Save"
              onClick={() => toggleSave(property.id)}
            >
              <svg
                viewBox="0 0 24 24"
                className="h-5 w-5"
                fill={saved ? "currentColor" : "none"}
                stroke="currentColor"
                strokeWidth="2.2"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
              >
                <path d="M6 3h12a1 1 0 0 1 1 1v17l-7-4-7 4V4a1 1 0 0 1 1-1Z" />
              </svg>
            </button>

            <div className="min-w-3 flex-1" />

            <button
              type="button"
              className="shrink-0 rounded-full bg-white px-4 py-2.5 text-xs font-black text-slate-950 shadow-sm ring-1 ring-slate-200 transition hover:bg-slate-50 active:scale-95"
            >
              Use AI
            </button>

            <button
              type="button"
              className="shrink-0 rounded-full bg-emerald-400 px-4 py-2.5 text-xs font-black text-slate-950 shadow-sm transition active:scale-95"
            >
              Contact Owner
            </button>
          </div>

          {status ? (
            <p className="mt-3 rounded-2xl bg-emerald-50 px-3 py-2 text-xs font-black text-emerald-700 ring-1 ring-emerald-100">
              {status}
            </p>
          ) : null}

          <div className="mt-4 rounded-[1.5rem] bg-white p-4 ring-1 ring-slate-200">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
              Description
            </p>
            <p className="mt-3 text-sm font-semibold leading-6 text-slate-600">
              {descriptionText}
            </p>
          </div>

          <div className="mt-4 rounded-[1.5rem] bg-white p-4 ring-1 ring-slate-200">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
              Details
            </p>

            <div className="mt-3 overflow-hidden rounded-[1.1rem] ring-1 ring-slate-200/20">
              {detailTableRows.map(([label, value], index) => (
                <div
                  key={label}
                  className={`grid grid-cols-[8rem_1fr] gap-3 px-3 py-2 text-sm ${
                    index % 2 === 0 ? "bg-slate-50" : "bg-white"
                  }`}
                >
                  <p className="text-[10px] font-black uppercase tracking-[0.14em] text-slate-400">
                    {label}
                  </p>
                  <p className="font-bold text-slate-700">
                    {value}
                  </p>
                </div>
              ))}
            </div>
          </div>

          <div className="mt-4 rounded-[1.25rem] bg-white px-4 py-3 ring-1 ring-slate-200">
            <div className="flex flex-wrap items-center justify-between gap-3">
              <div>
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
                  View in Map
                </p>
                <p className="mt-1 text-xs font-semibold text-slate-500">
                  Location preview and future 3D/map intelligence.
                </p>
              </div>

              <button
                type="button"
                className="shrink-0 rounded-full bg-slate-950 px-4 py-2.5 text-xs font-black text-white shadow-sm ring-1 ring-slate-950 transition hover:bg-slate-800 active:scale-95"
              >
                Open Map
              </button>
            </div>
          </div>

          <div className="mt-4 rounded-[1.5rem] bg-white p-4 ring-1 ring-slate-200">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
              AI Property Intelligence
            </p>
            <h3 className="mt-2 text-xl font-black text-slate-950">
              Reserved intelligence section
            </h3>
            <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
              Future data can include verification notes, pricing context, legal awareness, missing information, location risk signals, media quality checks, and Navaxi recommendations.
            </p>
          </div>

          <div className="mt-4 rounded-[1.5rem] bg-red-50 p-4 ring-1 ring-red-200">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-red-500">
              Report Listing
            </p>
            <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
              Report this listing if the information looks misleading, unsafe, duplicated, suspicious, or legally unclear.
            </p>
            <button
              type="button"
              className="mt-3 rounded-full bg-red-500 px-4 py-2.5 text-xs font-black text-white shadow-sm transition active:scale-95"
            >
              Report Listing
            </button>
          </div>
        </section>
      </section>
    );
  }
'@

$pattern = '(?s)\r?\n\s*function\s+renderDetail\(\)\s*\{.*?\r?\n\s*return\s*\(\s*\r?\n\s*<main\s+className='

if (-not [regex]::IsMatch($content, $pattern)) {
  "FAILED: Could not find renderDetail -> main return block." | Out-File $report -Append
  "" | Out-File $report -Append
  "Nearby matches:" | Out-File $report -Append
  Select-String -Path $file -Pattern 'function renderDetail|Back to Listings|Contact Owner|View in Map|AI Property Intelligence|Report Listing|<main className' -Context 3,10 |
    Out-File $report -Append

  throw "Could not find renderDetail function block. Send report nearby matches."
}

$content = [regex]::Replace(
  $content,
  $pattern,
  "`r`n$newRenderDetail`r`n`r`n  return (`r`n    <main className=",
  1
)

if ($content -eq $original) {
  throw "No changes made to app\demo-view\page.tsx"
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $content, $utf8NoBom)

"PATCHED: replaced renderDetail only; back button remains wired to returnToListings." | Out-File $report -Append

"" | Out-File $report -Append
"Post-check:" | Out-File $report -Append
Select-String -Path $file -Pattern 'detailMediaIndexById|function renderDetail|Back to Listings|Previous media|Next media|Contact Owner|View in Map|Open Map|AI Property Intelligence|Report Listing|function renderGridCard|function renderBasicCard|<main className' -Context 2,6 |
  Out-File $report -Append

Write-Host ""
Write-Host "Property detail styling patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-detail-style.txt"

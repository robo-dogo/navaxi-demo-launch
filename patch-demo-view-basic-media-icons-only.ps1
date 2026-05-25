$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "patch-demo-view-basic-media-icons-only-$stamp.txt"
$file = Join-Path $root "app\demo-view\page.tsx"

"PATCH demo-view basic media arrows and scalable icon grid only" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing app\demo-view\page.tsx"
}

Copy-Item $file "$file.bak-basic-media-icons-only-$stamp" -Force
"BACKUP: $file.bak-basic-media-icons-only-$stamp" | Out-File $report -Append

$content = Get-Content -Raw -Path $file
$original = $content

# ------------------------------------------------------------
# 1. Add per-property Basic View media index state.
# ------------------------------------------------------------

if ($content -notmatch "basicMediaIndexById") {
  $needle = '  const [savedIds, setSavedIds] = useState<Set<string>>(() => new Set());'

  $insert = @'
  const [savedIds, setSavedIds] = useState<Set<string>>(() => new Set());
  const [basicMediaIndexById, setBasicMediaIndexById] = useState<Record<string, number>>({});
'@

  if (!$content.Contains($needle)) {
    throw "Could not find savedIds state line for media-index insertion."
  }

  $content = $content.Replace($needle, $insert)
  "PATCHED: added basicMediaIndexById state." | Out-File $report -Append
} else {
  "SKIPPED: basicMediaIndexById state already present." | Out-File $report -Append
}

# ------------------------------------------------------------
# 2. Replace only renderBasicCard().
# ------------------------------------------------------------

$newBasicCard = @'
  function renderBasicCard(property: DemoProperty) {
    const liked = likedIds.has(property.id);
    const saved = savedIds.has(property.id);
    const expanded = expandedBasicId === property.id;

    const raw = asRecord(property.raw);
    const areaText = property.area || "Area not provided";
    const locationText = property.location || property.city || "Location not provided";
    const priceText = property.price || "Price on request";

    const mediaItems = property.images.length > 0 ? property.images : [property.image];
    const activeMediaIndex = Math.min(
      basicMediaIndexById[property.id] || 0,
      Math.max(mediaItems.length - 1, 0)
    );
    const activeMedia = mediaItems[activeMediaIndex] || property.image;

    const cycleBasicMedia = (direction: -1 | 1) => {
      if (mediaItems.length <= 1) return;

      setBasicMediaIndexById((current) => {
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

    const iconItems = [
      {
        key: "bedrooms",
        title: "Bedrooms",
        value: bedroomCount,
        icon: (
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
            <path d="M4 11V6" />
            <path d="M20 11V8a2 2 0 0 0-2-2h-7v5" />
            <path d="M4 11h16v7" />
            <path d="M4 18v-3" />
            <path d="M8 11V8h3" />
          </svg>
        ),
      },
      {
        key: "bathrooms",
        title: "Bathrooms",
        value: bathroomCount,
        icon: (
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
            <path d="M5 11h14v3a5 5 0 0 1-5 5H10a5 5 0 0 1-5-5v-3Z" />
            <path d="M8 11V6a3 3 0 0 1 6 0" />
            <path d="M4 21h16" />
          </svg>
        ),
      },
      {
        key: "parking",
        title: "Parking",
        value: parkingCount,
        icon: (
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
            <path d="M7 20V4h7a4 4 0 0 1 0 8H7" />
            <path d="M7 12h7" />
          </svg>
        ),
      },
      {
        key: "floor",
        title: "Floor",
        value: floorCount,
        icon: (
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
            <path d="M4 20h16" />
            <path d="M6 16h12" />
            <path d="M8 12h8" />
            <path d="M10 8h4" />
          </svg>
        ),
      },
    ];

    const iconGridSize =
      iconItems.length <= 9
        ? 3
        : iconItems.length <= 16
          ? 4
          : iconItems.length <= 25
            ? 5
            : 6;

    const actionTextClass =
      "flex shrink-0 items-center gap-1.5 bg-transparent p-0 text-[11px] font-black shadow-none ring-0 transition active:scale-95 text-slate-950";

    return (
      <article
        key={property.id}
        data-demo-basic-card="true"
        className="min-h-[calc(100svh-5.25rem)] bg-transparent text-slate-950"
      >
        <div
          className="relative h-[70svh] min-h-[25rem] overflow-hidden rounded-t-[1.65rem] bg-slate-900 shadow-xl"
          role="button"
          tabIndex={0}
          onClick={() => openProperty(property)}
          onKeyDown={(event) => {
            if (event.key === "Enter" || event.key === " ") {
              event.preventDefault();
              openProperty(property);
            }
          }}
          aria-label={`Open ${property.title}`}
        >
          <img
            alt={property.title}
            className="h-full w-full object-cover"
            src={activeMedia}
          />

          <div className="absolute inset-0 bg-gradient-to-b from-slate-950/35 via-transparent to-slate-950/85" />

          <button
            type="button"
            className="absolute left-2 top-1/2 z-30 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/35 text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/55 active:scale-95 disabled:opacity-35"
            aria-label="Previous property image"
            disabled={mediaItems.length <= 1}
            onClick={(event) => {
              event.preventDefault();
              event.stopPropagation();
              cycleBasicMedia(-1);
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
            className="absolute right-2 top-1/2 z-30 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/35 text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/55 active:scale-95 disabled:opacity-35"
            aria-label="Next property image"
            disabled={mediaItems.length <= 1}
            onClick={(event) => {
              event.preventDefault();
              event.stopPropagation();
              cycleBasicMedia(1);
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

          <div className="pointer-events-none absolute left-2 top-2 z-20 flex items-center gap-1">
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

          <div className="pointer-events-none absolute right-0 top-0 z-20 text-right">
            <div className="inline-grid justify-items-end rounded-bl-2xl bg-blue-700/50 px-3 py-2 shadow-[0_2px_10px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
              <p className="max-w-[8rem] truncate text-sm font-black leading-none text-yellow-300 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                {priceText}
              </p>
              <p className="mt-1 text-xs font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                {bhkText}
              </p>
            </div>
          </div>

          <div className="pointer-events-none absolute bottom-0 left-0 z-20 max-w-[54%] rounded-tr-2xl bg-slate-950/55 px-3 py-2 shadow-[0_2px_10px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
            <p className="line-clamp-1 text-xs font-black leading-none text-white/85 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
              {areaText}
            </p>
            <p className="mt-1 line-clamp-1 text-lg font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
              {locationText}
            </p>
          </div>

          <div
            className="pointer-events-none absolute bottom-2 right-1 z-20 grid gap-1"
            style={{
              gridTemplateColumns: `repeat(${iconGridSize}, minmax(0, 1fr))`,
            }}
          >
            {iconItems.map((item) => (
              <div
                key={item.key}
                className="relative grid h-10 w-10 place-items-center rounded-2xl bg-slate-950/60 text-[11px] font-black text-white shadow-xl ring-1 ring-white/15 backdrop-blur"
                title={item.title}
              >
                {item.icon}
                <span className="absolute -right-1 -top-1 grid h-5 min-w-5 place-items-center rounded-full bg-emerald-400 px-1 text-[10px] font-black text-slate-950 ring-2 ring-slate-950">
                  {item.value}
                </span>
              </div>
            ))}
          </div>
        </div>

        <div className="basic-view-slab rounded-b-[1.65rem] bg-white px-3 py-3 text-slate-950 shadow-xl">
          <div className="flex flex-nowrap items-center gap-3">
            <button
              type="button"
              className={`${actionTextClass} ${liked ? "text-rose-500" : "text-slate-950"}`}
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
              <span className="tabular-nums">{liked ? "48" : "47"}</span>
            </button>

            <button
              type="button"
              className={actionTextClass}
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
              <span className="tabular-nums">13</span>
            </button>

            <button
              type="button"
              className={`${actionTextClass} ${saved ? "text-emerald-600" : "text-slate-950"}`}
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
              className="flex shrink-0 items-center gap-1.5 bg-transparent p-0 text-[11px] font-black uppercase tracking-[0.12em] text-slate-950 shadow-none ring-0 transition active:scale-95"
              title="Toggle details"
              aria-label="Toggle details"
              onClick={() => setExpandedBasicId(expanded ? null : property.id)}
            >
              Details
              <span className="text-base leading-none">{expanded ? "-" : "+"}</span>
            </button>
          </div>

          <h3 className="mt-2 line-clamp-1 text-sm font-black leading-tight text-slate-950">
            {property.title}
          </h3>

          {expanded ? (
            <div className="mt-3 grid grid-cols-2 gap-2">
              {detailRows(property).slice(0, 6).map(([label, value]) => (
                <div
                  key={label}
                  className="rounded-2xl bg-slate-50 p-3 ring-1 ring-slate-200"
                >
                  <p className="text-[10px] font-black uppercase tracking-[0.18em] text-slate-400">
                    {label}
                  </p>
                  <p className="mt-1 text-sm font-black text-slate-950">
                    {value}
                  </p>
                </div>
              ))}
            </div>
          ) : null}
        </div>
      </article>
    );
  }
'@

$pattern = '(?s)\r?\n\s*function\s+renderBasicCard\(property:\s*DemoProperty\)\s*\{.*?\r?\n\s*function\s+renderBasicView\(\)\s*\{'

if (-not [regex]::IsMatch($content, $pattern)) {
  "FAILED: Could not find renderBasicCard -> renderBasicView block." | Out-File $report -Append
  "" | Out-File $report -Append
  "Nearby matches:" | Out-File $report -Append
  Select-String -Path $file -Pattern 'function renderBasicCard|function renderBasicView|basicMediaIndexById|basic-view-slab|Previous property image|Next property image|gridTemplateColumns|title="Bedrooms"' -Context 3,8 |
    Out-File $report -Append

  throw "Could not find basic card function block. Send report nearby matches."
}

$content = [regex]::Replace(
  $content,
  $pattern,
  "`r`n$newBasicCard`r`n`r`n  function renderBasicView() {",
  1
)

if ($content -eq $original) {
  throw "No changes made to app\demo-view\page.tsx"
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $content, $utf8NoBom)

"PATCHED: replaced renderBasicCard only and added basicMediaIndexById state if needed." | Out-File $report -Append

"" | Out-File $report -Append
"Post-check:" | Out-File $report -Append
Select-String -Path $file -Pattern 'basicMediaIndexById|cycleBasicMedia|gridTemplateColumns|iconGridSize|h-10 w-10|h-5 w-5|Previous property image|Next property image|function renderBasicCard|function renderBasicView' -Context 2,6 |
  Out-File $report -Append

Write-Host ""
Write-Host "Basic View media arrows + scalable icon grid patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-basic-media-icons.txt"

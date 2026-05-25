$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-basic-view-slab-counts-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-basic-view-slab-counts-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# Basic View Slab patch:
# - Basic View only
# - slab directly attached below image
# - order: Like/Share/Save, title, collapsed details
# - details manually expand/minimize
# - likes and shares count visible per post
# - no Browse grid or Property Detail changes

$detailLikedLine = '  const [propertyDetailLiked, setPropertyDetailLiked] = useState(false);'
$expandedLine = '  const [expandedBasicPropertyId, setExpandedBasicPropertyId] = useState<string | null>(null);'
$likedIdsLine = '  const [likedBasicPropertyIds, setLikedBasicPropertyIds] = useState<string[]>([]);'
$shareCountsLine = '  const [basicShareCounts, setBasicShareCounts] = useState<Record<string, number>>({});'

if ($content -notmatch "expandedBasicPropertyId") {
  if (-not $content.Contains($detailLikedLine)) {
    throw "Could not find propertyDetailLiked state anchor."
  }

  $content = $content.Replace($detailLikedLine, $detailLikedLine + "`r`n" + $expandedLine)
}

if ($content -notmatch "likedBasicPropertyIds") {
  if ($content.Contains($expandedLine)) {
    $content = $content.Replace($expandedLine, $expandedLine + "`r`n" + $likedIdsLine)
  } elseif ($content.Contains($detailLikedLine)) {
    $content = $content.Replace($detailLikedLine, $detailLikedLine + "`r`n" + $likedIdsLine)
  } else {
    throw "Could not find a safe state anchor for likedBasicPropertyIds."
  }
}

if ($content -notmatch "basicShareCounts") {
  if ($content.Contains($likedIdsLine)) {
    $content = $content.Replace($likedIdsLine, $likedIdsLine + "`r`n" + $shareCountsLine)
  } elseif ($content.Contains($expandedLine)) {
    $content = $content.Replace($expandedLine, $expandedLine + "`r`n" + $shareCountsLine)
  } else {
    throw "Could not find a safe state anchor for basicShareCounts."
  }
}

$basicViewPattern = '(?s)  function renderBrowseBasicView\(.*?\n  function renderBrowseMode\(\) \{'

$newBasicView = @'
  function renderBrowseBasicView(surface: "chatbot" | "regular" = "chatbot") {
    return (
      <div
        className={`${
          surface === "regular"
            ? "min-h-screen bg-slate-100 pb-12 pt-4"
            : "h-full min-h-0 overflow-y-auto overscroll-contain bg-slate-900 pb-4"
        }`}
      >
        <div className={`${surface === "regular" ? "grid gap-12 px-0 pb-12" : "grid gap-5 pb-4"}`}>
          {combinedProperties.slice(0, 12).map((property, index) => {
            const propertyId = String(property.id);
            const numericSeed = Number.parseInt(propertyId.replace(/\D/g, ""), 10) || index + 1;
            const isDemoListing = propertyId.startsWith("demo-");
            const isExpanded = expandedBasicPropertyId === propertyId;
            const isLiked = likedBasicPropertyIds.includes(propertyId);

            const baseLikes = 24 + (numericSeed % 31);
            const baseShares = 5 + (numericSeed % 12);
            const likeCount = baseLikes + (isLiked ? 1 : 0);
            const shareCount = baseShares + (basicShareCounts[propertyId] || 0);

            const bathrooms = safeText((property as Record<string, unknown>).bathrooms) || "2";
            const parking = safeText((property as Record<string, unknown>).parking) || "1";
            const floor = safeText((property as Record<string, unknown>).floor) || "1";

            const toggleBasicLike = () => {
              setLikedBasicPropertyIds((current) =>
                current.includes(propertyId)
                  ? current.filter((id) => id !== propertyId)
                  : [...current, propertyId]
              );
            };

            const handleBasicShare = () => {
              setBasicShareCounts((current) => ({
                ...current,
                [propertyId]: (current[propertyId] || 0) + 1,
              }));

              copyDemoListingLink(property);
            };

            const dimensionItems = [
              {
                icon: "bed",
                label: "Bedrooms",
                value: safeText(property.bedrooms) || "-",
              },
              {
                icon: "bath",
                label: "Bathrooms",
                value: bathrooms,
              },
              {
                icon: "parking",
                label: "Parking",
                value: parking,
              },
              {
                icon: "floor",
                label: "Floor",
                value: floor,
              },
            ];

            const detailRows = [
              ["Title", safeText(property.title) || "Property listing"],
              ["Price", safeText(property.price) || "On request"],
              ["Type", safeText(property.type) || "Property"],
              ["Bedrooms", safeText(property.bedrooms) || "-"],
              ["Bathrooms", bathrooms],
              ["Parking", parking],
              ["Floor", floor],
              ["Area", safeText(property.area) || "Area pending"],
              ["Location", safeText(property.location) || safeText(property.city) || "Location pending"],
              ["Status", safeText(property.status) || "Verification pending"],
              [
                "Description",
                safeText(property.description) ||
                  "Basic View keeps discovery simple. Expand details when the user wants the full listing information.",
              ],
            ];

            return (
              <article
                key={propertyId}
                className={`${
                  surface === "regular"
                    ? "min-h-[calc(100svh-5.25rem)] bg-transparent text-slate-950"
                    : "min-h-full overflow-hidden rounded-[1.35rem] bg-slate-950 text-white ring-1 ring-white/10"
                }`}
              >
                <div
                  className={`relative h-[70svh] min-h-[25rem] overflow-hidden bg-slate-900 ${
                    surface === "regular" ? "rounded-t-[1.65rem] shadow-xl" : "rounded-t-[1.35rem]"
                  }`}
                >
                  <img
                    src={normalizeImageSrc(property.image)}
                    alt={safeText(property.title) || "Property"}
                    className="h-full w-full object-cover"
                    onDoubleClick={toggleBasicLike}
                  />

                  <div className="absolute inset-0 bg-gradient-to-b from-slate-950/35 via-transparent to-slate-950/85" />

                  <div className="absolute left-2 top-2 z-20 flex items-center gap-1">
                    <span
                      className="grid h-6 w-6 place-items-center rounded-full bg-emerald-400 text-slate-950 shadow-md"
                      title="Verified"
                      aria-label="Verified"
                    >
                      <svg viewBox="0 0 24 24" className="h-3.5 w-3.5" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                        <path d="M5 12.5 9.5 17 19 7" />
                      </svg>
                    </span>

                    {isDemoListing && (
                      <span className="rounded-full bg-white/85 px-2 py-1 text-[10px] font-black uppercase tracking-[0.12em] text-slate-950 shadow-md">
                        Demo
                      </span>
                    )}
                  </div>

                  <div className="absolute right-0 top-0 z-20 text-right">
                    <div className="inline-grid justify-items-end rounded-bl-2xl bg-blue-700/50 px-3 py-2 shadow-[0_2px_10px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
                      <p className="max-w-[8rem] truncate text-sm font-black leading-none text-yellow-300 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                        {safeText(property.price) || "On request"}
                      </p>
                      <p className="mt-1 text-xs font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                        {safeText(property.bedrooms) || "-"} BHK
                      </p>
                    </div>
                  </div>

                  <div className="absolute bottom-0 left-0 z-20 max-w-[54%] rounded-tr-2xl bg-slate-950/55 px-3 py-2 shadow-[0_2px_10px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
                    <p className="line-clamp-1 text-xs font-black leading-none text-white/85 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                      {safeText(property.area) || "Area pending"}
                    </p>
                    <p className="mt-1 line-clamp-1 text-lg font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                      {safeText(property.location) || safeText(property.city) || "Location pending"}
                    </p>
                  </div>

                  <div className="absolute bottom-2 right-1 z-20 grid grid-cols-2 gap-1">
                    {dimensionItems.map((item) => (
                      <div
                        key={item.label}
                        className="relative grid h-8 w-8 place-items-center rounded-xl bg-slate-950/60 text-[10px] font-black text-white shadow-xl ring-1 ring-white/15 backdrop-blur"
                        title={item.label}
                      >
                        {item.icon === "bed" ? (
                          <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                            <path d="M4 11V6" />
                            <path d="M20 11V8a2 2 0 0 0-2-2h-7v5" />
                            <path d="M4 11h16v7" />
                            <path d="M4 18v-3" />
                            <path d="M8 11V8h3" />
                          </svg>
                        ) : item.icon === "bath" ? (
                          <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                            <path d="M5 11h14v3a5 5 0 0 1-5 5H10a5 5 0 0 1-5-5v-3Z" />
                            <path d="M8 11V6a3 3 0 0 1 6 0" />
                            <path d="M4 21h16" />
                          </svg>
                        ) : item.icon === "parking" ? (
                          <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                            <path d="M7 20V4h7a4 4 0 0 1 0 8H7" />
                            <path d="M7 12h7" />
                          </svg>
                        ) : (
                          <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                            <path d="M4 20h16" />
                            <path d="M6 16h12" />
                            <path d="M8 12h8" />
                            <path d="M10 8h4" />
                          </svg>
                        )}

                        <span className="absolute -right-1 -top-1 grid h-4 min-w-4 place-items-center rounded-full bg-emerald-400 px-1 text-[9px] font-black text-slate-950 ring-2 ring-slate-950">
                          {item.value}
                        </span>
                      </div>
                    ))}
                  </div>
                </div>

                <div
                  className={`${
                    surface === "regular"
                      ? "basic-view-slab rounded-b-[1.65rem] bg-white px-3 py-3 text-slate-950 shadow-xl ring-1 ring-slate-200"
                      : "basic-view-slab rounded-b-[1.35rem] bg-slate-950 px-3 py-3 text-white ring-1 ring-white/10"
                  }`}
                >
                  <div className="flex flex-nowrap items-center gap-2">
                    {[
                      {
                        label: "Like",
                        count: likeCount,
                        onClick: toggleBasicLike,
                        active: isLiked,
                        icon: (
                          <svg viewBox="0 0 24 24" className="h-5 w-5" fill={isLiked ? "currentColor" : "none"} stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                            <path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.6l-1-1a5.5 5.5 0 0 0-7.8 7.8l1 1L12 21l7.8-7.6 1-1a5.5 5.5 0 0 0 0-7.8Z" />
                          </svg>
                        ),
                      },
                      {
                        label: "Share",
                        count: shareCount,
                        onClick: handleBasicShare,
                        active: false,
                        icon: (
                          <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                            <path d="M22 2 11 13" />
                            <path d="M22 2 15 22l-4-9-9-4 20-7Z" />
                          </svg>
                        ),
                      },
                      {
                        label: "Save",
                        count: null,
                        onClick: undefined,
                        active: false,
                        icon: (
                          <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                            <path d="M6 3h12a1 1 0 0 1 1 1v17l-7-4-7 4V4a1 1 0 0 1 1-1Z" />
                          </svg>
                        ),
                      },
                    ].map((item) => (
                      <button
                        key={item.label}
                        type="button"
                        onClick={item.onClick}
                        className={`flex h-9 shrink-0 items-center gap-1.5 rounded-full px-3 text-[11px] font-black shadow-sm ring-1 transition active:scale-95 ${
                          surface === "regular"
                            ? "bg-slate-50 text-slate-950 ring-slate-200 hover:bg-slate-100"
                            : "bg-white/8 text-white ring-white/10 hover:bg-white/12"
                        } ${item.active ? "text-red-400" : ""}`}
                        title={item.label}
                        aria-label={item.label}
                      >
                        {item.icon}
                        {item.count !== null && (
                          <span className="tabular-nums">{item.count}</span>
                        )}
                      </button>
                    ))}
                  </div>

                  <h3
                    className={`mt-3 line-clamp-1 text-lg font-black leading-tight ${
                      surface === "regular" ? "text-slate-950" : "text-white"
                    }`}
                  >
                    {safeText(property.title) || "Property listing"}
                  </h3>

                  <button
                    type="button"
                    onClick={(event) => {
                      event.stopPropagation();
                      setExpandedBasicPropertyId((current) =>
                        current === propertyId ? null : propertyId
                      );
                    }}
                    className={`mt-3 flex w-full items-center justify-between border-t py-2.5 text-left transition active:scale-[0.995] ${
                      surface === "regular"
                        ? "border-slate-200 text-slate-950"
                        : "border-white/10 text-white"
                    }`}
                  >
                    <span>
                      <span className="block text-[10px] font-black uppercase tracking-[0.2em] text-emerald-500">
                        Property Details
                      </span>
                      <span
                        className={`mt-0.5 block text-xs font-semibold ${
                          surface === "regular" ? "text-slate-500" : "text-white/50"
                        }`}
                      >
                        {isExpanded ? "Minimize listing details" : "Tap to view all listing details"}
                      </span>
                    </span>
                    <span
                      className={`grid h-7 w-7 place-items-center rounded-full text-sm font-black ${
                        surface === "regular" ? "bg-slate-950 text-white" : "bg-white/10 text-white"
                      }`}
                    >
                      {isExpanded ? "-" : "+"}
                    </span>
                  </button>

                  {isExpanded && (
                    <div
                      className={`overflow-hidden border-t ${
                        surface === "regular" ? "border-slate-200" : "border-white/10"
                      }`}
                    >
                      {detailRows.map(([label, value], rowIndex) => (
                        <div
                          key={label}
                          className={`grid grid-cols-[7rem_1fr] gap-3 px-0 py-2 text-sm ${
                            surface === "regular"
                              ? rowIndex % 2 === 0
                                ? "bg-white"
                                : "bg-slate-50/70"
                              : rowIndex % 2 === 0
                                ? "bg-white/5"
                                : "bg-white/[0.025]"
                          }`}
                        >
                          <p
                            className={`pl-1 text-[10px] font-black uppercase tracking-[0.14em] ${
                              surface === "regular" ? "text-slate-400" : "text-white/40"
                            }`}
                          >
                            {label}
                          </p>
                          <p
                            className={`pr-1 font-bold leading-6 ${
                              surface === "regular" ? "text-slate-700" : "text-white/80"
                            }`}
                          >
                            {value}
                          </p>
                        </div>
                      ))}
                    </div>
                  )}
                </div>
              </article>
            );
          })}
        </div>
      </div>
    );
  }

  function renderBrowseMode() {
'@

if (-not [regex]::IsMatch($content, $basicViewPattern)) {
  throw "Could not find renderBrowseBasicView block. Stop before patching."
}

$content = [regex]::Replace($content, $basicViewPattern, $newBasicView, 1)

Set-Content -LiteralPath $file -Value $content -Encoding UTF8

cmd /c "npm run build > `"$buildOut`" 2>&1"
$code = $LASTEXITCODE

Write-Host ""
Write-Host "Backup:"
Write-Host $backup
Write-Host ""
Write-Host "Build output:"
Write-Host $buildOut
Write-Host ""

if ($code -ne 0) {
  Write-Host "Build failed. Open/send the build output file:"
  Write-Host $buildOut
  exit $code
}

Write-Host "Basic View slab with like/share counts patched. Build green."
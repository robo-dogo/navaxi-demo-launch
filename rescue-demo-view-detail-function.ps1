$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"
if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "rescue-demo-view-detail-function-$stamp.txt"
$file = Join-Path $root "app\demo-view\page.tsx"

"RESCUE demo-view detail function" | Out-File $report
"Started: $(Get-Date)" | Out-File $report -Append
"Target: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  throw "Missing app\demo-view\page.tsx"
}

Copy-Item $file "$file.bak-rescue-detail-function-$stamp" -Force
"BACKUP: $file.bak-rescue-detail-function-$stamp" | Out-File $report -Append

$lines = Get-Content -Path $file

$start = -1
for ($i = 0; $i -lt $lines.Count; $i++) {
  if ($lines[$i] -match '^\s*function\s+renderPropertyDetailExperience\s*\(') {
    $start = $i
    break
  }
}

if ($start -lt 0) {
  throw "Could not find function renderPropertyDetailExperience("
}

$end = -1
for ($i = $start + 1; $i -lt $lines.Count; $i++) {
  if ($lines[$i] -match '^\s*function\s+renderDetailMode\s*\(') {
    $end = $i
    break
  }
}

if ($end -lt 0) {
  throw "Could not find function renderDetailMode("
}

$newFunction = @'
  function renderPropertyDetailExperience(theme: "dark" | "light" = "light") {
    const dark = theme === "dark";
    const property = selectedProperty;
    const fallbackImage = safeText(property.image) || "/property1.jpg";
    const propertyTitle = safeText(property.title) || "Property detail";
    const propertyLocation = safeText(property.location) || safeText(property.city) || "Location not provided";
    const propertyPrice = safeText(property.price) || "Price on request";
    const propertyType = safeText(property.type) || "Property";
    const propertyArea = safeText(property.area) || "Area not provided";
    const propertyBedrooms = safeText(property.bedrooms) || "Bedrooms not provided";
    const propertyDescription =
      safeText(property.description) ||
      "This listing is part of the Navaxi demo browsing journey. Human verification and richer property intelligence can be layered on top after the clean demo flow is stable.";

    const returnToListings = () => {
      let mode: "grid" | "basic" = viewMode === "basic" ? "basic" : "grid";
      let scrollY = 0;

      try {
        const raw = window.sessionStorage.getItem("navaxi.demoView.sourceReturn.v1");

        if (raw) {
          const parsed = JSON.parse(raw) as {
            mode?: string;
            scrollY?: number;
          };

          mode = parsed.mode === "basic" ? "basic" : "grid";
          scrollY = typeof parsed.scrollY === "number" ? parsed.scrollY : 0;
        }
      } catch {
        // Demo-only fallback.
      }

      setActiveMode("browse");
      setViewMode(mode === "basic" ? "basic" : "photo");
      setIsOpen(false);
      setExpandedBasicPropertyId(null);
      setPropertyMediaIndex(0);

      window.setTimeout(() => {
        window.scrollTo({
          top: scrollY,
          behavior: "auto",
        });
      }, 120);
    };

    const saveCurrentProperty = () => {
      try {
        const key = "navaxi-demo-saved-listings";
        const propertyId = String(property.id);
        const raw = window.localStorage.getItem(key);
        const parsed = raw ? JSON.parse(raw) : [];
        const ids = Array.isArray(parsed) ? parsed.map(String) : [];
        const nextIds = ids.includes(propertyId)
          ? ids.filter((id) => id !== propertyId)
          : [propertyId, ...ids];

        window.localStorage.setItem(key, JSON.stringify(nextIds));
      } catch {
        // Demo-only local save.
      }
    };

    const shellClass = dark
      ? "min-h-screen bg-slate-950 text-white"
      : "min-h-screen bg-white text-slate-950";

    const panelClass = dark
      ? "bg-slate-950 text-white"
      : "bg-white text-slate-950";

    const mutedClass = dark ? "text-white/60" : "text-slate-500";

    const detailRows: Array<[string, string]> = [
      ["Price", propertyPrice],
      ["Location", propertyLocation],
      ["Type", propertyType],
      ["Bedrooms", propertyBedrooms],
      ["Area", propertyArea],
      ["Status", safeText(property.status) || "Demo visible"],
    ];

    return (
      <div className={shellClass}>
        <div className="navaxi-demo-detail-source-back-slot">
          <button
            type="button"
            onClick={returnToListings}
            className="navaxi-demo-detail-source-back-button"
            aria-label="Back to Listings"
          >
            {"<- Back to Listings"}
          </button>
        </div>

        <section
          className="relative h-[56svh] min-h-[22rem] overflow-visible bg-slate-950"
          onDoubleClick={() => setPropertyDetailLiked(true)}
        >
          <img
            src={fallbackImage}
            alt={propertyTitle}
            className="h-full w-full object-cover"
          />

          <div className="absolute inset-x-0 bottom-0 bg-gradient-to-t from-slate-950 via-slate-950/70 to-transparent px-4 pb-5 pt-24 text-white">
            <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-300">
              Verified demo listing
            </p>
            <h1 className="mt-2 text-2xl font-black leading-tight tracking-tight">
              {propertyTitle}
            </h1>
            <p className="mt-1 text-sm font-semibold text-white/75">
              {propertyLocation}
            </p>
            <p className="mt-2 text-xl font-black text-white">
              {propertyPrice}
            </p>
          </div>
        </section>

        <section className={panelClass}>
          <div className="flex flex-nowrap items-center gap-2 overflow-x-auto px-3 pb-4 pt-3">
            {[
              {
                label: "Like",
                onClick: () => setPropertyDetailLiked((current) => !current),
                active: propertyDetailLiked,
              },
              {
                label: "Share",
                onClick: () => copyDemoListingLink(property),
                active: false,
              },
              {
                label: "Save",
                onClick: saveCurrentProperty,
                active: false,
              },
            ].map((item) => (
              <button
                key={item.label}
                type="button"
                onClick={item.onClick}
                className={`shrink-0 rounded-full px-4 py-2.5 text-xs font-black shadow-sm ring-1 transition active:scale-95 ${
                  item.active
                    ? "bg-rose-500 text-white ring-rose-400"
                    : dark
                      ? "bg-white/8 text-white ring-white/10 hover:bg-white/12"
                      : "bg-slate-950 text-white ring-slate-950 hover:bg-slate-800"
                }`}
              >
                {item.label}
              </button>
            ))}
          </div>

          <div className="grid gap-3 px-3 pb-6">
            <article className={dark ? "rounded-[1.4rem] bg-white/8 p-4 ring-1 ring-white/10" : "rounded-[1.4rem] bg-slate-50 p-4 ring-1 ring-slate-200"}>
              <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-500">
                Description
              </p>
              <p className={`mt-2 text-sm font-semibold leading-6 ${mutedClass}`}>
                {propertyDescription}
              </p>
            </article>

            <article className={dark ? "rounded-[1.4rem] bg-white/8 p-4 ring-1 ring-white/10" : "rounded-[1.4rem] bg-slate-50 p-4 ring-1 ring-slate-200"}>
              <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-500">
                Details
              </p>
              <div className="mt-3 grid grid-cols-2 gap-2">
                {detailRows.map(([label, value]) => (
                  <div
                    key={label}
                    className={dark ? "rounded-2xl bg-slate-900 p-3 ring-1 ring-white/10" : "rounded-2xl bg-white p-3 ring-1 ring-slate-200"}
                  >
                    <p className="text-[10px] font-black uppercase tracking-[0.18em] text-slate-400">
                      {label}
                    </p>
                    <p className="mt-1 text-sm font-black">
                      {value}
                    </p>
                  </div>
                ))}
              </div>
            </article>

            <article className={dark ? "rounded-[1.4rem] bg-white/8 p-4 ring-1 ring-white/10" : "rounded-[1.4rem] bg-slate-50 p-4 ring-1 ring-slate-200"}>
              <div className="flex flex-wrap items-center justify-between gap-3">
                <div>
                  <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-500">
                    View in Map
                  </p>
                  <p className={`mt-1 text-xs font-semibold ${mutedClass}`}>
                    Location preview and future 3D/map intelligence.
                  </p>
                </div>
                <button
                  type="button"
                  className={dark ? "rounded-full bg-white/8 px-4 py-2.5 text-xs font-black text-white ring-1 ring-white/10" : "rounded-full bg-slate-950 px-4 py-2.5 text-xs font-black text-white ring-1 ring-slate-950"}
                >
                  Open Map
                </button>
              </div>
            </article>

            <article className={dark ? "rounded-[1.4rem] bg-emerald-300 p-4 text-slate-950" : "rounded-[1.4rem] bg-slate-950 p-4 text-white"}>
              <p className="text-[10px] font-black uppercase tracking-[0.22em] opacity-70">
                Contact Owner
              </p>
              <h2 className="mt-1 text-lg font-black">
                Request a visit or ask for more details
              </h2>
              <p className="mt-2 text-sm font-semibold opacity-75">
                Demo action only. Real owner/consultant routing will be connected through the backend workflow.
              </p>
            </article>
          </div>
        </section>
      </div>
    );
  }
'@

$out = New-Object System.Collections.Generic.List[string]

for ($i = 0; $i -lt $lines.Count; $i++) {
  if ($i -eq $start) {
    $newFunction -split "`r?`n" | ForEach-Object { $out.Add($_) }
    "PATCHED: replaced renderPropertyDetailExperience lines $($start + 1)-$($end)" | Out-File $report -Append
    $i = $end - 1
    continue
  }

  $out.Add($lines[$i])
}

$content = $out -join "`r`n"

# Ensure openProperty saves browse return state before entering detail.
if ($content -notmatch "navaxi.demoView.sourceReturn.v1") {
  $returnSaveBlock = @'
    try {
      window.sessionStorage.setItem(
        "navaxi.demoView.sourceReturn.v1",
        JSON.stringify({
          mode: viewMode === "basic" ? "basic" : "grid",
          scrollY: window.scrollY || document.documentElement.scrollTop || 0,
          savedAt: Date.now(),
        })
      );
    } catch {
      // Demo-only return state.
    }

'@

  $content = [regex]::Replace(
    $content,
    'function openProperty\(property: ShellProperty\) \{\s*',
    "function openProperty(property: ShellProperty) {`r`n$returnSaveBlock",
    1
  )

  "PATCHED: inserted return-state storage into openProperty" | Out-File $report -Append
} else {
  "SKIPPED: return-state storage already exists" | Out-File $report -Append
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $content, $utf8NoBom)

"" | Out-File $report -Append
"Post-check:" | Out-File $report -Append
Select-String -Path $file -Pattern 'function renderPropertyDetailExperience|function renderDetailMode|navaxi-demo-detail-source-back-button|setActiveMode\("browse"\)|setViewMode|function openProperty' -Context 2,5 | Out-File $report -Append

Write-Host ""
Write-Host "Detail function rescue complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-detail-function-rescue.txt"
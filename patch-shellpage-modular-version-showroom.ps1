$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-modular-version-showroom-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-modular-version-showroom-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Add modular page-version config.
# This is the local prototype of what can later become backend/admin-controlled.
$anchor = @'
const listingSteps = [
  "Human verification agreement",
  "Category and listing type",
  "Location and Google pin",
  "Price and availability",
  "Rooms and dimensions",
  "Amenities and features",
  "Media upload standards",
  "Legal notes",
  "Contact details",
  "Review and submit",
];
'@

$insert = @'
const listingSteps = [
  "Human verification agreement",
  "Category and listing type",
  "Location and Google pin",
  "Price and availability",
  "Rooms and dimensions",
  "Amenities and features",
  "Media upload standards",
  "Legal notes",
  "Contact details",
  "Review and submit",
];

type PageVersionMode = "both" | "aiOnly" | "pageOnly";

const pageVersionConfig: Record<
  ShellMode,
  {
    label: string;
    pageTitle: string;
    aiTitle: string;
    versionMode: PageVersionMode;
  }
> = {
  browse: {
    label: "Browse",
    pageTitle: "Regular property feed",
    aiTitle: "AI Browse",
    versionMode: "both",
  },
  listing: {
    label: "Listing",
    pageTitle: "Regular listing form",
    aiTitle: "AI Listing",
    versionMode: "both",
  },
  detail: {
    label: "Property Detail",
    pageTitle: "Regular property detail",
    aiTitle: "AI Detail",
    versionMode: "both",
  },
  regularDetail: {
    label: "Regular Detail",
    pageTitle: "Regular property detail",
    aiTitle: "AI comparison view",
    versionMode: "both",
  },
  chat: {
    label: "Chat",
    pageTitle: "Regular support/contact page",
    aiTitle: "AI Chat",
    versionMode: "both",
  },
  saved: {
    label: "Saved",
    pageTitle: "Regular saved properties page",
    aiTitle: "AI Saved",
    versionMode: "both",
  },
};
'@

if (-not $content.Contains($anchor)) {
  throw "Could not find listingSteps block. Stop before patching."
}

if ($content -notmatch "type PageVersionMode") {
  $content = $content.Replace($anchor, $insert)
}

# 2) Insert regular page-canvas renderer.
# This makes the page behind the chatbot match the selected shell mode.
$functionAnchor = @'
  const composer = (
'@

$pageCanvasFunction = @'
  function renderPageCanvas() {
    const config = pageVersionConfig[activeMode];

    if (config.versionMode === "aiOnly") {
      return (
        <div className="rounded-[1.5rem] bg-[#f8fafc] p-4 ring-1 ring-slate-200">
          <h2 className="text-xl font-black text-slate-950">{config.aiTitle}</h2>
          <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">
            This template is configured as AI-only. The regular page version is hidden.
          </p>
        </div>
      );
    }

    if (activeMode === "browse") {
      return (
        <div className="grid gap-4">
          <div className="flex flex-wrap items-end justify-between gap-3">
            <div>
              <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                Regular browse page
              </p>
              <h2 className="mt-1 text-2xl font-black tracking-tight text-slate-950">
                Property feed outside the AI shell
              </h2>
            </div>

            <span className="rounded-full bg-slate-950 px-4 py-2 text-xs font-black text-white">
              Version: {config.versionMode}
            </span>
          </div>

          <div className="grid grid-cols-2 gap-3 md:grid-cols-3 lg:grid-cols-4">
            {shellProperties.slice(0, 8).map((property) => (
              <button
                key={String(property.id)}
                type="button"
                onClick={() => openProperty(property)}
                className="group overflow-hidden rounded-[1.4rem] bg-white text-left shadow-sm ring-1 ring-slate-200 transition hover:-translate-y-0.5 hover:shadow-xl"
              >
                <img
                  src={normalizeImageSrc(property.image)}
                  alt={safeText(property.title) || "Property"}
                  className="h-40 w-full object-cover transition duration-500 group-hover:scale-105"
                />
                <div className="p-3">
                  <h3 className="truncate text-sm font-black text-slate-950">
                    {safeText(property.title) || "Property"}
                  </h3>
                  <p className="mt-1 truncate text-xs font-semibold text-slate-500">
                    {safeText(property.location) || safeText(property.city)}
                  </p>
                </div>
              </button>
            ))}
          </div>
        </div>
      );
    }

    if (activeMode === "listing") {
      return (
        <div className="grid gap-4">
          <div>
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
              Regular listing page
            </p>
            <h2 className="mt-1 text-2xl font-black tracking-tight text-slate-950">
              Owner listing form outside the AI shell
            </h2>
            <p className="mt-2 max-w-2xl text-sm font-semibold leading-6 text-slate-500">
              This is the non-chatbot version. The same listing schema can render as a regular
              form, an AI-guided flow, or a carousel journey.
            </p>
          </div>

          <div className="grid gap-3 md:grid-cols-2">
            {["Property", "Hotel", "B&B", "PG / Hostel", "Service", "Commercial"].map((item) => (
              <div key={item} className="rounded-[1.4rem] bg-white p-4 shadow-sm ring-1 ring-slate-200">
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-400">
                  Listing type
                </p>
                <h3 className="mt-2 text-lg font-black text-slate-950">{item}</h3>
                <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">
                  Guided fields, media rules, verification, and approval can be generated from the same template.
                </p>
              </div>
            ))}
          </div>
        </div>
      );
    }

    if ((activeMode === "detail" || activeMode === "regularDetail") && selectedProperty) {
      return (
        <div className="overflow-hidden rounded-[1.7rem] bg-[#f8fafc] shadow-inner ring-1 ring-slate-200">
          <img
            src={normalizeImageSrc(selectedProperty.image)}
            alt={safeText(selectedProperty.title) || "Property detail"}
            className="h-64 w-full object-cover md:h-80"
          />

          <div className="grid gap-5 p-4 md:grid-cols-[1fr_20rem] md:p-6">
            <div>
              <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                Regular property detail
              </p>

              <h2 className="mt-2 text-3xl font-black tracking-tight">
                {safeText(selectedProperty.title) || "Selected property"}
              </h2>

              <p className="mt-2 text-sm font-semibold text-slate-500">
                {safeText(selectedProperty.location) || safeText(selectedProperty.city)}
              </p>

              <div className="mt-4 grid grid-cols-2 gap-2 md:grid-cols-4">
                {[
                  ["Price", safeText(selectedProperty.price) || "On request"],
                  ["Type", safeText(selectedProperty.type) || "Property"],
                  ["Beds", safeText(selectedProperty.bedrooms) || "-"],
                  ["Area", safeText(selectedProperty.area) || "-"],
                ].map(([label, value]) => (
                  <div key={label} className="rounded-2xl bg-white p-3 ring-1 ring-slate-200">
                    <p className="text-[10px] font-black uppercase tracking-[0.14em] text-slate-400">
                      {label}
                    </p>
                    <p className="mt-1 text-sm font-black text-slate-950">{value}</p>
                  </div>
                ))}
              </div>

              <p className="mt-4 text-sm font-semibold leading-6 text-slate-600">
                {safeText(selectedProperty.description) ||
                  "This is the regular non-chatbot property detail version. It can be used when a business wants a normal website page instead of an AI-shell-first page."}
              </p>
            </div>

            <aside className="rounded-[1.5rem] bg-slate-950 p-4 text-white shadow-xl">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-300">
                Inquiry
              </p>
              <h3 className="mt-2 text-lg font-black">Interested?</h3>
              <p className="mt-2 text-xs font-semibold leading-5 text-white/60">
                Contact the owner, ask for a callback, or request human verification support.
              </p>

              <div className="mt-4 grid gap-2">
                <button type="button" className="rounded-full bg-emerald-400 px-4 py-3 text-sm font-black text-slate-950">
                  Contact Owner
                </button>
                <button type="button" className="rounded-full bg-white/10 px-4 py-3 text-sm font-black text-white">
                  Ask AI
                </button>
              </div>
            </aside>
          </div>
        </div>
      );
    }

    return (
      <div className="grid gap-3 md:grid-cols-3">
        {[
          ["AI shell version", "Shown inside the floating chatbot screen."],
          ["Regular page version", "Shown here in the normal website canvas."],
          ["Backend selection", "This local config can later move to admin/database controls."],
        ].map(([title, body]) => (
          <div key={title} className="rounded-[1.5rem] bg-[#f8fafc] p-4 ring-1 ring-slate-200">
            <h2 className="text-lg font-black text-slate-950">{title}</h2>
            <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">{body}</p>
          </div>
        ))}
      </div>
    );
  }

'@

if (-not $content.Contains($functionAnchor)) {
  throw "Could not find composer anchor. Stop before patching."
}

if ($content -notmatch "function renderPageCanvas") {
  $content = $content.Replace($functionAnchor, $pageCanvasFunction + $functionAnchor)
}

# 3) Replace previous canvas conditional with modular renderer.
$pattern = '(?s)<div className="mt-6">\s*\{activeMode === "regularDetail" && selectedProperty \?.*?\n\s*</div>\s*</div>\s*</section>'

$replacement = @'
<div className="mt-6">
            {renderPageCanvas()}
          </div>
        </div>
      </section>
'@

if (-not [regex]::IsMatch($content, $pattern)) {
  throw "Could not find previous visible page canvas block. Stop before patching."
}

$content = [regex]::Replace($content, $pattern, $replacement, 1)

Set-Content -LiteralPath $file -Value $content -Encoding UTF8

npm run build *> $buildOut
$code = $LASTEXITCODE

Write-Host ""
Write-Host "Backup:"
Write-Host $backup
Write-Host ""
Write-Host "Build output:"
Write-Host $buildOut
Write-Host ""

if ($code -ne 0) {
  Write-Host "Build failed. Send the build output file."
  exit $code
}

Write-Host "Shellpage modular version showroom patched. Build green."
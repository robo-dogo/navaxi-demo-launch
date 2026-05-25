$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "create-demo-view-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Ensure-Dir {
  param([string]$Path)
  if (!(Test-Path $Path)) {
    New-Item -ItemType Directory -Path $Path | Out-Null
  }
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-create-demo-view-$stamp" -Force
    Log "BACKUP: $Path.bak-create-demo-view-$stamp"
  }
}

"CREATE DEMO VIEW PATCH" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

# -------------------------------------------------------------------
# 1. Create /demo-view public presentation page.
# -------------------------------------------------------------------

$demoViewDir = Join-Path $root "app\demo-view"
Ensure-Dir $demoViewDir

$demoViewPage = Join-Path $demoViewDir "page.tsx"
Backup-File $demoViewPage

$demoViewCode = @'
"use client";

import Link from "next/link";
import { useEffect, useMemo, useState } from "react";

type DemoViewMode = "grid" | "basic" | "detail";
type AnyListing = Record<string, unknown>;

const DEMO_LISTING_KEYS = [
  "navaxi.demoVault.listings.v1",
  "navaxi-demo-listings",
  "stayfinder_saved_properties",
  "stayfinder_properties",
  "savedProperties",
  "demoProperties",
  "propertyListings",
  "listings",
];

const fallbackListings: AnyListing[] = [
  {
    id: "demo-sakchi-2bhk",
    title: "2BHK family flat near Sakchi market",
    city: "Jamshedpur",
    area: "Sakchi",
    price: "₹18,000/month",
    propertyType: "Flat",
    bedrooms: "2",
    status: "Demo verified",
    description:
      "Compact demo listing for showing how consultant-added properties appear in the public browsing experience.",
    image: "/property1.jpg",
  },
  {
    id: "demo-bistupur-office",
    title: "Commercial office space near main road",
    city: "Jamshedpur",
    area: "Bistupur",
    price: "₹42,000/month",
    propertyType: "Commercial",
    bedrooms: "Office",
    status: "Demo saved",
    description:
      "Workspace-style commercial listing for the public demo grid and basic view.",
    image: "/property2.jpg",
  },
  {
    id: "demo-mango-land",
    title: "Residential land parcel with road access",
    city: "Jamshedpur",
    area: "Mango",
    price: "₹32 lakh",
    propertyType: "Land",
    bedrooms: "Land",
    status: "Pending review",
    description:
      "Example land listing for future Build Project and consultant verification workflow.",
    image: "/property3.jpg",
  },
];

function safeText(value: unknown, fallback = "") {
  if (value === null || value === undefined || value === "") return fallback;
  return String(value);
}

function getId(listing: AnyListing, index: number) {
  return safeText(
    listing.id || listing.demoId || listing.slug || listing.propertyId,
    `demo-listing-${index}`
  );
}

function getTitle(listing: AnyListing) {
  return safeText(
    listing.title || listing.propertyTitle || listing.name || listing.listingTitle,
    "Untitled property"
  );
}

function getCity(listing: AnyListing) {
  return safeText(listing.city || listing.town || listing.district, "City pending");
}

function getArea(listing: AnyListing) {
  return safeText(
    listing.area || listing.locality || listing.location || listing.address,
    "Area pending"
  );
}

function getPrice(listing: AnyListing) {
  return safeText(listing.price || listing.rent || listing.expectedPrice, "Price pending");
}

function getType(listing: AnyListing) {
  return safeText(listing.propertyType || listing.type || listing.category, "Property");
}

function getBhk(listing: AnyListing) {
  return safeText(listing.bhk || listing.bedrooms || listing.rooms, "Info");
}

function getStatus(listing: AnyListing) {
  return safeText(
    listing.status || listing.verificationStatus || listing.approvalStatus,
    "Demo saved"
  );
}

function getDescription(listing: AnyListing) {
  return safeText(
    listing.description || listing.notes || listing.summary,
    "No detailed description added yet."
  );
}

function getImage(listing: AnyListing, index: number) {
  const value = listing.image || listing.imageUrl || listing.coverImage || listing.photo;

  if (typeof value === "string" && value.trim()) {
    return value;
  }

  if (Array.isArray(listing.images) && typeof listing.images[0] === "string") {
    return listing.images[0];
  }

  return `/property${(index % 6) + 1}.jpg`;
}

function collectListingsFromParsed(parsed: unknown, output: AnyListing[]) {
  if (Array.isArray(parsed)) {
    parsed.forEach((item) => {
      if (item && typeof item === "object") output.push(item as AnyListing);
    });
    return;
  }

  if (!parsed || typeof parsed !== "object") return;

  const record = parsed as Record<string, unknown>;

  ["listings", "properties", "items", "data", "savedProperties"].forEach((key) => {
    const value = record[key];
    if (Array.isArray(value)) {
      value.forEach((item) => {
        if (item && typeof item === "object") output.push(item as AnyListing);
      });
    }
  });
}

function loadListingsFromBrowserStorage() {
  if (typeof window === "undefined") return fallbackListings;

  const collected: AnyListing[] = [];

  for (const key of DEMO_LISTING_KEYS) {
    try {
      const raw = window.localStorage.getItem(key);
      if (!raw) continue;

      collectListingsFromParsed(JSON.parse(raw), collected);
    } catch {
      // Ignore broken demo storage values.
    }
  }

  const seen = new Set<string>();
  const unique = collected.filter((listing, index) => {
    const id = getId(listing, index);
    if (seen.has(id)) return false;
    seen.add(id);
    return true;
  });

  return unique.length > 0 ? unique : fallbackListings;
}

export default function DemoViewPage() {
  const [mode, setMode] = useState<DemoViewMode>("grid");
  const [listings, setListings] = useState<AnyListing[]>(fallbackListings);
  const [selectedId, setSelectedId] = useState("");
  const [search, setSearch] = useState("");

  useEffect(() => {
    const loaded = loadListingsFromBrowserStorage();
    setListings(loaded);
    setSelectedId(getId(loaded[0] || fallbackListings[0], 0));
  }, []);

  const filteredListings = useMemo(() => {
    const clean = search.trim().toLowerCase();
    if (!clean) return listings;

    return listings.filter((listing, index) => {
      const haystack = [
        getId(listing, index),
        getTitle(listing),
        getCity(listing),
        getArea(listing),
        getPrice(listing),
        getType(listing),
        getBhk(listing),
        getStatus(listing),
        getDescription(listing),
      ]
        .join(" ")
        .toLowerCase();

      return haystack.includes(clean);
    });
  }, [listings, search]);

  const selectedListing =
    filteredListings.find((listing, index) => getId(listing, index) === selectedId) ||
    filteredListings[0] ||
    listings[0] ||
    fallbackListings[0];

  const selectedIndex = Math.max(
    0,
    filteredListings.findIndex((listing, index) => getId(listing, index) === selectedId)
  );

  function selectListing(listing: AnyListing, index: number, nextMode?: DemoViewMode) {
    setSelectedId(getId(listing, index));
    if (nextMode) setMode(nextMode);
  }

  return (
    <main className="min-h-screen bg-slate-950 px-2 pb-6 pt-[7.2rem] text-white sm:px-3 md:px-5 md:pt-[7.8rem]">
      <section className="mx-auto max-w-7xl">
        <div className="rounded-[1.5rem] border border-white/10 bg-white/[0.06] p-3 shadow-2xl shadow-slate-950/30 backdrop-blur md:p-4">
          <div className="grid gap-3 md:grid-cols-[1.1fr_0.9fr] md:items-end">
            <div>
              <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-300">
                Navaxi Public Demo View
              </p>
              <h1 className="mt-1 text-2xl font-black tracking-tight md:text-4xl">
                Property browsing, without chatbot interference.
              </h1>
              <p className="mt-2 max-w-3xl text-xs font-semibold leading-5 text-slate-300 md:text-sm md:leading-6">
                This is the calm public demo surface: shell-style visual browsing,
                searchbar/nav placement, grid view, basic view, and property detail preview.
              </p>
            </div>

            <div className="grid grid-cols-3 gap-2">
              <button
                type="button"
                onClick={() => setMode("grid")}
                className={`rounded-2xl px-3 py-2 text-[11px] font-black uppercase tracking-[0.12em] ${
                  mode === "grid"
                    ? "bg-emerald-300 text-slate-950"
                    : "bg-white/10 text-white"
                }`}
              >
                Grid
              </button>
              <button
                type="button"
                onClick={() => setMode("basic")}
                className={`rounded-2xl px-3 py-2 text-[11px] font-black uppercase tracking-[0.12em] ${
                  mode === "basic"
                    ? "bg-emerald-300 text-slate-950"
                    : "bg-white/10 text-white"
                }`}
              >
                Basic
              </button>
              <button
                type="button"
                onClick={() => setMode("detail")}
                className={`rounded-2xl px-3 py-2 text-[11px] font-black uppercase tracking-[0.12em] ${
                  mode === "detail"
                    ? "bg-emerald-300 text-slate-950"
                    : "bg-white/10 text-white"
                }`}
              >
                Detail
              </button>
            </div>
          </div>

          <div className="mt-3 grid gap-2 md:grid-cols-[1fr_auto] md:items-center">
            <input
              value={search}
              onChange={(event) => setSearch(event.target.value)}
              placeholder="Filter demo view: 2BHK, Sakchi, land, rent, Mango..."
              className="min-h-10 rounded-2xl border border-white/10 bg-slate-900/80 px-3 text-sm font-semibold text-white outline-none placeholder:text-slate-500 focus:border-emerald-300"
            />

            <div className="flex flex-wrap gap-2">
              <Link
                href="/demo-listing"
                className="rounded-xl bg-emerald-300 px-3 py-2 text-[11px] font-black uppercase tracking-[0.12em] text-slate-950"
              >
                Add Listing
              </Link>
              <Link
                href="/consultant-workspace"
                className="rounded-xl bg-white px-3 py-2 text-[11px] font-black uppercase tracking-[0.12em] text-slate-950"
              >
                Workspace
              </Link>
              <Link
                href="/build-project"
                className="rounded-xl border border-white/15 bg-white/10 px-3 py-2 text-[11px] font-black uppercase tracking-[0.12em] text-white"
              >
                Build
              </Link>
            </div>
          </div>
        </div>

        {mode === "grid" ? (
          <section className="mt-3 grid grid-cols-2 gap-2 md:grid-cols-3 xl:grid-cols-4">
            {filteredListings.map((listing, index) => (
              <button
                key={getId(listing, index)}
                type="button"
                onClick={() => selectListing(listing, index, "detail")}
                className="group overflow-hidden rounded-[1.25rem] border border-white/10 bg-white/[0.06] text-left shadow-xl shadow-slate-950/20"
              >
                <div className="relative aspect-[4/5] overflow-hidden bg-slate-800">
                  <img
                    src={getImage(listing, index)}
                    alt={getTitle(listing)}
                    className="h-full w-full object-cover transition duration-300 group-active:scale-95 md:group-hover:scale-105"
                  />

                  <div className="absolute left-2 top-2 rounded-full bg-emerald-300/95 px-2 py-1 text-[9px] font-black uppercase tracking-[0.12em] text-slate-950">
                    {getStatus(listing)}
                  </div>

                  <div className="absolute right-2 top-2 rounded-xl bg-sky-300/95 px-2 py-1 text-right text-[10px] font-black text-slate-950">
                    <div>{getPrice(listing)}</div>
                    <div className="text-[9px] opacity-80">{getBhk(listing)}</div>
                  </div>

                  <div className="absolute inset-x-0 bottom-0 bg-gradient-to-t from-slate-950 via-slate-950/70 to-transparent p-2 pt-12">
                    <p className="text-[10px] font-black uppercase tracking-[0.14em] text-emerald-200">
                      {getType(listing)}
                    </p>
                    <h2 className="line-clamp-2 text-sm font-black leading-4">
                      {getTitle(listing)}
                    </h2>
                    <p className="mt-1 text-[11px] font-bold text-slate-300">
                      {getArea(listing)}, {getCity(listing)}
                    </p>
                  </div>
                </div>
              </button>
            ))}
          </section>
        ) : null}

        {mode === "basic" ? (
          <section className="mt-3 space-y-2">
            {filteredListings.map((listing, index) => (
              <article
                key={getId(listing, index)}
                className="grid grid-cols-[92px_1fr] gap-3 rounded-[1.25rem] border border-white/10 bg-white/[0.06] p-2 shadow-xl shadow-slate-950/20 md:grid-cols-[132px_1fr]"
              >
                <button
                  type="button"
                  onClick={() => selectListing(listing, index, "detail")}
                  className="overflow-hidden rounded-[1rem] bg-slate-800"
                >
                  <img
                    src={getImage(listing, index)}
                    alt={getTitle(listing)}
                    className="h-28 w-full object-cover md:h-32"
                  />
                </button>

                <div className="min-w-0 py-1">
                  <div className="flex flex-wrap items-center gap-1.5">
                    <span className="rounded-full bg-emerald-300 px-2 py-1 text-[9px] font-black uppercase text-slate-950">
                      {getStatus(listing)}
                    </span>
                    <span className="rounded-full bg-white/10 px-2 py-1 text-[9px] font-black uppercase text-slate-200">
                      {getType(listing)}
                    </span>
                  </div>

                  <h2 className="mt-2 line-clamp-2 text-base font-black leading-5">
                    {getTitle(listing)}
                  </h2>

                  <p className="mt-1 text-xs font-bold text-slate-300">
                    {getArea(listing)}, {getCity(listing)}
                  </p>

                  <div className="mt-2 grid grid-cols-3 gap-1.5 text-[10px] font-black text-slate-950">
                    <div className="rounded-xl bg-sky-200 p-2">{getPrice(listing)}</div>
                    <div className="rounded-xl bg-amber-200 p-2">{getBhk(listing)}</div>
                    <div className="rounded-xl bg-violet-200 p-2">{getType(listing)}</div>
                  </div>

                  <button
                    type="button"
                    onClick={() => selectListing(listing, index, "detail")}
                    className="mt-2 rounded-xl bg-white px-3 py-2 text-[10px] font-black uppercase tracking-[0.12em] text-slate-950"
                  >
                    Open Detail Preview
                  </button>
                </div>
              </article>
            ))}
          </section>
        ) : null}

        {mode === "detail" ? (
          <section className="mt-3 grid gap-3 lg:grid-cols-[1.1fr_0.9fr]">
            <article className="overflow-hidden rounded-[1.5rem] border border-white/10 bg-white/[0.06] shadow-2xl shadow-slate-950/25">
              <div className="relative aspect-[16/11] bg-slate-800">
                <img
                  src={getImage(selectedListing, selectedIndex)}
                  alt={getTitle(selectedListing)}
                  className="h-full w-full object-cover"
                />

                <div className="absolute left-3 top-3 rounded-full bg-emerald-300 px-3 py-1 text-[10px] font-black uppercase tracking-[0.14em] text-slate-950">
                  {getStatus(selectedListing)}
                </div>

                <div className="absolute right-3 top-3 rounded-2xl bg-sky-300 px-3 py-2 text-right text-xs font-black text-slate-950">
                  <div>{getPrice(selectedListing)}</div>
                  <div>{getBhk(selectedListing)}</div>
                </div>
              </div>

              <div className="p-4">
                <p className="text-[10px] font-black uppercase tracking-[0.18em] text-emerald-300">
                  {getType(selectedListing)}
                </p>
                <h2 className="mt-1 text-2xl font-black leading-7">
                  {getTitle(selectedListing)}
                </h2>
                <p className="mt-2 text-sm font-bold text-slate-300">
                  {getArea(selectedListing)}, {getCity(selectedListing)}
                </p>
                <p className="mt-3 text-sm font-semibold leading-6 text-slate-300">
                  {getDescription(selectedListing)}
                </p>

                <div className="mt-4 grid grid-cols-3 gap-2 text-xs font-black text-slate-950">
                  <div className="rounded-2xl bg-sky-200 p-3">
                    <p className="text-[9px] uppercase opacity-70">Price</p>
                    <p className="mt-1">{getPrice(selectedListing)}</p>
                  </div>
                  <div className="rounded-2xl bg-amber-200 p-3">
                    <p className="text-[9px] uppercase opacity-70">Rooms</p>
                    <p className="mt-1">{getBhk(selectedListing)}</p>
                  </div>
                  <div className="rounded-2xl bg-violet-200 p-3">
                    <p className="text-[9px] uppercase opacity-70">Type</p>
                    <p className="mt-1">{getType(selectedListing)}</p>
                  </div>
                </div>
              </div>
            </article>

            <aside className="rounded-[1.5rem] border border-white/10 bg-white/[0.06] p-4 shadow-xl shadow-slate-950/20">
              <p className="text-[10px] font-black uppercase tracking-[0.18em] text-slate-400">
                Demo Detail Panel
              </p>
              <h3 className="mt-2 text-xl font-black">How this appears in the demo</h3>
              <p className="mt-2 text-sm font-semibold leading-6 text-slate-300">
                This preview keeps the visual property experience clean and familiar:
                image, price, BHK/type, location, detail text, save/share direction,
                and consultant workflow links. Booking/payment actions are not live.
              </p>

              <div className="mt-4 grid gap-2">
                <Link
                  href="/demo-listing"
                  className="rounded-xl bg-emerald-300 px-4 py-2 text-center text-xs font-black uppercase tracking-[0.12em] text-slate-950"
                >
                  Add Another Listing
                </Link>
                <Link
                  href="/consultant-workspace"
                  className="rounded-xl bg-white px-4 py-2 text-center text-xs font-black uppercase tracking-[0.12em] text-slate-950"
                >
                  Consultant Workspace
                </Link>
                <Link
                  href="/demo-vault"
                  className="rounded-xl border border-white/15 bg-white/10 px-4 py-2 text-center text-xs font-black uppercase tracking-[0.12em] text-white"
                >
                  Demo Vault
                </Link>
              </div>
            </aside>
          </section>
        ) : null}
      </section>
    </main>
  );
}
'@

Set-Content -Path $demoViewPage -Value $demoViewCode -Encoding UTF8
Log "CREATED/UPDATED: app\demo-view\page.tsx"

# -------------------------------------------------------------------
# 2. Add /demo-view to existing promptbar allowlist.
# -------------------------------------------------------------------

$mountFile = Join-Path $root "components\ExistingPromptbarDemoMount.tsx"

if (Test-Path $mountFile) {
  Backup-File $mountFile
  $mount = Get-Content -Raw -Path $mountFile

  if ($mount -notmatch '"/demo-view"') {
    $mount = $mount.Replace(
      '"/demo-readiness",',
      '"/demo-readiness",' + "`r`n  `"/demo-view`","
    )

    Set-Content -Path $mountFile -Value $mount -Encoding UTF8
    Log "PATCHED: /demo-view added to ExistingPromptbarDemoMount allowlist"
  } else {
    Log "SKIPPED: /demo-view already in promptbar allowlist"
  }
} else {
  Log "WARNING: components\ExistingPromptbarDemoMount.tsx not found"
}

# -------------------------------------------------------------------
# 3. Add /demo-view to demo readiness board if present.
# -------------------------------------------------------------------

$readinessPage = Join-Path $root "app\demo-readiness\page.tsx"

if (Test-Path $readinessPage) {
  Backup-File $readinessPage
  $content = Get-Content -Raw -Path $readinessPage

  if ($content -notmatch "/demo-view") {
    $insert = @'
  {
    href: "/demo-view",
    label: "Demo View",
    helper: "Public visual demo: grid, basic view, and detail preview.",
    tag: "VIEW",
  },
'@

    $content = $content.Replace("const primaryLinks = [", "const primaryLinks = [`r`n$insert")
    Set-Content -Path $readinessPage -Value $content -Encoding UTF8
    Log "PATCHED: /demo-view added to demo-readiness primary links"
  } else {
    Log "SKIPPED: demo-readiness already links /demo-view"
  }
} else {
  Log "SKIPPED: app\demo-readiness\page.tsx not found"
}

Log ""
Log "SUMMARY"
Log "Created /demo-view shell-style public visual demo page."
Log "Added /demo-view to existing promptbar allowlist."
Log "Added /demo-view to demo-readiness board."
Log "Did not touch shellpage/navbar/Browse/Basic/property detail routes."
Log "Chatbot remains disabled by existing demoMode/promptbar patches."

Write-Host ""
Write-Host "Demo View patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-demo-view.txt"
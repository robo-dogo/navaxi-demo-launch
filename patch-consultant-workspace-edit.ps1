$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"
if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "consultant-workspace-edit-$stamp.txt"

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
    Copy-Item $Path "$Path.bak-consultant-edit-$stamp" -Force
    Log "BACKUP: $Path.bak-consultant-edit-$stamp"
  }
}

"CONSULTANT WORKSPACE + EDIT LISTING PATCH" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

# -------------------------------------------------------------------
# 1. Create /consultant-workspace
# -------------------------------------------------------------------

$workspaceDir = Join-Path $root "app\consultant-workspace"
Ensure-Dir $workspaceDir

$workspacePage = Join-Path $workspaceDir "page.tsx"
Backup-File $workspacePage

$workspaceCode = @'
"use client";

import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { loadDemoListings } from "@/lib/demoVault";

type AnyListing = Record<string, any>;

function safeText(value: unknown, fallback = "Not provided") {
  if (value === null || value === undefined || value === "") return fallback;
  return String(value);
}

function getListingTitle(listing: AnyListing) {
  return safeText(
    listing.title || listing.propertyTitle || listing.name || listing.listingTitle,
    "Untitled listing"
  );
}

function getListingArea(listing: AnyListing) {
  return safeText(
    listing.area || listing.locality || listing.location || listing.address || listing.city,
    "Location pending"
  );
}

function getListingPrice(listing: AnyListing) {
  return safeText(listing.price || listing.rent || listing.expectedPrice, "Price pending");
}

function getListingType(listing: AnyListing) {
  return safeText(listing.propertyType || listing.type || listing.category, "Property");
}

function getListingStatus(listing: AnyListing) {
  return safeText(listing.status || listing.verificationStatus || listing.approvalStatus, "Demo saved");
}

function getListingOwner(listing: AnyListing) {
  return safeText(listing.postedBy || listing.contactName || listing.ownerName || listing.agentName, "Consultant");
}

function loadDemoProfileName() {
  if (typeof window === "undefined") return "Consultant";

  const possibleKeys = [
    "navaxi.demo.profile.v1",
    "navaxi-demo-profile",
    "stayfinder_demo_profile",
    "demoProfile",
  ];

  for (const key of possibleKeys) {
    try {
      const raw = window.localStorage.getItem(key);
      if (!raw) continue;

      const parsed = JSON.parse(raw);
      const name = parsed?.name || parsed?.fullName || parsed?.displayName || parsed?.role;

      if (name) return String(name);
    } catch {
      // Continue trying other demo profile keys.
    }
  }

  return "Consultant";
}

export default function ConsultantWorkspacePage() {
  const [listings, setListings] = useState<AnyListing[]>([]);
  const [profileName, setProfileName] = useState("Consultant");
  const [query, setQuery] = useState("");

  useEffect(() => {
    setProfileName(loadDemoProfileName());
    setListings(loadDemoListings() as AnyListing[]);
  }, []);

  const filteredListings = useMemo(() => {
    const clean = query.trim().toLowerCase();
    if (!clean) return listings;

    return listings.filter((listing) => {
      const haystack = [
        getListingTitle(listing),
        getListingArea(listing),
        getListingPrice(listing),
        getListingType(listing),
        getListingStatus(listing),
        getListingOwner(listing),
        safeText(listing.description, ""),
      ]
        .join(" ")
        .toLowerCase();

      return haystack.includes(clean);
    });
  }, [listings, query]);

  const total = listings.length;
  const pending = listings.filter((listing) =>
    getListingStatus(listing).toLowerCase().includes("pending")
  ).length;

  return (
    <main className="min-h-screen bg-white px-3 pb-24 pt-28 text-slate-950 sm:px-4 md:px-6 md:pt-32">
      <section className="mx-auto max-w-7xl">
        <div className="rounded-[1.5rem] border border-slate-200 bg-white p-4 shadow-sm md:p-6">
          <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
            Consultant Workspace
          </p>

          <div className="mt-2 grid gap-4 md:grid-cols-[1.2fr_0.8fr] md:items-end">
            <div>
              <h1 className="text-2xl font-black tracking-tight md:text-4xl">
                Welcome, {profileName}.
              </h1>
              <p className="mt-2 max-w-3xl text-sm font-semibold leading-6 text-slate-600">
                Add, review, edit, and share demo property listings from one calm
                workspace. This is the demo version of the future consultant dashboard.
              </p>
            </div>

            <div className="grid grid-cols-3 gap-2">
              <div className="rounded-2xl bg-slate-950 p-3 text-white">
                <p className="text-[10px] font-black uppercase text-slate-300">Listings</p>
                <p className="mt-1 text-xl font-black">{total}</p>
              </div>
              <div className="rounded-2xl bg-amber-100 p-3 text-amber-900">
                <p className="text-[10px] font-black uppercase">Pending</p>
                <p className="mt-1 text-xl font-black">{pending}</p>
              </div>
              <div className="rounded-2xl bg-emerald-100 p-3 text-emerald-900">
                <p className="text-[10px] font-black uppercase">Mode</p>
                <p className="mt-1 text-xl font-black">Demo</p>
              </div>
            </div>
          </div>

          <div className="mt-4 flex flex-wrap gap-2">
            <Link
              href="/demo-listing"
              className="rounded-xl bg-slate-950 px-4 py-2 text-xs font-black uppercase tracking-[0.12em] text-white"
            >
              Upload Listing
            </Link>
            <Link
              href="/demo-vault"
              className="rounded-xl bg-emerald-300 px-4 py-2 text-xs font-black uppercase tracking-[0.12em] text-slate-950"
            >
              Open Vault
            </Link>
            <Link
              href="/"
              className="rounded-xl border border-slate-200 bg-white px-4 py-2 text-xs font-black uppercase tracking-[0.12em] text-slate-700"
            >
              Browse Feed
            </Link>
            <Link
              href="/build-project"
              className="rounded-xl border border-amber-200 bg-amber-50 px-4 py-2 text-xs font-black uppercase tracking-[0.12em] text-amber-800"
            >
              Build Project
            </Link>
          </div>
        </div>

        <div className="mt-3 rounded-[1.25rem] border border-slate-200 bg-slate-50 p-3">
          <label className="text-[10px] font-black uppercase tracking-[0.18em] text-slate-500">
            Search your workspace
          </label>
          <input
            value={query}
            onChange={(event) => setQuery(event.target.value)}
            placeholder="Search title, city, area, price, consultant, status..."
            className="mt-2 min-h-10 w-full rounded-2xl border border-slate-200 bg-white px-3 text-sm font-semibold outline-none focus:border-emerald-300"
          />
        </div>

        {filteredListings.length === 0 ? (
          <section className="mt-4 rounded-[1.5rem] border border-dashed border-slate-300 bg-white p-6 text-center">
            <h2 className="text-lg font-black">No listings in this workspace yet.</h2>
            <p className="mx-auto mt-2 max-w-xl text-sm font-semibold leading-6 text-slate-500">
              Create the first listing, save it to the demo vault, and it will appear here
              for review and editing.
            </p>
            <Link
              href="/demo-listing"
              className="mt-4 inline-flex rounded-xl bg-slate-950 px-4 py-2 text-xs font-black uppercase tracking-[0.12em] text-white"
            >
              Create First Listing
            </Link>
          </section>
        ) : (
          <section className="mt-4 grid grid-cols-1 gap-3 md:grid-cols-2 xl:grid-cols-3">
            {filteredListings.map((listing, index) => {
              const listingId = safeText(listing.id || listing.demoId || index, String(index));

              return (
                <article
                  key={listingId}
                  className="rounded-[1.25rem] border border-slate-200 bg-white p-3 shadow-sm"
                >
                  <div className="flex items-start justify-between gap-2">
                    <div>
                      <p className="text-[10px] font-black uppercase tracking-[0.16em] text-emerald-600">
                        {getListingType(listing)}
                      </p>
                      <h2 className="mt-1 text-base font-black leading-5">
                        {getListingTitle(listing)}
                      </h2>
                    </div>
                    <span className="rounded-full bg-amber-100 px-2 py-1 text-[10px] font-black text-amber-800">
                      {getListingStatus(listing)}
                    </span>
                  </div>

                  <div className="mt-3 grid grid-cols-2 gap-2 text-xs font-bold text-slate-600">
                    <div className="rounded-xl bg-slate-50 p-2">
                      <p className="text-[10px] uppercase text-slate-400">Location</p>
                      <p className="mt-1">{getListingArea(listing)}</p>
                    </div>
                    <div className="rounded-xl bg-slate-50 p-2">
                      <p className="text-[10px] uppercase text-slate-400">Price</p>
                      <p className="mt-1">{getListingPrice(listing)}</p>
                    </div>
                    <div className="rounded-xl bg-slate-50 p-2">
                      <p className="text-[10px] uppercase text-slate-400">By</p>
                      <p className="mt-1">{getListingOwner(listing)}</p>
                    </div>
                    <div className="rounded-xl bg-slate-50 p-2">
                      <p className="text-[10px] uppercase text-slate-400">ID</p>
                      <p className="mt-1 truncate">{listingId}</p>
                    </div>
                  </div>

                  <div className="mt-3 grid grid-cols-2 gap-2">
                    <Link
                      href={`/demo-edit-listing?id=${encodeURIComponent(listingId)}`}
                      className="rounded-xl bg-slate-950 px-3 py-2 text-center text-[11px] font-black uppercase tracking-[0.1em] text-white"
                    >
                      Edit
                    </Link>
                    <Link
                      href="/"
                      className="rounded-xl border border-slate-200 bg-white px-3 py-2 text-center text-[11px] font-black uppercase tracking-[0.1em] text-slate-700"
                    >
                      Feed
                    </Link>
                  </div>
                </article>
              );
            })}
          </section>
        )}
      </section>
    </main>
  );
}
'@

Set-Content -Path $workspacePage -Value $workspaceCode -Encoding UTF8
Log "CREATED/UPDATED: app\consultant-workspace\page.tsx"

# -------------------------------------------------------------------
# 2. Create /demo-edit-listing
# -------------------------------------------------------------------

$editDir = Join-Path $root "app\demo-edit-listing"
Ensure-Dir $editDir

$editPage = Join-Path $editDir "page.tsx"
Backup-File $editPage

$editCode = @'
"use client";

import Link from "next/link";
import { FormEvent, useEffect, useMemo, useState } from "react";
import { useRouter } from "next/navigation";
import { loadDemoListings, saveDemoListings } from "@/lib/demoVault";

type AnyListing = Record<string, any>;

type EditForm = {
  title: string;
  city: string;
  area: string;
  price: string;
  propertyType: string;
  status: string;
  bedrooms: string;
  description: string;
  postedBy: string;
  contactName: string;
  contactPhone: string;
};

function safeText(value: unknown, fallback = "") {
  if (value === null || value === undefined || value === "") return fallback;
  return String(value);
}

function firstValue(listing: AnyListing, keys: string[], fallback = "") {
  for (const key of keys) {
    if (listing[key] !== null && listing[key] !== undefined && listing[key] !== "") {
      return String(listing[key]);
    }
  }

  return fallback;
}

function listingToForm(listing: AnyListing): EditForm {
  return {
    title: firstValue(listing, ["title", "propertyTitle", "name", "listingTitle"]),
    city: firstValue(listing, ["city", "district", "town"]),
    area: firstValue(listing, ["area", "locality", "location", "address"]),
    price: firstValue(listing, ["price", "rent", "expectedPrice"]),
    propertyType: firstValue(listing, ["propertyType", "type", "category"], "Property"),
    status: firstValue(listing, ["status", "verificationStatus", "approvalStatus"], "Demo saved"),
    bedrooms: firstValue(listing, ["bedrooms", "bhk", "rooms"]),
    description: firstValue(listing, ["description", "notes", "summary"]),
    postedBy: firstValue(listing, ["postedBy", "agentName", "consultantName"], "Consultant"),
    contactName: firstValue(listing, ["contactName", "ownerName", "name"]),
    contactPhone: firstValue(listing, ["contactPhone", "phone", "mobile", "ownerPhone"]),
  };
}

function applyFormToListing(original: AnyListing, form: EditForm): AnyListing {
  return {
    ...original,
    title: form.title,
    propertyTitle: original.propertyTitle !== undefined ? form.title : original.propertyTitle,
    city: form.city,
    area: form.area,
    locality: original.locality !== undefined ? form.area : original.locality,
    location: form.area || form.city,
    price: form.price,
    propertyType: form.propertyType,
    type: original.type !== undefined ? form.propertyType : original.type,
    status: form.status,
    verificationStatus:
      original.verificationStatus !== undefined ? form.status : original.verificationStatus,
    bedrooms: form.bedrooms,
    bhk: original.bhk !== undefined ? form.bedrooms : original.bhk,
    description: form.description,
    postedBy: form.postedBy,
    contactName: form.contactName,
    contactPhone: form.contactPhone,
    updatedAt: new Date().toISOString(),
  };
}

export default function DemoEditListingPage() {
  const router = useRouter();
  const [listingId, setListingId] = useState("");
  const [listings, setListings] = useState<AnyListing[]>([]);
  const [form, setForm] = useState<EditForm>({
    title: "",
    city: "",
    area: "",
    price: "",
    propertyType: "Property",
    status: "Demo saved",
    bedrooms: "",
    description: "",
    postedBy: "Consultant",
    contactName: "",
    contactPhone: "",
  });
  const [statusMessage, setStatusMessage] = useState("");

  useEffect(() => {
    const params = new URLSearchParams(window.location.search);
    const id = params.get("id") || "";
    const loadedListings = loadDemoListings() as AnyListing[];

    setListingId(id);
    setListings(loadedListings);

    const found = loadedListings.find((item, index) => {
      const candidateId = safeText(item.id || item.demoId || index, String(index));
      return candidateId === id;
    });

    if (found) {
      setForm(listingToForm(found));
    }
  }, []);

  const selectedListing = useMemo(() => {
    return listings.find((item, index) => {
      const candidateId = safeText(item.id || item.demoId || index, String(index));
      return candidateId === listingId;
    });
  }, [listingId, listings]);

  function updateField<K extends keyof EditForm>(key: K, value: EditForm[K]) {
    setForm((current) => ({
      ...current,
      [key]: value,
    }));
  }

  function saveChanges(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    if (!selectedListing) {
      setStatusMessage("Could not find this listing in the demo vault.");
      return;
    }

    const nextListings = listings.map((item, index) => {
      const candidateId = safeText(item.id || item.demoId || index, String(index));
      if (candidateId !== listingId) return item;
      return applyFormToListing(item, form);
    });

    saveDemoListings(nextListings as any);
    setListings(nextListings);
    setStatusMessage("Listing updated. It is saved back to the demo vault.");
  }

  if (!selectedListing && listingId) {
    return (
      <main className="min-h-screen bg-white px-3 pb-24 pt-28 text-slate-950 sm:px-4 md:px-6 md:pt-32">
        <section className="mx-auto max-w-3xl rounded-[1.5rem] border border-slate-200 bg-white p-5 text-center shadow-sm">
          <h1 className="text-xl font-black">Listing not found</h1>
          <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">
            This listing was not found in the current demo vault storage.
          </p>
          <Link
            href="/consultant-workspace"
            className="mt-4 inline-flex rounded-xl bg-slate-950 px-4 py-2 text-xs font-black uppercase tracking-[0.12em] text-white"
          >
            Back to Workspace
          </Link>
        </section>
      </main>
    );
  }

  return (
    <main className="min-h-screen bg-white px-3 pb-24 pt-28 text-slate-950 sm:px-4 md:px-6 md:pt-32">
      <section className="mx-auto max-w-5xl">
        <div className="rounded-[1.5rem] border border-slate-200 bg-white p-4 shadow-sm md:p-6">
          <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
            Edit Listing
          </p>
          <h1 className="mt-2 text-2xl font-black tracking-tight md:text-4xl">
            Update property details.
          </h1>
          <p className="mt-2 max-w-3xl text-sm font-semibold leading-6 text-slate-600">
            This editor saves back into the same demo listing vault used by the
            workspace, admin preview, and demo listing flow.
          </p>

          <div className="mt-4 flex flex-wrap gap-2">
            <Link
              href="/consultant-workspace"
              className="rounded-xl border border-slate-200 bg-white px-4 py-2 text-xs font-black uppercase tracking-[0.12em] text-slate-700"
            >
              Workspace
            </Link>
            <Link
              href="/demo-listing"
              className="rounded-xl bg-slate-950 px-4 py-2 text-xs font-black uppercase tracking-[0.12em] text-white"
            >
              New Listing
            </Link>
            <Link
              href="/demo-vault"
              className="rounded-xl bg-emerald-300 px-4 py-2 text-xs font-black uppercase tracking-[0.12em] text-slate-950"
            >
              Vault
            </Link>
          </div>
        </div>

        <form
          onSubmit={saveChanges}
          className="mt-4 grid gap-3 rounded-[1.5rem] border border-slate-200 bg-slate-50 p-3 shadow-sm md:grid-cols-2 md:p-4"
        >
          {[
            ["title", "Title", "2BHK flat near Sakchi market"],
            ["city", "City", "Jamshedpur"],
            ["area", "Area / Locality", "Sakchi"],
            ["price", "Price", "₹18,000/month"],
            ["propertyType", "Property Type", "Flat / House / Land"],
            ["status", "Status", "Demo saved / Pending review"],
            ["bedrooms", "BHK / Bedrooms", "2"],
            ["postedBy", "Posted By", "Consultant name"],
            ["contactName", "Contact Name", "Owner / consultant"],
            ["contactPhone", "Contact Phone", "Phone number"],
          ].map(([key, label, placeholder]) => (
            <label key={key} className="text-xs font-black uppercase tracking-[0.12em] text-slate-500">
              {label}
              <input
                value={form[key as keyof EditForm]}
                onChange={(event) => updateField(key as keyof EditForm, event.target.value)}
                placeholder={placeholder}
                className="mt-1 min-h-10 w-full rounded-2xl border border-slate-200 bg-white px-3 text-sm font-semibold normal-case tracking-normal text-slate-950 outline-none focus:border-emerald-300"
              />
            </label>
          ))}

          <label className="text-xs font-black uppercase tracking-[0.12em] text-slate-500 md:col-span-2">
            Description / Notes
            <textarea
              value={form.description}
              onChange={(event) => updateField("description", event.target.value)}
              placeholder="Important listing notes, landmark, condition, furnishing, availability..."
              className="mt-1 min-h-28 w-full rounded-2xl border border-slate-200 bg-white px-3 py-3 text-sm font-semibold normal-case tracking-normal text-slate-950 outline-none focus:border-emerald-300"
            />
          </label>

          {statusMessage ? (
            <div className="rounded-2xl bg-emerald-100 p-3 text-sm font-bold text-emerald-900 md:col-span-2">
              {statusMessage}
            </div>
          ) : null}

          <div className="flex flex-wrap gap-2 md:col-span-2">
            <button
              type="submit"
              className="rounded-xl bg-slate-950 px-4 py-2 text-xs font-black uppercase tracking-[0.12em] text-white"
            >
              Save Changes
            </button>
            <Link
              href="/consultant-workspace"
              className="rounded-xl border border-slate-200 bg-white px-4 py-2 text-xs font-black uppercase tracking-[0.12em] text-slate-700"
            >
              Back to Workspace
            </Link>
          </div>
        </form>
      </section>
    </main>
  );
}
'@

Set-Content -Path $editPage -Value $editCode -Encoding UTF8
Log "CREATED/UPDATED: app\demo-edit-listing\page.tsx"

# -------------------------------------------------------------------
# 3. Patch /create-account to point Consultant to workspace.
# -------------------------------------------------------------------

$createAccountPage = Join-Path $root "app\create-account\page.tsx"
if (Test-Path $createAccountPage) {
  Backup-File $createAccountPage
  $content = Get-Content -Raw -Path $createAccountPage

  $content = $content.Replace(
    'href: "/demo-accounts?role=consultant",',
    'href: "/consultant-workspace",'
  )

  Set-Content -Path $createAccountPage -Value $content -Encoding UTF8
  Log "PATCHED: app\create-account\page.tsx consultant path now opens /consultant-workspace"
} else {
  Log "SKIPPED: app\create-account\page.tsx not found"
}

# -------------------------------------------------------------------
# 4. Patch /demo-accounts to surface consultant workspace link.
# Safe text-only/anchor injection near existing demo-accounts mentions.
# -------------------------------------------------------------------

$demoAccountsPage = Join-Path $root "app\demo-accounts\page.tsx"
if (Test-Path $demoAccountsPage) {
  Backup-File $demoAccountsPage
  $content = Get-Content -Raw -Path $demoAccountsPage

  if ($content -notmatch "/consultant-workspace") {
    $content = $content.Replace(
      'href="/demo-listing"',
      'href="/consultant-workspace"'
    )

    Log "PATCHED: app\demo-accounts\page.tsx first demo-listing link redirected to consultant workspace"
  } else {
    Log "SKIPPED: demo-accounts already links to consultant workspace"
  }

  Set-Content -Path $demoAccountsPage -Value $content -Encoding UTF8
} else {
  Log "SKIPPED: app\demo-accounts\page.tsx not found"
}

# -------------------------------------------------------------------
# 5. Hide remaining fullscreen/shellpage links from demo-listing.
# Do not delete routes/code.
# -------------------------------------------------------------------

$demoListingPage = Join-Path $root "app\demo-listing\page.tsx"
if (Test-Path $demoListingPage) {
  Backup-File $demoListingPage
  $content = Get-Content -Raw -Path $demoListingPage

  $content = [regex]::Replace(
    $content,
    '(?s)\s*<a\s+href="/demo-fullscreen"\s+className="[^"]*">\s*Fullscreen Workspace\s*</a>',
    ''
  )

  $content = [regex]::Replace(
    $content,
    '(?s)\s*<a\s+href="/shellpage"\s+className="[^"]*">\s*Shellpage\s*</a>',
    ''
  )

  Set-Content -Path $demoListingPage -Value $content -Encoding UTF8
  Log "PATCHED: app\demo-listing\page.tsx hidden fullscreen/shellpage links if exact anchors matched"
} else {
  Log "SKIPPED: app\demo-listing\page.tsx not found"
}

Log ""
Log "SUMMARY"
Log "Created /consultant-workspace."
Log "Created /demo-edit-listing?id=..."
Log "Edit listing saves through existing saveDemoListings()."
Log "Create Account consultant path points to /consultant-workspace."
Log "Remaining demo-listing fullscreen/shellpage links hidden where matched."
Log "No shellpage/navbar/Browse/property detail geometry patched."

Write-Host ""
Write-Host "Consultant workspace + edit listing patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Next: run npm run dev and test consultant workspace + edit."
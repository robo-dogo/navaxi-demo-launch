"use client";

import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { loadDemoListings } from "@/lib/demoVault";
import { getCurrentSessionUser, getProfileByUserId } from "@/lib/accountProfileStore";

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
  return "Consultant";
}

export default function ConsultantWorkspacePage() {
  const [listings, setListings] = useState<AnyListing[]>([]);
  const [profileName, setProfileName] = useState("Consultant");
  const [query, setQuery] = useState("");

  useEffect(() => {
    setProfileName(loadDemoProfileName());
    setListings(loadDemoListings() as AnyListing[]);

    getCurrentSessionUser()
      .then((user) => {
        if (!user) return null;
        return getProfileByUserId(user.id);
      })
      .then((profile) => {
        if (profile?.full_name) {
          setProfileName(profile.full_name);
        }
      })
      .catch(() => undefined);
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

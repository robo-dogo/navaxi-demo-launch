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
            ["price", "Price", "â‚¹18,000/month"],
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

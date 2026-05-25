"use client";

import DemoWorkspaceNav from "@/components/DemoWorkspaceNav";

import { useMemo, useState } from "react";
import {
  addDemoListing,
  createDemoListing,
  recordDemoEvent,
  type DemoPosterType,
} from "@/lib/demoVault";
import { saveCentralDemoListing } from "@/lib/demoCentralStore";
import { saveDemoEvent } from "@/lib/demoEventStore";

type ListingForm = {
  title: string;
  city: string;
  location: string;
  price: string;
  type: string;
  bedrooms: string;
  area: string;
  image: string;
  description: string;
  status: string;
  postedBy: string;
  posterType: DemoPosterType;
  notes: string;
};

const demoImages = [
  "/property1.jpg",
  "/property2.jpg",
  "/property3.jpg",
  "/property4.jpg",
  "/property5.jpg",
  "/property6.jpg",
];

const initialForm: ListingForm = {
  title: "Demo 2BHK Apartment",
  city: "Jamshedpur",
  location: "Central Jamshedpur",
  price: "â‚¹28,000/month",
  type: "Apartment",
  bedrooms: "2",
  area: "1200 sq.ft",
  image: "/property1.jpg",
  description:
    "A demo property lead created during the Navaxi AI walkthrough. This listing is saved to the Demo Data Vault and can be exported later.",
  status: "Demo verification pending",
  postedBy: "Demo Consultant",
  posterType: "consultant",
  notes: "",
};

function Field({
  label,
  value,
  onChange,
  placeholder,
  multiline = false,
}: {
  label: string;
  value: string;
  onChange: (value: string) => void;
  placeholder?: string;
  multiline?: boolean;
}) {
  return (
    <label className="grid gap-1">
      <span className="text-[10px] font-black uppercase tracking-[0.16em] text-slate-400">
        {label}
      </span>

      {multiline ? (
        <textarea
          value={value}
          onChange={(event) => onChange(event.target.value)}
          placeholder={placeholder}
          className="min-h-28 rounded-[1rem] border border-slate-200 bg-slate-50 px-4 py-3 text-sm font-bold leading-6 outline-none focus:border-emerald-400"
        />
      ) : (
        <input
          value={value}
          onChange={(event) => onChange(event.target.value)}
          placeholder={placeholder}
          className="rounded-[1rem] border border-slate-200 bg-slate-50 px-4 py-3 text-sm font-bold outline-none focus:border-emerald-400"
        />
      )}
    </label>
  );
}

export default function DemoListingPage() {
  const [form, setForm] = useState<ListingForm>(initialForm);
  const [savedListingId, setSavedListingId] = useState("");
  const [message, setMessage] = useState("Demo listing form ready.");
  const [stage, setStage] = useState<"form" | "review" | "saved">("form");

  const missingFields = useMemo(() => {
    const missing: string[] = [];

    if (!form.title.trim()) missing.push("title");
    if (!form.city.trim()) missing.push("city");
    if (!form.location.trim()) missing.push("location");
    if (!form.price.trim()) missing.push("price");
    if (!form.type.trim()) missing.push("property type");
    if (!form.bedrooms.trim()) missing.push("bedrooms");
    if (!form.area.trim()) missing.push("area");
    if (!form.image.trim()) missing.push("image");
    if (!form.postedBy.trim()) missing.push("posted by");

    return missing;
  }, [form]);

  function updateField<K extends keyof ListingForm>(key: K, value: ListingForm[K]) {
    setForm((current) => ({
      ...current,
      [key]: value,
    }));
  }

  function goToReview() {
    if (missingFields.length > 0) {
      setMessage(`Needs: ${missingFields.join(", ")}.`);
      return;
    }

    setStage("review");
    setMessage("Review the listing before saving it to Demo Vault.");
  }

  async function saveListing() {
    if (missingFields.length > 0) {
      setStage("form");
      setMessage(`Needs: ${missingFields.join(", ")}.`);
      return;
    }

    const listing = createDemoListing(
      {
        title: form.title.trim(),
        city: form.city.trim(),
        location: form.location.trim(),
        price: form.price.trim(),
        type: form.type.trim(),
        bedrooms: form.bedrooms.trim(),
        area: form.area.trim(),
        image: form.image.trim(),
        description: form.description.trim(),
        status: form.status.trim() || "Demo verification pending",
        postedBy: form.postedBy.trim(),
        posterType: form.posterType,
        notes: form.notes.trim(),
      },
      "demo_form"
    );

    addDemoListing(listing);

    let centralSaveWorked = false;

    try {
      await saveCentralDemoListing(
        {
          localListingId: listing.id,
          title: form.title.trim(),
          city: form.city.trim(),
          location: form.location.trim(),
          price: form.price.trim(),
          type: form.type.trim(),
          bedrooms: form.bedrooms.trim(),
          area: form.area.trim(),
          image: form.image.trim(),
          description: form.description.trim(),
          status: form.status.trim() || "Demo verification pending",
          postedBy: form.postedBy.trim(),
          posterType: form.posterType,
          notes: form.notes.trim(),
          sourcePage: "demo-listing",
          savedAt: new Date().toISOString(),
        },
        form.postedBy.trim() || "Demo Team Member"
      );

      centralSaveWorked = true;
    } catch (error) {
      console.error("Central demo save failed:", error);
    }

    recordDemoEvent("listing_created", {
      listingId: listing.id,
      actorName: listing.postedBy,
      actorType: listing.posterType,
      sourcePage: "demo-listing",
      meta: {
        title: listing.title,
        city: listing.city,
        route: "/demo-listing",
      },
    });

    setSavedListingId(listing.id);
    setStage("saved");
    void saveDemoEvent({
      event_type: "listing_saved",
      page: "/demo-listing",
      mode: "listing",
      journey: "listing_journey",
      stage: centralSaveWorked ? "central_save_complete" : "local_fallback_save",
      entity_type: "listing",
      entity_id: listing.id,
      actor_role: "demo_user",
      intent_category: "sell_property",
      intent_strength: centralSaveWorked ? 0.95 : 0.7,
      metadata: {
        title: listing.title,
        city: listing.city,
        location: listing.location,
        price: listing.price,
        type: listing.type,
        centralSaveWorked,
      },
    }).catch((error) => {
      console.error("Demo listing save event failed:", error);
    });

    setMessage(centralSaveWorked ? "Listing saved to Demo Vault and central shared storage." : "Listing saved locally to Demo Vault. Central shared storage did not save.");
  }

  function resetForm() {
    setForm(initialForm);
    setSavedListingId("");
    setStage("form");
    setMessage("Ready for a new demo listing.");
  }

  function copyDemoShareText() {
    const text = `Navaxi AI demo listing: ${form.title} â€” ${form.location}, ${form.city}. Price: ${form.price}. Open demo: ${window.location.origin}/demo-vault`;

    navigator.clipboard
      .writeText(text)
      .then(() => {
        recordDemoEvent("listing_shared", {
          listingId: savedListingId || undefined,
          actorName: form.postedBy,
          actorType: form.posterType,
          sourcePage: "demo-listing",
          meta: {
            method: "copy_demo_text",
          },
        });

        setMessage("Demo share text copied.");
      })
      .catch(() => setMessage("Could not copy share text."));
  }

  return (
    <main className="min-h-screen bg-slate-100 px-4 py-6 text-slate-950">
      <DemoWorkspaceNav />
      <section className="mx-auto max-w-7xl">
        <div className="rounded-[2rem] bg-slate-950 p-5 text-white shadow-xl">
          <p className="text-[11px] font-black uppercase tracking-[0.24em] text-emerald-300">
            Navaxi AI Demo Listing Journey
          </p>

          <h1 className="mt-3 text-3xl font-black tracking-tight md:text-5xl">
            Create a Demo Property Lead
          </h1>

          <p className="mt-3 max-w-3xl text-sm font-semibold leading-6 text-white/65">
            This is the demo-safe listing journey. It saves property leads into the Demo Data Vault
            so the team does not lose useful test/demo data.
          </p>

          <div className="mt-5 flex flex-wrap gap-2">
            <button
              type="button"
              onClick={() => setStage("form")}
              className={`rounded-full px-4 py-2 text-xs font-black shadow-sm ${
                stage === "form" ? "bg-emerald-400 text-slate-950" : "bg-white/10 text-white ring-1 ring-white/15"
              }`}
            >
              Form
            </button>

            <button
              type="button"
              onClick={goToReview}
              className={`rounded-full px-4 py-2 text-xs font-black shadow-sm ${
                stage === "review" ? "bg-emerald-400 text-slate-950" : "bg-white/10 text-white ring-1 ring-white/15"
              }`}
            >
              Review
            </button>

            <a
              href="/demo-vault"
              className="rounded-full bg-white px-4 py-2 text-xs font-black text-slate-950 shadow-sm"
            >
              Open Demo Vault
            </a>

            <a
              href="/demo-admin"
              className="rounded-full bg-yellow-300 px-4 py-2 text-xs font-black text-slate-950 shadow-sm"
            >
              Open Admin Preview
            </a>
            <a
              href="/demo-fullscreen"
              className="rounded-full bg-emerald-300 px-4 py-2 text-xs font-black text-slate-950 shadow-sm"
            >
              Fullscreen Workspace
            </a>

            <a
              href="/shellpage"
              className="rounded-full bg-white/10 px-4 py-2 text-xs font-black text-white ring-1 ring-white/15"
            >
              Open Shellpage
            </a>
          </div>

          <p className="mt-4 rounded-2xl bg-white/8 px-4 py-3 text-sm font-semibold text-white/75 ring-1 ring-white/10">
            {message}
          </p>
        </div>

        {stage === "form" && (
          <section className="mt-5 grid gap-5 lg:grid-cols-[minmax(0,1.15fr)_minmax(22rem,0.85fr)]">
            <div className="rounded-[2rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
                Property information
              </p>

              <h2 className="mt-2 text-2xl font-black">Minimum useful listing details</h2>

              <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">
                Keep this simple enough for the team to post leads quickly. More fields can come
                later after feedback.
              </p>

              <div className="mt-5 grid gap-3 md:grid-cols-2">
                <Field
                  label="Title"
                  value={form.title}
                  onChange={(value) => updateField("title", value)}
                  placeholder="Example: 2BHK near Sakchi"
                />

                <Field
                  label="Price"
                  value={form.price}
                  onChange={(value) => updateField("price", value)}
                  placeholder="â‚¹28,000/month"
                />

                <Field
                  label="City"
                  value={form.city}
                  onChange={(value) => updateField("city", value)}
                  placeholder="Enter city"
                />

                <Field
                  label="Location"
                  value={form.location}
                  onChange={(value) => updateField("location", value)}
                  placeholder="Sakchi / Bistupur / Mango"
                />

                <Field
                  label="Property type"
                  value={form.type}
                  onChange={(value) => updateField("type", value)}
                  placeholder="Apartment / House / Plot"
                />

                <Field
                  label="Bedrooms"
                  value={form.bedrooms}
                  onChange={(value) => updateField("bedrooms", value)}
                  placeholder="2"
                />

                <Field
                  label="Area"
                  value={form.area}
                  onChange={(value) => updateField("area", value)}
                  placeholder="1200 sq.ft"
                />

                <Field
                  label="Posted by"
                  value={form.postedBy}
                  onChange={(value) => updateField("postedBy", value)}
                  placeholder="Consultant name"
                />

                <label className="grid gap-1">
                  <span className="text-[10px] font-black uppercase tracking-[0.16em] text-slate-400">
                    Poster type
                  </span>
                  <select
                    value={form.posterType}
                    onChange={(event) => updateField("posterType", event.target.value as DemoPosterType)}
                    className="rounded-[1rem] border border-slate-200 bg-slate-50 px-4 py-3 text-sm font-bold outline-none focus:border-emerald-400"
                  >
                    <option value="consultant">Consultant</option>
                    <option value="admin">Admin</option>
                    <option value="regular">Regular</option>
                    <option value="unknown">Unknown</option>
                  </select>
                </label>

                <Field
                  label="Status"
                  value={form.status}
                  onChange={(value) => updateField("status", value)}
                  placeholder="Demo verification pending"
                />

                <div className="md:col-span-2">
                  <Field
                    label="Description"
                    value={form.description}
                    onChange={(value) => updateField("description", value)}
                    multiline
                  />
                </div>

                <div className="md:col-span-2">
                  <Field
                    label="Internal notes"
                    value={form.notes}
                    onChange={(value) => updateField("notes", value)}
                    placeholder="Optional team/admin note"
                    multiline
                  />
                </div>
              </div>

              <div className="mt-5 flex flex-wrap gap-2">
                <button
                  type="button"
                  onClick={goToReview}
                  className="rounded-full bg-slate-950 px-5 py-3 text-sm font-black text-white"
                >
                  Review Listing
                </button>

                <button
                  type="button"
                  onClick={resetForm}
                  className="rounded-full bg-white px-5 py-3 text-sm font-black text-slate-950 ring-1 ring-slate-200"
                >
                  Reset Form
                </button>
              </div>
            </div>

            <aside className="grid gap-5">
              <section className="rounded-[2rem] bg-white p-4 shadow-sm ring-1 ring-slate-200">
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
                  Demo image
                </p>

                <img
                  src={form.image}
                  alt={form.title}
                  className="mt-3 h-64 w-full rounded-[1.5rem] object-cover"
                />

                <div className="mt-3 grid grid-cols-3 gap-2">
                  {demoImages.map((image) => (
                    <button
                      key={image}
                      type="button"
                      onClick={() => updateField("image", image)}
                      className={`overflow-hidden rounded-[1rem] ring-2 ${
                        form.image === image ? "ring-emerald-400" : "ring-transparent"
                      }`}
                    >
                      <img src={image} alt={image} className="h-20 w-full object-cover" />
                    </button>
                  ))}
                </div>
              </section>

              <section className="rounded-[2rem] bg-white p-4 shadow-sm ring-1 ring-slate-200">
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
                  Missing fields
                </p>

                {missingFields.length === 0 ? (
                  <p className="mt-3 rounded-[1.25rem] bg-emerald-50 p-3 text-sm font-black text-emerald-700">
                    Ready for review.
                  </p>
                ) : (
                  <div className="mt-3 grid gap-2">
                    {missingFields.map((field) => (
                      <p
                        key={field}
                        className="rounded-[1rem] bg-red-50 px-3 py-2 text-sm font-bold text-red-700"
                      >
                        Needs: {field}
                      </p>
                    ))}
                  </div>
                )}
              </section>
            </aside>
          </section>
        )}

        {stage === "review" && (
          <section className="mt-5 grid gap-5 lg:grid-cols-[minmax(0,1fr)_minmax(22rem,0.75fr)]">
            <div className="overflow-hidden rounded-[2rem] bg-white shadow-sm ring-1 ring-slate-200">
              <img src={form.image} alt={form.title} className="h-96 w-full object-cover" />

              <div className="p-5">
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
                  Review listing
                </p>

                <h2 className="mt-2 text-3xl font-black">{form.title}</h2>

                <p className="mt-2 text-sm font-semibold text-slate-500">
                  {form.area} Â· {form.location}, {form.city}
                </p>

                <div className="mt-4 grid gap-2 sm:grid-cols-2">
                  {[
                    ["Price", form.price],
                    ["Type", form.type],
                    ["Bedrooms", form.bedrooms],
                    ["Status", form.status],
                    ["Posted by", form.postedBy],
                    ["Poster type", form.posterType],
                  ].map(([label, value]) => (
                    <div key={label} className="rounded-[1rem] bg-slate-50 p-3 ring-1 ring-slate-100">
                      <p className="text-[10px] font-black uppercase tracking-[0.14em] text-slate-400">
                        {label}
                      </p>
                      <p className="mt-1 text-sm font-black text-slate-800">{value}</p>
                    </div>
                  ))}
                </div>

                <p className="mt-4 text-sm font-semibold leading-6 text-slate-600">
                  {form.description}
                </p>

                <div className="mt-5 flex flex-wrap gap-2">
                  <button
                    type="button"
                    onClick={saveListing}
                    className="rounded-full bg-emerald-400 px-5 py-3 text-sm font-black text-slate-950"
                  >
                    Save to Demo Vault
                  </button>

                  <button
                    type="button"
                    onClick={() => setStage("form")}
                    className="rounded-full bg-white px-5 py-3 text-sm font-black text-slate-950 ring-1 ring-slate-200"
                  >
                    Edit
                  </button>
                </div>
              </div>
            </div>

            <aside className="rounded-[2rem] bg-slate-950 p-5 text-white shadow-xl">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-300">
                What happens next
              </p>

              <div className="mt-4 grid gap-2">
                {[
                  "Listing is saved to the Demo Data Vault.",
                  "Activity log records listing_created.",
                  "Admin Preview can see the listing.",
                  "Export JSON can preserve this record.",
                  "Later, shellpage feed can be wired to read from the vault.",
                ].map((item) => (
                  <div
                    key={item}
                    className="rounded-[1rem] bg-white/8 px-3 py-2 text-sm font-bold text-white/75 ring-1 ring-white/10"
                  >
                    {item}
                  </div>
                ))}
              </div>
            </aside>
          </section>
        )}

        {stage === "saved" && (
          <section className="mt-5 rounded-[2rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
            <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
              Saved
            </p>

            <h2 className="mt-2 text-3xl font-black">Listing saved to Demo Vault</h2>

            <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">
              Listing ID: {savedListingId}
            </p>

            <div className="mt-5 flex flex-wrap gap-2">
              <a
                href="/demo-vault"
                className="rounded-full bg-emerald-400 px-5 py-3 text-sm font-black text-slate-950"
              >
                Open Demo Vault
              </a>

              <a
                href="/demo-admin"
                className="rounded-full bg-yellow-300 px-5 py-3 text-sm font-black text-slate-950"
              >
                Open Admin Preview
              </a>

              <a
                href="/shellpage"
                className="rounded-full bg-slate-950 px-5 py-3 text-sm font-black text-white"
              >
                Open Shellpage
              </a>

              <button
                type="button"
                onClick={copyDemoShareText}
                className="rounded-full bg-white px-5 py-3 text-sm font-black text-slate-950 ring-1 ring-slate-200"
              >
                Copy Demo Share Text
              </button>

              <button
                type="button"
                onClick={resetForm}
                className="rounded-full bg-white px-5 py-3 text-sm font-black text-slate-950 ring-1 ring-slate-200"
              >
                Create Another Listing
              </button>
            </div>
          </section>
        )}
      </section>
    </main>
  );
}





"use client";

import { FormEvent, useEffect, useState } from "react";
import { properties } from "@/data/properties";

type ShellMode = "browse" | "listing" | "detail" | "regularDetail" | "chat" | "saved";

type ShellProperty = {
  id: string | number;
  title?: string;
  location?: string;
  city?: string;
  price?: string | number;
  type?: string;
  bedrooms?: string | number;
  bathrooms?: string | number;
  area?: string | number;
  image?: string;
  description?: string;
  [key: string]: unknown;
};

type ChatMessage = {
  id: string;
  role: "user" | "assistant";
  text: string;
};

const businessModes: Array<{ id: ShellMode; label: string; short: string }> = [
  { id: "browse", label: "AI Browse", short: "B" },
  { id: "listing", label: "AI List", short: "L" },
  { id: "detail", label: "AI Detail", short: "D" },
  { id: "regularDetail", label: "Regular Detail", short: "R" },
];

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

function makeId(prefix: string) {
  return `${prefix}-${Date.now()}-${Math.random().toString(16).slice(2)}`;
}

function safeText(value: unknown): string {
  if (value === null || value === undefined) return "";
  if (typeof value === "boolean") return value ? "Yes" : "No";
  return String(value);
}

function normalizeImageSrc(image?: string): string {
  if (!image) return "/property1.jpg";
  if (image.startsWith("/")) return image;
  return `/${image}`;
}

export default function ShellPage() {
  const shellProperties = properties as ShellProperty[];

  const [isOpen, setIsOpen] = useState(true);
  const [activeMode, setActiveMode] = useState<ShellMode>("browse");
  const [selectedPropertyId, setSelectedPropertyId] = useState<string>(
    shellProperties[0]?.id ? String(shellProperties[0].id) : ""
  );
  const [query, setQuery] = useState("");
  const [viewMode, setViewMode] = useState<"photo" | "basic">("photo");
  const [messages, setMessages] = useState<ChatMessage[]>([
    {
      id: "welcome",
      role: "assistant",
      text:
        "Shellpage law: promptbar and chatbot panel share one fixed shell layer. Only inner payloads scroll.",
    },
  ]);

  useEffect(() => {
    const oldBodyOverflow = document.body.style.overflow;
    const oldHtmlOverflow = document.documentElement.style.overflow;
    const oldBodyOverscroll = document.body.style.overscrollBehavior;
    const oldHtmlOverscroll = document.documentElement.style.overscrollBehavior;

    if (isOpen) {
      document.body.style.overflow = "hidden";
      document.documentElement.style.overflow = "hidden";
      document.body.style.overscrollBehavior = "none";
      document.documentElement.style.overscrollBehavior = "none";
    }

    return () => {
      document.body.style.overflow = oldBodyOverflow;
      document.documentElement.style.overflow = oldHtmlOverflow;
      document.body.style.overscrollBehavior = oldBodyOverscroll;
      document.documentElement.style.overscrollBehavior = oldHtmlOverscroll;
    };
  }, [isOpen]);

  const selectedProperty =
    shellProperties.find((property) => String(property.id) === selectedPropertyId) ||
    shellProperties[0];

  function openMode(mode: ShellMode) {
    setActiveMode(mode);
    setIsOpen(true);
  }

  function openProperty(property: ShellProperty) {
    setSelectedPropertyId(String(property.id));
    setActiveMode("detail");
    setIsOpen(true);
  }

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    const cleanQuery = query.trim();
    if (!cleanQuery) return;

    const lower = cleanQuery.toLowerCase();

    if (lower.includes("list")) {
      setActiveMode("listing");
    } else if (lower.includes("property") || lower.includes("home") || lower.includes("flat")) {
      setActiveMode("browse");
    } else {
      setActiveMode("chat");
    }

    setMessages((current) => [
      ...current,
      { id: makeId("user"), role: "user", text: cleanQuery },
      {
        id: makeId("assistant"),
        role: "assistant",
        text:
          lower.includes("list")
            ? "Listing mode opened inside the attached shell layer."
            : "Shell mode updated. The promptbar and panel should not jump.",
      },
    ]);

    setIsOpen(true);
    setQuery("");
  }

  function renderBrowseMode() {
    return (
      <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-3">
        <div className="shrink-0 rounded-[1.35rem] bg-white/8 p-3 ring-1 ring-white/10">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div>
              <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-300">
                Browse payload
              </p>
              <h2 className="mt-1 text-lg font-black text-white">
                Property grid inside fixed attached shell
              </h2>
            </div>

            <button
              type="button"
              onClick={() => setViewMode((current) => (current === "photo" ? "basic" : "photo"))}
              className="rounded-full bg-white px-3 py-2 text-xs font-black text-slate-950 shadow-sm transition active:scale-95"
            >
              {viewMode === "photo" ? "Photo Grid" : "Basic List"}
            </button>
          </div>
        </div>

        <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
          {viewMode === "photo" ? (
            <div className="grid grid-cols-2 gap-2 sm:grid-cols-3 lg:grid-cols-4">
              {shellProperties.slice(0, 12).map((property) => (
                <button
                  key={String(property.id)}
                  type="button"
                  onClick={() => openProperty(property)}
                  className="group overflow-hidden rounded-[1.35rem] bg-white/8 text-left ring-1 ring-white/10 transition hover:bg-white/12"
                >
                  <div className="aspect-[4/5] overflow-hidden bg-slate-900">
                    <img
                      src={normalizeImageSrc(property.image)}
                      alt={safeText(property.title) || "Property"}
                      className="h-full w-full object-cover transition duration-500 group-hover:scale-105"
                    />
                  </div>

                  <div className="p-3">
                    <h3 className="truncate text-xs font-black text-white">
                      {safeText(property.title) || "Property"}
                    </h3>
                    <p className="mt-1 truncate text-[11px] font-semibold text-white/50">
                      {safeText(property.location) || safeText(property.city)}
                    </p>
                  </div>
                </button>
              ))}
            </div>
          ) : (
            <div className="grid gap-2">
              {shellProperties.slice(0, 10).map((property) => (
                <button
                  key={String(property.id)}
                  type="button"
                  onClick={() => openProperty(property)}
                  className="flex items-center gap-3 rounded-[1.25rem] bg-white/8 p-2 text-left ring-1 ring-white/10 transition hover:bg-white/12"
                >
                  <img
                    src={normalizeImageSrc(property.image)}
                    alt={safeText(property.title) || "Property"}
                    className="h-16 w-16 shrink-0 rounded-2xl object-cover"
                  />

                  <div className="min-w-0 flex-1">
                    <h3 className="truncate text-sm font-black text-white">
                      {safeText(property.title) || "Property"}
                    </h3>
                    <p className="mt-1 truncate text-xs font-semibold text-white/50">
                      {safeText(property.location) || safeText(property.city)}
                    </p>
                  </div>

                  <div className="shrink-0 rounded-full bg-white px-3 py-1.5 text-[11px] font-black text-slate-950">
                    Open
                  </div>
                </button>
              ))}
            </div>
          )}
        </div>
      </div>
    );
  }

  function renderListingMode() {
    return (
      <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-3">
        <div className="shrink-0 rounded-[1.35rem] bg-emerald-300 p-3 text-slate-950">
          <p className="text-[10px] font-black uppercase tracking-[0.22em]">
            Listing payload
          </p>
          <h2 className="mt-1 text-lg font-black">
            Listing form inside fixed attached shell
          </h2>
          <p className="mt-1 text-xs font-bold text-slate-700">
            The shell layer stays fixed. This payload scrolls internally.
          </p>
        </div>

        <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
          <div className="grid gap-2">
            {listingSteps.map((step, index) => (
              <div
                key={step}
                className="rounded-[1.35rem] bg-white/8 p-4 ring-1 ring-white/10"
              >
                <div className="flex items-center justify-between gap-3">
                  <div>
                    <p className="text-[10px] font-black uppercase tracking-[0.18em] text-white/40">
                      Stage {index + 1}
                    </p>
                    <h3 className="mt-1 text-sm font-black text-white">{step}</h3>
                  </div>

                  <div className="grid h-9 w-9 shrink-0 place-items-center rounded-full bg-white text-xs font-black text-slate-950">
                    {index + 1}
                  </div>
                </div>

                <p className="mt-3 text-xs font-semibold leading-5 text-white/55">
                  Test stage. Content may grow, but the shell must not resize.
                </p>
              </div>
            ))}
          </div>
        </div>
      </div>
    );
  }

  function renderDetailMode() {
    if (!selectedProperty) {
      return (
        <div className="grid h-full place-items-center rounded-[1.35rem] bg-white/8 p-6 text-center ring-1 ring-white/10">
          <div>
            <h2 className="text-xl font-black text-white">No property selected</h2>
            <p className="mt-2 text-sm font-semibold text-white/55">
              Open Browse mode and click a property card.
            </p>
          </div>
        </div>
      );
    }

    return (
      <div className="h-full min-h-0 overflow-y-auto overscroll-contain pr-1">
        <div className="overflow-hidden rounded-[1.5rem] bg-white/8 ring-1 ring-white/10">
          <img
            src={normalizeImageSrc(selectedProperty.image)}
            alt={safeText(selectedProperty.title) || "Property detail"}
            className="h-64 w-full object-cover"
          />

          <div className="p-4">
            <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-300">
              Property detail payload
            </p>
            <h2 className="mt-2 text-2xl font-black text-white">
              {safeText(selectedProperty.title) || "Selected property"}
            </h2>
            <p className="mt-2 text-sm font-semibold text-white/55">
              {safeText(selectedProperty.location) || safeText(selectedProperty.city)}
            </p>

            <div className="mt-4 grid grid-cols-2 gap-2 md:grid-cols-4">
              {[
                ["Price", safeText(selectedProperty.price) || "On request"],
                ["Type", safeText(selectedProperty.type) || "Property"],
                ["Beds", safeText(selectedProperty.bedrooms) || "-"],
                ["Area", safeText(selectedProperty.area) || "-"],
              ].map(([label, value]) => (
                <div key={label} className="rounded-2xl bg-slate-950 p-3 ring-1 ring-white/10">
                  <p className="text-[10px] font-black uppercase tracking-[0.14em] text-white/35">
                    {label}
                  </p>
                  <p className="mt-1 text-sm font-black text-white">{value}</p>
                </div>
              ))}
            </div>

            <p className="mt-4 text-sm font-semibold leading-6 text-white/60">
              {safeText(selectedProperty.description) ||
                "Property detail is payload only. It cannot resize the shell."}
            </p>
          </div>
        </div>
      </div>
    );
  }

  function renderRegularDetailMode() {
    if (!selectedProperty) {
      return (
        <div className="grid h-full place-items-center rounded-[1.35rem] bg-white p-6 text-center text-slate-950">
          <div>
            <h2 className="text-xl font-black">No property selected</h2>
            <p className="mt-2 text-sm font-semibold text-slate-500">
              Open AI Browse and select a property first.
            </p>
          </div>
        </div>
      );
    }

    return (
      <div className="h-full min-h-0 overflow-y-auto overscroll-contain rounded-[1.35rem] bg-[#f8fafc] p-3 text-slate-950">
        <div className="mx-auto grid max-w-5xl gap-4">
          <div className="overflow-hidden rounded-[1.6rem] bg-white shadow-xl ring-1 ring-slate-200">
            <img
              src={normalizeImageSrc(selectedProperty.image)}
              alt={safeText(selectedProperty.title) || "Property detail"}
              className="h-56 w-full object-cover md:h-72"
            />

            <div className="grid gap-4 p-4 md:grid-cols-[1fr_18rem] md:p-6">
              <div>
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                  Regular website detail
                </p>

                <h2 className="mt-2 text-2xl font-black tracking-tight md:text-3xl">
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
                    <div key={label} className="rounded-2xl bg-slate-50 p-3 ring-1 ring-slate-200">
                      <p className="text-[10px] font-black uppercase tracking-[0.14em] text-slate-400">
                        {label}
                      </p>
                      <p className="mt-1 text-sm font-black text-slate-950">{value}</p>
                    </div>
                  ))}
                </div>

                <p className="mt-4 text-sm font-semibold leading-6 text-slate-600">
                  {safeText(selectedProperty.description) ||
                    "This is the regular non-chatbot property detail version. It can be used for normal websites while the AI shell remains optional."}
                </p>
              </div>

              <aside className="rounded-[1.4rem] bg-slate-950 p-4 text-white shadow-xl">
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-300">
                  Inquiry
                </p>
                <h3 className="mt-2 text-lg font-black">Interested?</h3>
                <p className="mt-2 text-xs font-semibold leading-5 text-white/60">
                  Contact the owner or request human verification support.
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
        </div>
      </div>
    );
  }
  function renderChatMode() {
    return (
      <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-3">
        <div className="shrink-0 rounded-[1.35rem] bg-white/8 p-3 ring-1 ring-white/10">
          <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-300">
            Chat payload
          </p>
          <h2 className="mt-1 text-lg font-black text-white">
            Conversation grows inside the fixed shell
          </h2>
        </div>

        <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
          <div className="flex min-h-full flex-col justify-end gap-2">
            {messages.map((message) => (
              <div
                key={message.id}
                className={`flex ${message.role === "user" ? "justify-end" : "justify-start"}`}
              >
                <div
                  className={`max-w-[84%] rounded-3xl px-4 py-3 text-sm font-semibold leading-6 ${
                    message.role === "user"
                      ? "bg-white text-slate-950"
                      : "bg-white/10 text-white ring-1 ring-white/10"
                  }`}
                >
                  {message.text}
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>
    );
  }

  function renderSavedMode() {
    return (
      <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-3">
        <div className="shrink-0 rounded-[1.35rem] bg-white/8 p-3 ring-1 ring-white/10">
          <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-300">
            Saved payload
          </p>
          <h2 className="mt-1 text-lg font-black text-white">
            Saved properties inside fixed shell
          </h2>
        </div>

        <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
          <div className="grid gap-2">
            {shellProperties.slice(0, 3).map((property) => (
              <button
                key={String(property.id)}
                type="button"
                onClick={() => openProperty(property)}
                className="flex items-center gap-3 rounded-[1.25rem] bg-white/8 p-2 text-left ring-1 ring-white/10 transition hover:bg-white/12"
              >
                <img
                  src={normalizeImageSrc(property.image)}
                  alt={safeText(property.title) || "Saved property"}
                  className="h-16 w-16 shrink-0 rounded-2xl object-cover"
                />

                <div className="min-w-0 flex-1">
                  <h3 className="truncate text-sm font-black text-white">
                    {safeText(property.title) || "Saved property"}
                  </h3>
                  <p className="mt-1 truncate text-xs font-semibold text-white/50">
                    {safeText(property.location) || safeText(property.city)}
                  </p>
                </div>
              </button>
            ))}
          </div>
        </div>
      </div>
    );
  }

  function renderPayload() {
    if (activeMode === "browse") return renderBrowseMode();
    if (activeMode === "listing") return renderListingMode();
    if (activeMode === "detail") return renderDetailMode();
    if (activeMode === "regularDetail") return renderRegularDetailMode();
    if (activeMode === "chat") return renderChatMode();
    return renderSavedMode();
  }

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
  const composer = (
    <form onSubmit={handleSubmit} className="w-full">
      <div className="flex min-h-[3.15rem] w-full items-center gap-1.5 rounded-[1.45rem] bg-slate-950 p-0 text-white shadow-2xl md:gap-2">
        <button
          type="button"
          onClick={() => setIsOpen((current) => !current)}
          className={`grid h-7 w-7 shrink-0 place-items-center rounded-full shadow-md transition active:scale-95 md:h-8 md:w-8 ${
            isOpen
              ? "bg-gradient-to-br from-emerald-200 via-emerald-400 to-teal-500 shadow-emerald-500/30"
              : "bg-gradient-to-br from-amber-200 via-yellow-300 to-orange-300 shadow-yellow-400/30"
          }`}
          aria-label={isOpen ? "AI activated" : "AI on standby"}
          title={isOpen ? "AI activated" : "AI on standby"}
        >
          <span
            className={`h-2 w-2 rounded-full bg-slate-950/95 ${
              isOpen ? "ring-[3px] ring-emerald-50/85" : "ring-[3px] ring-amber-50/85"
            }`}
          />
        </button>

        <button
          type="button"
          onClick={() => setViewMode((current) => (current === "photo" ? "basic" : "photo"))}
          className="grid h-8 shrink-0 place-items-center rounded-full bg-white/10 px-2 text-[10px] font-black text-white ring-1 ring-white/15 transition hover:bg-white/15 md:h-9 md:px-3 md:text-[11px]"
          title="Photo grid / basic view"
        >
          View
        </button>

        <div className="flex min-h-10 min-w-0 flex-1 items-center gap-1 rounded-[1.05rem] bg-slate-950 px-1 py-0.5 md:gap-1.5 md:px-1.5">
          <label
            className="grid h-8 w-8 shrink-0 cursor-pointer place-items-center rounded-full bg-white/10 text-base font-black text-white transition hover:bg-white/15"
            title="Attach file"
          >
            +
            <input type="file" className="hidden" aria-label="Attach file" />
          </label>

          <textarea
            value={query}
            onFocus={() => {
              setIsOpen(true);
              if (activeMode !== "listing") setActiveMode("chat");
            }}
            onChange={(event) => setQuery(event.target.value)}
            placeholder="Ask, browse, list, or open a property..."
            rows={1}
            className="max-h-20 min-h-8 min-w-0 flex-1 resize-none bg-transparent px-1 py-2 text-sm font-semibold leading-5 text-white outline-none placeholder:text-white/50"
          />

          <select
            aria-label="AI model"
            className="hidden h-8 shrink-0 rounded-full bg-white/10 px-2 text-[10px] font-black text-white outline-none transition hover:bg-white/15 md:block"
            defaultValue="sf-ai"
          >
            <option value="sf-ai">SF AI</option>
            <option value="fast">Fast</option>
            <option value="deep">Deep</option>
          </select>

          <button
            type="button"
            className="grid h-8 w-8 shrink-0 place-items-center rounded-full bg-white/10 text-[10px] font-black text-white transition hover:bg-white/15 active:scale-95"
            aria-label="Voice input"
            title="Voice input"
          >
            mic
          </button>

          <button
            type="submit"
            className="grid h-8 w-8 shrink-0 place-items-center rounded-full bg-white text-lg font-black leading-none text-slate-950 shadow-md transition hover:bg-slate-100 active:scale-95"
            aria-label="Send"
            title="Send"
          >
            â†‘
          </button>
        </div>
      </div>
    </form>
  );

  return (
    <main className="min-h-screen bg-[#f8fafc] text-slate-950">
      <section className="mx-auto min-h-screen max-w-7xl px-4 pb-28 pt-24">
        <div className="rounded-[2rem] bg-white/85 p-4 shadow-xl ring-1 ring-slate-200/80 backdrop-blur md:p-6">
          <div className="flex flex-wrap items-start justify-between gap-4">
            <div>
              <p className="text-[11px] font-black uppercase tracking-[0.25em] text-emerald-600">
                Shellpage canvas
              </p>
              <h1 className="mt-2 text-3xl font-black tracking-tight text-slate-950">
                Regular website preview area
              </h1>
              <p className="mt-2 max-w-2xl text-sm font-semibold leading-6 text-slate-500">
                This is the normal page area. The floating AI shell can show AI Browse,
                AI List, and AI Detail, while this canvas can show regular page versions.
              </p>
            </div>

            <div className="rounded-full bg-slate-950 px-4 py-2 text-xs font-black text-white">
              {activeMode === "regularDetail" ? "Regular Detail active" : "AI shell mode active"}
            </div>
          </div>

          <div className="mt-6">
            {renderPageCanvas()}
          </div>
        </div>
      </section>
      <section className="shellpage-chatbot-screen fixed inset-x-0 top-[104px] bottom-[calc(3.45rem-18px)] z-40 mx-auto mb-[22px] w-full px-3 md:top-[54px] md:bottom-[calc(3.65rem-18px)] md:mb-0 lg:top-[54px] lg:bottom-[calc(5.55rem-18px)] lg:mb-0 lg:px-6">
        <div className="fixed inset-x-0 top-[54px] z-50 mx-auto w-full max-w-6xl px-3 md:top-[54px] lg:top-auto lg:bottom-4 lg:px-6">
          {composer}
        </div>

        {isOpen && (
          <div className="mx-auto h-full min-h-0 w-full max-w-6xl">
            <div
              className="h-full min-h-0 w-full overflow-hidden rounded-[2rem] p-[2px] shadow-2xl"
              style={{
                background:
                  "linear-gradient(135deg,#38bdf8 0%,#60a5fa 18%,#3b82f6 36%,#6366f1 54%,#8b5cf6 72%,#a855f7 88%,#38bdf8 100%)",
              }}
            >
              <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] overflow-hidden rounded-[1.84rem] border-t-0 bg-slate-950 lg:border-b-0">
                <div className="grid shrink-0 gap-2 border-b border-white/10 px-3 py-3">
                  <div className="flex items-center justify-between gap-3">
                    <div className="min-w-0">
                      <p className="text-[10px] font-black uppercase tracking-[0.24em] text-emerald-300">
                        Shellpage
                      </p>
                      <h1 className="truncate text-lg font-black text-white md:text-xl">
                        Attached-layer shell sandbox
                      </h1>
                    </div>

                    <button
                      type="button"
                      onClick={() => setIsOpen(false)}
                      className="grid h-9 w-9 shrink-0 place-items-center rounded-full bg-white/10 text-xs font-black text-white transition hover:bg-white/15"
                      aria-label="Minimize shell"
                    >
                      -
                    </button>
                  </div>

                  <div className="flex gap-2 overflow-x-auto">
                    {businessModes.map((mode) => (
                      <button
                        key={mode.id}
                        type="button"
                        onClick={() => openMode(mode.id)}
                        className={`shrink-0 rounded-full px-3 py-2 text-xs font-black transition ${
                          activeMode === mode.id
                            ? "bg-white text-slate-950"
                            : "bg-white/10 text-white/75 hover:bg-white/15 hover:text-white"
                        }`}
                      >
                        <span className="md:hidden">{mode.short}</span>
                        <span className="hidden md:inline">{mode.label}</span>
                      </button>
                    ))}
                  </div>
                </div>

                <div className="min-h-0 overflow-hidden p-2 md:p-3">
                  <div className="h-full min-h-0 overflow-hidden rounded-[1.55rem] bg-white/5 p-2 ring-1 ring-white/10">
                    {renderPayload()}
                  </div>
                </div>
              </div>
            </div>
          </div>
        )}
      </section>
    </main>
  );
}

















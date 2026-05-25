$ErrorActionPreference = "Stop"

$root = Get-Location
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupDir = Join-Path $outDir "backup-shellpage-sandbox-v1-$stamp"
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null

$shellPageDir = Join-Path $root "app\shellpage"
$shellPageFile = Join-Path $shellPageDir "page.tsx"
$buildOut = Join-Path $outDir "shellpage-sandbox-v1-build-$stamp.txt"

New-Item -ItemType Directory -Force -Path $shellPageDir | Out-Null

if (Test-Path $shellPageFile) {
  Copy-Item -LiteralPath $shellPageFile -Destination (Join-Path $backupDir "shellpage-before.tsx")
}

$shellPage = @'
"use client";

import { FormEvent, useMemo, useState } from "react";
import { properties } from "@/data/properties";

type ShellMode = "browse" | "listing" | "detail" | "chat" | "saved";

type ShellProperty = {
  id: string | number;
  title?: string;
  location?: string;
  city?: string;
  price?: string | number;
  type?: string;
  status?: string;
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

const businessModes: Array<{
  id: ShellMode;
  label: string;
  short: string;
  description: string;
}> = [
  {
    id: "browse",
    label: "Browse",
    short: "B",
    description: "Photo grid and property discovery.",
  },
  {
    id: "listing",
    label: "List",
    short: "L",
    description: "Listing form opens inside the shell.",
  },
  {
    id: "detail",
    label: "Detail",
    short: "D",
    description: "Property detail opens inside the shell.",
  },
  {
    id: "chat",
    label: "Chat",
    short: "C",
    description: "AI conversation terminal.",
  },
  {
    id: "saved",
    label: "Saved",
    short: "S",
    description: "Saved and shortlisted properties.",
  },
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
        "Shellpage is the sandbox. Browse, list, chat, or open a property without moving the shell.",
    },
  ]);

  const selectedProperty = useMemo(() => {
    return (
      shellProperties.find((property) => String(property.id) === selectedPropertyId) ||
      shellProperties[0]
    );
  }, [selectedPropertyId, shellProperties]);

  const savedPreview = useMemo(() => shellProperties.slice(0, 3), [shellProperties]);

  function openProperty(property: ShellProperty) {
    setSelectedPropertyId(String(property.id));
    setActiveMode("detail");
    setIsOpen(true);
  }

  function openMode(mode: ShellMode) {
    setActiveMode(mode);
    setIsOpen(true);
  }

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    const cleanQuery = query.trim();
    if (!cleanQuery) return;

    const lower = cleanQuery.toLowerCase();

    const assistantText = lower.includes("list")
      ? "Listing mode opened inside the shell. The route did not change."
      : lower.includes("property") || lower.includes("home") || lower.includes("flat")
        ? "Browse mode is active. Property cards open inside this shell."
        : "Chat mode active. The shell remains fixed while this conversation grows.";

    setMessages((current) => [
      ...current,
      {
        id: makeId("user"),
        role: "user",
        text: cleanQuery,
      },
      {
        id: makeId("assistant"),
        role: "assistant",
        text: assistantText,
      },
    ]);

    if (lower.includes("list")) {
      setActiveMode("listing");
    } else if (lower.includes("property") || lower.includes("home") || lower.includes("flat")) {
      setActiveMode("browse");
    } else {
      setActiveMode("chat");
    }

    setIsOpen(true);
    setQuery("");
  }

  function renderBrowseMode() {
    return (
      <div className="grid h-full min-h-0 grid-rows-[auto_1fr] gap-3">
        <div className="shrink-0 rounded-[1.35rem] bg-white/8 p-3 ring-1 ring-white/10">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div>
              <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-300">
                Browse payload
              </p>
              <h2 className="mt-1 text-lg font-black text-white">
                Instagram-style property grid inside the shell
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
                    <h3 className="line-clamp-1 text-xs font-black text-white">
                      {safeText(property.title) || "Property"}
                    </h3>
                    <p className="mt-1 line-clamp-1 text-[11px] font-semibold text-white/50">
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
      <div className="grid h-full min-h-0 grid-rows-[auto_1fr] gap-3">
        <div className="shrink-0 rounded-[1.35rem] bg-emerald-300 p-3 text-slate-950">
          <p className="text-[10px] font-black uppercase tracking-[0.22em]">
            Listing payload
          </p>
          <h2 className="mt-1 text-lg font-black">
            Listing form opens here, not as a separate page
          </h2>
          <p className="mt-1 text-xs font-bold text-slate-700">
            This is where the real listing journey will sit. It scrolls internally only.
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
                  Placeholder stage. The shell must not resize when this content grows.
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
        <div className="grid gap-3">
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
                  "This detail view is inside the shell. Later this can become the final property detail page pattern."}
              </p>
            </div>
          </div>
        </div>
      </div>
    );
  }

  function renderChatMode() {
    return (
      <div className="flex h-full min-h-0 flex-col gap-3">
        <div className="shrink-0 rounded-[1.35rem] bg-white/8 p-3 ring-1 ring-white/10">
          <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-300">
            Chat payload
          </p>
          <h2 className="mt-1 text-lg font-black text-white">
            Conversation grows inside this panel
          </h2>
        </div>

        <div className="min-h-0 flex-1 overflow-y-auto overscroll-contain pr-1">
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
      <div className="grid h-full min-h-0 grid-rows-[auto_1fr] gap-3">
        <div className="shrink-0 rounded-[1.35rem] bg-white/8 p-3 ring-1 ring-white/10">
          <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-300">
            Saved payload
          </p>
          <h2 className="mt-1 text-lg font-black text-white">
            Saved properties inside the shell
          </h2>
        </div>

        <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
          <div className="grid gap-2">
            {savedPreview.map((property) => (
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
    if (activeMode === "chat") return renderChatMode();
    return renderSavedMode();
  }

  return (
    <main className="min-h-screen bg-slate-950 text-white">
      <section className="fixed inset-x-0 bottom-[3.55rem] top-[4.25rem] z-40 mx-auto w-full px-3 md:bottom-[3.75rem] md:top-[4.45rem] lg:bottom-4 lg:top-[4.75rem] lg:px-6">
        <div className="mx-auto flex h-full min-h-0 w-full max-w-6xl flex-col">
          {isOpen ? (
            <div
              className="flex h-full min-h-0 w-full flex-col overflow-hidden rounded-[2rem] p-[2px] shadow-2xl"
              style={{
                background:
                  "linear-gradient(135deg,#38bdf8 0%,#60a5fa 18%,#3b82f6 36%,#6366f1 54%,#8b5cf6 72%,#a855f7 88%,#38bdf8 100%)",
              }}
            >
              <div className="flex h-full min-h-0 w-full flex-col overflow-hidden rounded-[1.84rem] bg-slate-950">
                <div className="grid shrink-0 gap-2 border-b border-white/10 px-3 py-3">
                  <div className="flex items-center justify-between gap-3">
                    <div className="min-w-0">
                      <p className="text-[10px] font-black uppercase tracking-[0.24em] text-emerald-300">
                        Shellpage
                      </p>
                      <h1 className="truncate text-lg font-black text-white md:text-xl">
                        AI-navbar platform sandbox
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
                        title={mode.description}
                      >
                        <span className="md:hidden">{mode.short}</span>
                        <span className="hidden md:inline">{mode.label}</span>
                      </button>
                    ))}
                  </div>
                </div>

                <div className="min-h-0 flex-1 overflow-hidden p-2 md:p-3">
                  <div className="h-full min-h-0 overflow-hidden rounded-[1.55rem] bg-white/5 p-2 ring-1 ring-white/10">
                    {renderPayload()}
                  </div>
                </div>

                <div className="shrink-0 bg-slate-950 px-2 pb-2 pt-0 md:px-3 md:pb-3">
                  <form onSubmit={handleSubmit} className="w-full">
                    <div className="flex min-h-[3.15rem] w-full items-center gap-1.5 rounded-[1.45rem] bg-slate-950 px-1.5 py-1.5 text-white shadow-2xl md:gap-2 md:px-2">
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
                        <span className="h-2 w-2 rounded-full bg-slate-950/95 ring-[3px] ring-emerald-50/85" />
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
                          ↑
                        </button>
                      </div>
                    </div>
                  </form>
                </div>
              </div>
            </div>
          ) : (
            <form onSubmit={handleSubmit} className="mt-auto w-full">
              <div className="flex min-h-[3.15rem] w-full items-center gap-1.5 rounded-[1.45rem] bg-slate-950 px-1.5 py-1.5 text-white shadow-2xl md:gap-2 md:px-2">
                <button
                  type="button"
                  onClick={() => setIsOpen(true)}
                  className="grid h-7 w-7 shrink-0 place-items-center rounded-full bg-gradient-to-br from-amber-200 via-yellow-300 to-orange-300 shadow-md shadow-yellow-400/30 transition active:scale-95 md:h-8 md:w-8"
                  aria-label="AI on standby"
                  title="AI on standby"
                >
                  <span className="h-2 w-2 rounded-full bg-slate-950/95 ring-[3px] ring-amber-50/85" />
                </button>

                <button
                  type="button"
                  className="grid h-8 shrink-0 place-items-center rounded-full bg-white/10 px-2 text-[10px] font-black text-white ring-1 ring-white/15 md:h-9 md:px-3 md:text-[11px]"
                >
                  View
                </button>

                <div className="flex min-h-10 min-w-0 flex-1 items-center gap-1 rounded-[1.05rem] bg-slate-950 px-1 py-0.5">
                  <label className="grid h-8 w-8 shrink-0 cursor-pointer place-items-center rounded-full bg-white/10 text-base font-black text-white">
                    +
                    <input type="file" className="hidden" aria-label="Attach file" />
                  </label>

                  <textarea
                    value={query}
                    onFocus={() => setIsOpen(true)}
                    onChange={(event) => setQuery(event.target.value)}
                    placeholder="Open shell..."
                    rows={1}
                    className="max-h-20 min-h-8 min-w-0 flex-1 resize-none bg-transparent px-1 py-2 text-sm font-semibold leading-5 text-white outline-none placeholder:text-white/50"
                  />

                  <button
                    type="submit"
                    className="grid h-8 w-8 shrink-0 place-items-center rounded-full bg-white text-lg font-black leading-none text-slate-950"
                    aria-label="Send"
                  >
                    ↑
                  </button>
                </div>
              </div>
            </form>
          )}
        </div>
      </section>
    </main>
  );
}
'@

Set-Content -LiteralPath $shellPageFile -Value $shellPage -Encoding UTF8

npm run build *> $buildOut
$code = $LASTEXITCODE

Write-Host ""
Write-Host "Backup saved to:"
Write-Host $backupDir
Write-Host ""
Write-Host "Build output saved to:"
Write-Host $buildOut
Write-Host ""

if ($code -ne 0) {
  Write-Host "Build failed. Send the build output file."
  exit $code
}

Write-Host "Shellpage sandbox v1 created. Build green."
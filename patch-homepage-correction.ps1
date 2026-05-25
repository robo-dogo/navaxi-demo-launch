$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$backupDir = "$project\debug-output\backups"

$navbarFile = "$project\components\Navbar.tsx"
$pageFile = "$project\app\page.tsx"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (Test-Path $navbarFile) {
  Copy-Item $navbarFile "$backupDir\Navbar.before-correction-$timestamp.tsx" -Force
}

if (Test-Path $pageFile) {
  Copy-Item $pageFile "$backupDir\page.before-correction-$timestamp.tsx" -Force
}

$navbarContent = @'
"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useMemo, useState } from "react";

type NavLink = {
  label: string;
  shortLabel: string;
  href: string;
};

const portalLinks: NavLink[] = [
  {
    label: "Properties",
    shortLabel: "P",
    href: "/#properties",
  },
  {
    label: "Hotels",
    shortLabel: "Ho",
    href: "/#hotels",
  },
  {
    label: "B&B",
    shortLabel: "B",
    href: "/#bnb",
  },
  {
    label: "PG",
    shortLabel: "PG",
    href: "/#pg",
  },
  {
    label: "Services",
    shortLabel: "S",
    href: "/#services",
  },
];

const menuLinks = [
  {
    label: "List Property",
    href: "/list-property",
  },
  {
    label: "Saved",
    href: "/saved",
  },
  {
    label: "Admin",
    href: "/admin",
  },
  {
    label: "Contact",
    href: "/#contact",
  },
];

export default function Navbar() {
  const pathname = usePathname();
  const [isScrolled, setIsScrolled] = useState(false);
  const [menuOpen, setMenuOpen] = useState(false);
  const [themeLabel, setThemeLabel] = useState("Dark");

  useEffect(() => {
    function handleScroll() {
      setIsScrolled(window.scrollY > 28);
    }

    handleScroll();

    window.addEventListener("scroll", handleScroll, { passive: true });

    return () => window.removeEventListener("scroll", handleScroll);
  }, []);

  useEffect(() => {
    const savedTheme = window.localStorage.getItem("theme");

    if (savedTheme === "dark") {
      document.documentElement.classList.add("dark");
      setThemeLabel("Light");
    } else {
      document.documentElement.classList.remove("dark");
      setThemeLabel("Dark");
    }
  }, []);

  const activePath = useMemo(() => pathname || "/", [pathname]);

  function isActive(href: string) {
    if (href === "/") {
      return activePath === "/";
    }

    if (href.startsWith("/#")) {
      return activePath === "/";
    }

    return activePath.startsWith(href);
  }

  function toggleTheme() {
    const isDark = document.documentElement.classList.toggle("dark");

    window.localStorage.setItem("theme", isDark ? "dark" : "light");
    setThemeLabel(isDark ? "Light" : "Dark");
  }

  return (
    <>
      <header
        className={`fixed left-0 top-0 z-50 w-full transition-all duration-300 ${
          isScrolled
            ? "border-b border-white/20 bg-white/60 shadow-sm backdrop-blur-xl dark:border-white/10 dark:bg-slate-950/60"
            : "border-b border-slate-200 bg-white/95 shadow-sm backdrop-blur dark:border-white/10 dark:bg-slate-950/95"
        }`}
      >
        <nav
          className={`mx-auto flex max-w-7xl items-center justify-between px-4 transition-all duration-300 md:px-6 ${
            isScrolled ? "py-2" : "py-4"
          }`}
        >
          <div className="flex min-w-0 items-center gap-2">
            <Link
              href="/"
              className="flex min-w-0 items-center gap-2 rounded-full bg-white/70 px-3 py-2 text-xl font-black tracking-tight text-slate-950 ring-1 ring-slate-200/70 backdrop-blur transition hover:bg-white dark:bg-white/10 dark:text-white dark:ring-white/10 md:text-2xl"
              onClick={() => setMenuOpen(false)}
            >
              <span className="grid h-8 w-8 shrink-0 place-items-center rounded-full bg-slate-950 text-sm font-black text-white dark:bg-white dark:text-slate-950">
                {"\u2302"}
              </span>

              <span className="truncate">StayFinder</span>
            </Link>

            <Link
              href="/"
              onClick={() => setMenuOpen(false)}
              className="hidden rounded-full bg-slate-950 px-4 py-2 text-sm font-black text-white shadow-sm transition hover:bg-slate-800 dark:bg-white dark:text-slate-950 md:inline-flex"
            >
              Home
            </Link>
          </div>

          <div className="hidden items-center gap-2 md:flex">
            {portalLinks.map((link) => (
              <Link
                key={link.href}
                href={link.href}
                className={`group inline-flex items-center gap-2 rounded-full px-3 py-2 text-sm font-bold transition ${
                  isActive(link.href)
                    ? "bg-slate-950 text-white shadow-sm dark:bg-white dark:text-slate-950"
                    : "bg-white/60 text-slate-700 ring-1 ring-slate-200/80 backdrop-blur hover:bg-white hover:text-slate-950 dark:bg-white/10 dark:text-slate-200 dark:ring-white/10 dark:hover:bg-white/15 dark:hover:text-white"
                }`}
              >
                <span className="grid h-7 min-w-7 place-items-center rounded-full bg-slate-100 px-2 text-[11px] font-black text-slate-900 group-hover:bg-slate-200 dark:bg-white/15 dark:text-white">
                  {link.shortLabel}
                </span>

                <span
                  className={`overflow-hidden whitespace-nowrap transition-all duration-300 ${
                    isScrolled ? "max-w-0 opacity-0" : "max-w-28 opacity-100"
                  }`}
                >
                  {link.label}
                </span>
              </Link>
            ))}
          </div>

          <div className="hidden items-center gap-2 md:flex">
            <button
              type="button"
              className="rounded-full bg-white/70 px-4 py-2 text-sm font-bold text-slate-700 ring-1 ring-slate-200/80 backdrop-blur transition hover:bg-white dark:bg-white/10 dark:text-slate-200 dark:ring-white/10 dark:hover:bg-white/15"
            >
              Goa
            </button>

            <button
              type="button"
              className="rounded-full bg-white/70 px-4 py-2 text-sm font-bold text-slate-700 ring-1 ring-slate-200/80 backdrop-blur transition hover:bg-white dark:bg-white/10 dark:text-slate-200 dark:ring-white/10 dark:hover:bg-white/15"
            >
              EN
            </button>

            <button
              type="button"
              onClick={toggleTheme}
              className="rounded-full bg-white/70 px-4 py-2 text-sm font-bold text-slate-700 ring-1 ring-slate-200/80 backdrop-blur transition hover:bg-white dark:bg-white/10 dark:text-slate-200 dark:ring-white/10 dark:hover:bg-white/15"
            >
              {themeLabel}
            </button>

            <button
              type="button"
              onClick={() => setMenuOpen((current) => !current)}
              className="rounded-full bg-slate-950 px-4 py-2 text-sm font-black text-white shadow-sm transition hover:bg-slate-800 dark:bg-white dark:text-slate-950"
              aria-expanded={menuOpen}
              aria-label="Open navigation menu"
            >
              Menu
            </button>
          </div>

          <div className="flex items-center gap-2 md:hidden">
            <Link
              href="/"
              onClick={() => setMenuOpen(false)}
              className="rounded-full bg-slate-950 px-3 py-2 text-xs font-black text-white shadow-sm transition hover:bg-slate-800 dark:bg-white dark:text-slate-950"
            >
              Home
            </Link>

            <button
              type="button"
              onClick={() => setMenuOpen((current) => !current)}
              className="inline-flex h-11 w-11 items-center justify-center rounded-full bg-slate-950 text-white shadow-sm transition hover:bg-slate-800 dark:bg-white dark:text-slate-950"
              aria-expanded={menuOpen}
              aria-label="Open navigation menu"
            >
              <span className="text-xl leading-none">{menuOpen ? "x" : "="}</span>
            </button>
          </div>
        </nav>

        {menuOpen && (
          <div className="mx-auto max-w-7xl px-4 pb-4 md:px-6">
            <div className="ml-auto grid gap-2 rounded-3xl border border-slate-200 bg-white/95 p-3 shadow-xl backdrop-blur dark:border-white/10 dark:bg-slate-950/95 md:max-w-sm">
              <div className="grid grid-cols-3 gap-2">
                <button
                  type="button"
                  className="rounded-2xl bg-slate-100 px-3 py-3 text-sm font-black text-slate-900 dark:bg-white/10 dark:text-white"
                >
                  City: Goa
                </button>

                <button
                  type="button"
                  className="rounded-2xl bg-slate-100 px-3 py-3 text-sm font-black text-slate-900 dark:bg-white/10 dark:text-white"
                >
                  Lang: EN
                </button>

                <button
                  type="button"
                  onClick={toggleTheme}
                  className="rounded-2xl bg-slate-100 px-3 py-3 text-sm font-black text-slate-900 dark:bg-white/10 dark:text-white"
                >
                  {themeLabel}
                </button>
              </div>

              {menuLinks.map((link) => (
                <Link
                  key={link.href}
                  href={link.href}
                  onClick={() => setMenuOpen(false)}
                  className="rounded-2xl px-4 py-3 text-sm font-bold text-slate-700 transition hover:bg-slate-100 hover:text-slate-950 dark:text-slate-200 dark:hover:bg-white/10 dark:hover:text-white"
                >
                  {link.label}
                </Link>
              ))}

              <Link
                href="/list-property"
                onClick={() => setMenuOpen(false)}
                className="rounded-2xl bg-emerald-600 px-4 py-3 text-center text-sm font-black text-white transition hover:bg-emerald-700"
              >
                + List Property
              </Link>
            </div>
          </div>
        )}
      </header>

      <nav className="fixed bottom-3 left-1/2 z-50 w-[calc(100%-1.5rem)] max-w-md -translate-x-1/2 rounded-3xl border border-white/30 bg-slate-950/88 p-2 shadow-2xl backdrop-blur-xl md:hidden">
        <div className="grid grid-cols-5 gap-1">
          {portalLinks.map((link) => (
            <Link
              key={link.href}
              href={link.href}
              className={`flex flex-col items-center justify-center rounded-2xl px-1.5 py-2 text-center transition ${
                isActive(link.href)
                  ? "bg-white text-slate-950"
                  : "text-white/80 hover:bg-white/10 hover:text-white"
              }`}
            >
              <span className="grid h-7 min-w-7 place-items-center rounded-full border border-current px-1.5 text-[10px] font-black">
                {link.shortLabel}
              </span>
              <span className="mt-1 text-[10px] font-bold leading-tight">
                {link.label}
              </span>
            </Link>
          ))}
        </div>
      </nav>
    </>
  );
}
'@

$pageContent = @'
"use client";

import Link from "next/link";
import { FormEvent, useEffect, useMemo, useState } from "react";
import { properties } from "@/data/properties";

type Property = {
  id: string | number;
  title?: string;
  location?: string;
  city?: string;
  price?: string | number;
  type?: string;
  purpose?: string;
  bedrooms?: string | number;
  bathrooms?: string | number;
  livingRoom?: string | number | boolean;
  balcony?: string | number | boolean;
  gardenArea?: string | number | boolean;
  terraceArea?: string | number | boolean;
  area?: string | number;
  status?: string;
  description?: string;
  image?: string;
  isFeatured?: boolean;
  isVerified?: boolean;
  [key: string]: unknown;
};

const SAVED_PROPERTIES_KEY = "stayfinder_saved_properties";
const GUEST_AI_THREADS_KEY = "stayfinder_guest_ai_threads";
const GUEST_AI_SAVE_KEY = "stayfinder_guest_ai_save";

const searchModes = [
  "Rent",
  "Buy",
  "PG",
  "Hotel",
  "B&B",
  "Services",
  "AI Search",
] as const;

type SearchMode = (typeof searchModes)[number];

type ChatMessage = {
  id: string;
  role: "user" | "assistant";
  text: string;
};

type ChatThread = {
  id: string;
  title: string;
  query: string;
  mode: SearchMode;
  messages: ChatMessage[];
};

const suggestionChips = [
  "2BHK in Panaji",
  "PG with Wi-Fi",
  "B&B near beach",
  "office space in Vasco",
  "land in Mapusa",
  "list my property",
];

function makeId(prefix: string) {
  return `${prefix}-${Date.now()}-${Math.random().toString(16).slice(2)}`;
}

function createThread(index = 1): ChatThread {
  return {
    id: makeId("thread"),
    title: `Context ${index}`,
    query: "",
    mode: "AI Search",
    messages: [],
  };
}

function safeText(value: unknown): string {
  if (value === null || value === undefined) return "";
  if (typeof value === "boolean") return value ? "Yes" : "No";
  return String(value);
}

function displayText(value: unknown): string {
  return safeText(value)
    .replace(/â‚¹/g, "\u20B9")
    .replace(/â†’/g, "\u2192")
    .replace(/âœ…/g, "Verified");
}

function normalizeImageSrc(image?: string): string {
  if (!image) return "/property1.jpg";
  if (image.startsWith("/")) return image;
  return `/${image}`;
}

function isListingIntent(query: string): boolean {
  const q = query.toLowerCase();

  return [
    "list my property",
    "add property",
    "post property",
    "create listing",
    "make listing",
    "rent out",
    "sell my property",
    "list property",
  ].some((phrase) => q.includes(phrase));
}

function propertySearchText(property: Property): string {
  const values = Object.values(property).map(safeText).join(" ");

  const bedrooms = safeText(property.bedrooms);
  const bhkText = bedrooms ? `${bedrooms}bhk ${bedrooms} bedroom ${bedrooms} bedrooms` : "";

  const featureText = [
    property.balcony ? "balcony" : "",
    property.gardenArea ? "garden garden area" : "",
    property.terraceArea ? "terrace" : "",
    property.livingRoom ? "living room hall" : "",
  ].join(" ");

  return `${values} ${bhkText} ${featureText}`.toLowerCase();
}

function propertyMatchesQuery(property: Property, query: string): boolean {
  const q = query.trim().toLowerCase();

  if (!q) return true;

  const searchable = propertySearchText(property);

  const normalizedQuery = q
    .replace(/\s+/g, " ")
    .replace("wi-fi", "wifi")
    .replace("wi fi", "wifi");

  const normalizedSearchable = searchable
    .replace(/\s+/g, " ")
    .replace("wi-fi", "wifi")
    .replace("wi fi", "wifi");

  const tokens = normalizedQuery
    .split(" ")
    .map((token) => token.trim())
    .filter(Boolean)
    .filter((token) => !["in", "with", "near", "for", "a", "an", "the"].includes(token));

  if (normalizedSearchable.includes(normalizedQuery)) return true;

  return tokens.every((token) => normalizedSearchable.includes(token));
}

function propertyMatchesMode(property: Property, mode: SearchMode): boolean {
  const text = propertySearchText(property);
  const purpose = safeText(property.purpose).toLowerCase();
  const type = safeText(property.type).toLowerCase();

  if (mode === "Rent") return !purpose || purpose.includes("rent") || purpose.includes("lease");
  if (mode === "Buy") return purpose.includes("sale") || text.includes("sell") || text.includes("plot");
  if (mode === "PG") return type.includes("pg") || type.includes("hostel") || type.includes("room");
  if (mode === "Hotel") return type.includes("hotel") || text.includes("short stay");
  if (mode === "B&B") return type.includes("b&b") || type.includes("bed and breakfast");
  if (mode === "Services") return true;

  return true;
}

function filterProperties(
  sourceProperties: Property[],
  query: string,
  mode: SearchMode,
  listingIntent: boolean
) {
  if (listingIntent) return sourceProperties;

  return sourceProperties.filter((property) => {
    return propertyMatchesMode(property, mode) && propertyMatchesQuery(property, query);
  });
}

function getAssistantReply(
  query: string,
  mode: SearchMode,
  resultCount: number,
  listingIntent: boolean
) {
  if (listingIntent) {
    return "I detected listing intent. I can route you to the property creation flow and later help standardize the listing data.";
  }

  if (resultCount === 0) {
    return `No clean match yet in ${mode}. Try a simpler phrase, a city name, or a property type like 2BHK, PG, B&B, land, flat, or office.`;
  }

  return `I found ${resultCount} matching result${
    resultCount === 1 ? "" : "s"
  } in ${mode}. The results are arranged below.`;
}

function PropertyCard({ property }: { property: Property }) {
  return (
    <Link
      href={`/property/${property.id}`}
      className="group overflow-hidden rounded-3xl border border-slate-200 bg-white shadow-sm transition hover:-translate-y-1 hover:shadow-xl dark:border-white/10 dark:bg-slate-950"
    >
      <div className="relative h-64 overflow-hidden bg-slate-100">
        <img
          src={normalizeImageSrc(property.image)}
          alt={displayText(property.title) || "Property image"}
          className="h-full w-full object-cover transition duration-500 group-hover:scale-105"
        />

        <div className="absolute inset-x-0 bottom-0 bg-gradient-to-t from-slate-950/85 via-slate-950/35 to-transparent p-4 text-white">
          <div className="flex items-end justify-between gap-3">
            <div className="min-w-0">
              <p className="text-xs font-bold uppercase tracking-[0.2em] text-white/70">
                {displayText(property.type) || "Property"}
              </p>

              <h3 className="mt-1 truncate text-lg font-black">
                {displayText(property.title) || "Untitled Property"}
              </h3>

              <p className="mt-1 truncate text-sm text-white/80">
                {[property.location, property.city].map(displayText).filter(Boolean).join(", ") ||
                  "Location not added"}
              </p>
            </div>

            <p className="shrink-0 rounded-full bg-white px-3 py-2 text-sm font-black text-slate-950">
              {displayText(property.price) || "Ask"}
            </p>
          </div>
        </div>

        {property.isVerified && (
          <span className="absolute left-4 top-4 rounded-full bg-white/90 px-3 py-1 text-xs font-black text-slate-950 shadow-sm backdrop-blur">
            Verified
          </span>
        )}
      </div>

      <div className="space-y-4 p-4">
        <div className="flex flex-wrap gap-2 text-xs text-slate-700 dark:text-slate-300">
          {property.bedrooms && (
            <span className="rounded-full bg-slate-100 px-3 py-1 dark:bg-white/10">
              Beds: {displayText(property.bedrooms)}
            </span>
          )}

          {property.bathrooms && (
            <span className="rounded-full bg-slate-100 px-3 py-1 dark:bg-white/10">
              Baths: {displayText(property.bathrooms)}
            </span>
          )}

          {property.area && (
            <span className="rounded-full bg-slate-100 px-3 py-1 dark:bg-white/10">
              {displayText(property.area)}
            </span>
          )}

          {property.status && (
            <span className="rounded-full bg-emerald-50 px-3 py-1 font-bold text-emerald-700 dark:bg-emerald-400/10 dark:text-emerald-200">
              {displayText(property.status)}
            </span>
          )}
        </div>

        <div className="flex items-center justify-between border-t border-slate-100 pt-3 dark:border-white/10">
          <p className="min-w-0 truncate text-sm text-slate-600 dark:text-slate-400">
            {displayText(property.description) || "Property details available on request."}
          </p>

          <span className="ml-3 shrink-0 text-sm font-black text-slate-950 group-hover:text-emerald-700 dark:text-white">
            View {"\u2192"}
          </span>
        </div>
      </div>
    </Link>
  );
}

export default function HomePage() {
  const [savedProperties, setSavedProperties] = useState<Property[]>([]);
  const [query, setQuery] = useState("");
  const [threads, setThreads] = useState<ChatThread[]>(() => [createThread(1)]);
  const [activeThreadId, setActiveThreadId] = useState("");
  const [activeMode, setActiveMode] = useState<SearchMode>("AI Search");
  const [saveGuestChat, setSaveGuestChat] = useState(false);
  const [hasLoadedChatMemory, setHasLoadedChatMemory] = useState(false);

  useEffect(() => {
    try {
      const raw = localStorage.getItem(SAVED_PROPERTIES_KEY);
      const parsed = raw ? JSON.parse(raw) : [];

      if (Array.isArray(parsed)) {
        setSavedProperties(parsed);
      }
    } catch {
      setSavedProperties([]);
    }
  }, []);

  useEffect(() => {
    try {
      const savePreference = window.localStorage.getItem(GUEST_AI_SAVE_KEY) === "true";
      const storedThreads = window.localStorage.getItem(GUEST_AI_THREADS_KEY);

      if (savePreference && storedThreads) {
        const parsed = JSON.parse(storedThreads);

        if (Array.isArray(parsed) && parsed.length > 0) {
          setThreads(parsed);
          setActiveThreadId(parsed[0].id);
          setActiveMode(parsed[0].mode || "AI Search");
          setSaveGuestChat(true);
          setHasLoadedChatMemory(true);
          return;
        }
      }
    } catch {
      // Fall through to fresh session state.
    }

    setThreads((current) => {
      if (current.length > 0) {
        setActiveThreadId(current[0].id);
        setActiveMode(current[0].mode || "AI Search");
        return current;
      }

      const firstThread = createThread(1);
      setActiveThreadId(firstThread.id);
      setActiveMode(firstThread.mode);
      return [firstThread];
    });

    setHasLoadedChatMemory(true);
  }, []);

  useEffect(() => {
    if (!hasLoadedChatMemory) return;

    window.localStorage.setItem(GUEST_AI_SAVE_KEY, saveGuestChat ? "true" : "false");

    if (saveGuestChat) {
      window.localStorage.setItem(GUEST_AI_THREADS_KEY, JSON.stringify(threads));
    } else {
      window.localStorage.removeItem(GUEST_AI_THREADS_KEY);
    }
  }, [hasLoadedChatMemory, saveGuestChat, threads]);

  const allProperties = useMemo<Property[]>(() => {
    return [...(properties as unknown as Property[]), ...savedProperties];
  }, [savedProperties]);

  const activeThread = useMemo(() => {
    return threads.find((thread) => thread.id === activeThreadId) || threads[0];
  }, [activeThreadId, threads]);

  const activeQuery = activeThread?.query || "";
  const listingIntent = isListingIntent(activeQuery);

  const visibleProperties = useMemo(() => {
    return filterProperties(allProperties, activeQuery, activeMode, listingIntent);
  }, [allProperties, activeMode, activeQuery, listingIntent]);

  function updateActiveThread(updates: Partial<ChatThread>) {
    setThreads((current) =>
      current.map((thread) =>
        thread.id === activeThread?.id
          ? {
              ...thread,
              ...updates,
            }
          : thread
      )
    );
  }

  function appendMessage(role: ChatMessage["role"], text: string) {
    setThreads((current) =>
      current.map((thread) =>
        thread.id === activeThread?.id
          ? {
              ...thread,
              messages: [
                ...thread.messages,
                {
                  id: makeId(role),
                  role,
                  text,
                },
              ],
            }
          : thread
      )
    );
  }

  function handleSearch(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    const cleanQuery = query.trim();

    if (!cleanQuery || !activeThread) return;

    const isListing = isListingIntent(cleanQuery);
    const nextResults = filterProperties(allProperties, cleanQuery, activeMode, isListing);
    const assistantText = getAssistantReply(
      cleanQuery,
      activeMode,
      nextResults.length,
      isListing
    );

    setThreads((current) =>
      current.map((thread) =>
        thread.id === activeThread.id
          ? {
              ...thread,
              query: cleanQuery,
              mode: activeMode,
              title:
                thread.messages.length === 0 && thread.title.startsWith("Context")
                  ? cleanQuery.slice(0, 22) || thread.title
                  : thread.title,
              messages: [
                ...thread.messages,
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
              ],
            }
          : thread
      )
    );

    setQuery("");
  }

  function handleChipClick(chip: string) {
    setQuery(chip);
  }

  function clearCurrentThread() {
    if (!activeThread) return;

    updateActiveThread({
      query: "",
      messages: [],
      mode: activeMode,
    });

    setQuery("");
  }

  function createNewThread() {
    const nextThread = createThread(threads.length + 1);

    setThreads((current) => [nextThread, ...current]);
    setActiveThreadId(nextThread.id);
    setActiveMode(nextThread.mode);
    setQuery("");
  }

  function selectThread(thread: ChatThread) {
    setActiveThreadId(thread.id);
    setActiveMode(thread.mode);
    setQuery("");
  }

  function handleModeChange(mode: SearchMode) {
    setActiveMode(mode);

    if (activeThread) {
      updateActiveThread({
        mode,
      });
    }
  }

  function toggleSaveGuestChat() {
    setSaveGuestChat((current) => !current);
  }

  return (
    <main className="min-h-screen overflow-x-hidden bg-slate-50 pb-28 text-slate-950 dark:bg-slate-950 dark:text-white md:pb-0">
      <span id="home" className="block scroll-mt-28" />

      <section className="mx-auto max-w-7xl px-3 pb-10 pt-8 md:px-6 md:pb-14">
        <div className="relative max-w-full overflow-hidden rounded-[2rem] border border-white/20 bg-slate-950 px-3 py-5 text-white shadow-2xl md:px-10 md:py-12">
          <div className="absolute inset-0 bg-[radial-gradient(circle_at_top_left,rgba(16,185,129,0.28),transparent_35%),radial-gradient(circle_at_bottom_right,rgba(59,130,246,0.22),transparent_30%)]" />
          <div className="absolute -right-20 -top-20 h-72 w-72 rounded-full bg-emerald-400/10 blur-3xl" />
          <div className="absolute -bottom-24 left-20 h-72 w-72 rounded-full bg-blue-500/10 blur-3xl" />

          <div className="relative mx-auto grid max-w-5xl gap-5">
            <div className="mx-auto max-w-3xl text-center">
              <div className="mb-4 inline-flex items-center gap-2 rounded-full border border-white/15 bg-white/10 px-3 py-2 text-[11px] font-bold uppercase tracking-[0.18em] text-emerald-100 backdrop-blur">
                <span className="h-2 w-2 rounded-full bg-emerald-300 shadow-[0_0_16px_rgba(110,231,183,0.9)]" />
                StayFinder AI workspace
              </div>

              <h1 className="text-3xl font-black tracking-tight md:text-6xl">
                Search like chat. Browse like home.
              </h1>

              <p className="mx-auto mt-4 max-w-2xl text-sm leading-6 text-slate-200 md:text-lg md:leading-7">
                One clean portal for properties, stays, PGs, B&Bs, services, and assisted discovery.
              </p>
            </div>

            <div className="mx-auto w-full max-w-3xl rounded-[1.75rem] border border-white/15 bg-white/10 p-2 shadow-2xl backdrop-blur-xl md:p-3">
              <div className="w-full max-w-full rounded-[1.35rem] bg-slate-950/75 p-2 ring-1 ring-white/10 md:p-4">
                <div className="mb-3 flex w-full max-w-full items-center gap-2 overflow-x-auto pb-1">
                  {threads.map((thread) => (
                    <button
                      key={thread.id}
                      type="button"
                      onClick={() => selectThread(thread)}
                      className={`shrink-0 rounded-full px-3 py-2 text-xs font-black transition ${
                        activeThread?.id === thread.id
                          ? "bg-white text-slate-950"
                          : "bg-white/10 text-white ring-1 ring-white/10 hover:bg-white/20"
                      }`}
                    >
                      {thread.title}
                    </button>
                  ))}

                  <button
                    type="button"
                    onClick={createNewThread}
                    className="shrink-0 rounded-full bg-emerald-500 px-3 py-2 text-xs font-black text-white transition hover:bg-emerald-600"
                  >
                    + New
                  </button>
                </div>

                {activeThread?.messages.length > 0 && (
                  <div className="mb-3 max-h-48 space-y-2 overflow-y-auto rounded-3xl border border-white/10 bg-white/5 p-3">
                    {activeThread.messages.map((message) => (
                      <div
                        key={message.id}
                        className={`flex ${
                          message.role === "user" ? "justify-end" : "justify-start"
                        }`}
                      >
                        <div
                          className={`max-w-[86%] rounded-3xl px-4 py-3 text-sm leading-6 ${
                            message.role === "user"
                              ? "bg-white text-slate-950"
                              : "border border-white/10 bg-white/10 text-slate-100"
                          }`}
                        >
                          {message.text}
                        </div>
                      </div>
                    ))}
                  </div>
                )}

                <form
                  onSubmit={handleSearch}
                  className="w-full max-w-full rounded-3xl bg-white p-2 text-slate-950 shadow-xl"
                >
                  <div className="flex w-full max-w-full gap-2 overflow-x-auto border-b border-slate-100 pb-2">
                    {searchModes.map((mode) => (
                      <button
                        key={mode}
                        type="button"
                        onClick={() => handleModeChange(mode)}
                        className={`shrink-0 rounded-full px-3 py-2 text-xs font-black transition ${
                          activeMode === mode
                            ? "bg-slate-950 text-white"
                            : "bg-slate-100 text-slate-700 hover:bg-slate-200"
                        }`}
                      >
                        {mode}
                      </button>
                    ))}
                  </div>

                  <div className="mt-2 flex w-full max-w-full items-end gap-2">
                    <label className="grid h-10 w-10 shrink-0 cursor-pointer place-items-center rounded-2xl bg-slate-100 text-lg font-black text-slate-700 transition hover:bg-slate-200 md:h-11 md:w-11">
                      +
                      <input type="file" className="hidden" aria-label="Attach property file" />
                    </label>

                    <textarea
                      value={query}
                      onChange={(event) => setQuery(event.target.value)}
                      placeholder="Tell me what you need. Example: 2BHK near school in Panaji under 30k with parking..."
                      rows={2}
                      className="min-h-10 min-w-0 flex-1 resize-none rounded-2xl border border-slate-100 px-3 py-3 text-sm text-slate-950 outline-none transition focus:border-emerald-400 md:min-h-11 md:px-4"
                    />

                    <div className="flex shrink-0 flex-col items-center gap-1">
                      <button
                        type="button"
                        onClick={toggleSaveGuestChat}
                        className={`relative h-10 w-5 rounded-full transition ${
                          saveGuestChat ? "bg-emerald-500" : "bg-slate-300"
                        }`}
                        aria-label="Toggle guest chat saving"
                        title="Save guest chat"
                      >
                        <span
                          className={`absolute left-1 top-1 h-3 w-3 rounded-full bg-white shadow transition-transform duration-300 ${
                            saveGuestChat ? "translate-y-0" : "translate-y-5"
                          }`}
                        />
                      </button>

                      <span className="hidden text-[9px] font-black uppercase tracking-wide text-slate-500 sm:inline">
                        Save
                      </span>
                    </div>

                    <button
                      type="submit"
                      className="grid h-10 shrink-0 place-items-center rounded-2xl bg-emerald-600 px-3 text-xs font-black text-white transition hover:bg-emerald-700 md:h-11 md:px-4 md:text-sm"
                    >
                      Send
                    </button>
                  </div>

                  <div className="mt-2 flex items-center justify-between gap-2">
                    <div className="h-1 min-w-0 flex-1 overflow-hidden rounded-full bg-slate-100">
                      <div
                        className="h-full w-full animate-pulse"
                        style={{
                          background:
                            "linear-gradient(90deg,#ef4444,#f97316,#eab308,#22c55e,#06b6d4,#3b82f6,#8b5cf6,#ec4899)",
                        }}
                      />
                    </div>

                    {activeThread?.messages.length > 0 && (
                      <button
                        type="button"
                        onClick={clearCurrentThread}
                        className="shrink-0 rounded-full px-2 py-1 text-[10px] font-black text-slate-500 transition hover:bg-slate-100 hover:text-slate-900"
                      >
                        Clear
                      </button>
                    )}
                  </div>
                </form>

                <div className="mt-3 flex max-w-full items-center gap-2 overflow-x-auto pb-1">
                  <span className="shrink-0 text-xs font-bold uppercase tracking-[0.18em] text-slate-400">
                    Try
                  </span>

                  {suggestionChips.map((chip) => (
                    <button
                      key={chip}
                      type="button"
                      onClick={() => handleChipClick(chip)}
                      className="shrink-0 rounded-full bg-white/10 px-3 py-2 text-xs font-semibold text-white ring-1 ring-white/10 transition hover:bg-white/20"
                    >
                      {chip}
                    </button>
                  ))}
                </div>
              </div>
            </div>

            <div className="mx-auto flex max-w-3xl flex-wrap justify-center gap-2 text-xs text-slate-300">
              <span className="rounded-full bg-white/10 px-3 py-2 ring-1 ring-white/10">
                Guest chat: {saveGuestChat ? "saving on this browser" : "private session"}
              </span>
              <span className="rounded-full bg-white/10 px-3 py-2 ring-1 ring-white/10">
                Context tabs: active
              </span>
            </div>
          </div>
        </div>
      </section>

      {activeQuery && (
        <section className="mx-auto max-w-7xl px-4 pb-8 md:px-6">
          <div className="rounded-3xl border border-slate-200 bg-white p-4 shadow-sm dark:border-white/10 dark:bg-white/5">
            <p className="text-sm font-semibold text-slate-700 dark:text-slate-200">
              Mode: <span className="font-black text-slate-950 dark:text-white">{activeMode}</span>
              {" · "}
              {listingIntent
                ? "Listing flow detected."
                : visibleProperties.length > 0
                  ? `Showing ${visibleProperties.length} result${
                      visibleProperties.length === 1 ? "" : "s"
                    } for "${activeQuery}".`
                  : `No properties found for "${activeQuery}".`}
            </p>
          </div>
        </section>
      )}

      {listingIntent && (
        <section className="mx-auto max-w-7xl px-4 pb-10 md:px-6">
          <div className="rounded-3xl border border-emerald-200 bg-emerald-50 p-6 shadow-sm dark:border-emerald-300/20 dark:bg-emerald-400/10">
            <h2 className="text-2xl font-black text-slate-900 dark:text-white">
              Create your property listing
            </h2>

            <p className="mt-2 max-w-2xl text-slate-700 dark:text-slate-300">
              Add your property details, save the listing, and it will appear on the homepage.
            </p>

            <Link
              href="/list-property"
              className="mt-5 inline-flex rounded-2xl bg-emerald-600 px-5 py-3 font-black text-white transition hover:bg-emerald-700"
            >
              Go to List Property {"\u2192"}
            </Link>
          </div>
        </section>
      )}

      <section id="properties" className="mx-auto max-w-7xl scroll-mt-28 px-4 pb-16 md:px-6">
        <div className="mb-6 flex flex-col justify-between gap-3 md:flex-row md:items-end">
          <div>
            <p className="text-sm font-black uppercase tracking-[0.2em] text-emerald-700 dark:text-emerald-300">
              Visual discovery
            </p>
            <h2 className="mt-2 text-3xl font-black text-slate-900 dark:text-white">
              Available Properties
            </h2>
            <p className="mt-2 text-slate-600 dark:text-slate-400">
              Browse visually, search normally, or continue through the AI prompt.
            </p>
          </div>

          <Link
            href="/list-property"
            className="inline-flex w-fit rounded-2xl bg-emerald-600 px-5 py-3 font-black text-white transition hover:bg-emerald-700"
          >
            + List Property
          </Link>
        </div>

        {visibleProperties.length > 0 ? (
          <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
            {visibleProperties.map((property) => (
              <PropertyCard key={String(property.id)} property={property} />
            ))}
          </div>
        ) : (
          <div className="rounded-3xl border border-slate-200 bg-white p-8 text-center shadow-sm dark:border-white/10 dark:bg-white/5">
            <h3 className="text-xl font-black text-slate-900 dark:text-white">
              No properties found
            </h3>
            <p className="mt-2 text-slate-600 dark:text-slate-400">
              Try a city, property type, feature, or a simpler search like “2BHK” or “land”.
            </p>
          </div>
        )}
      </section>

      <section id="services" className="mx-auto max-w-7xl scroll-mt-28 px-4 pb-16 md:px-6">
        <div className="rounded-3xl border border-slate-200 bg-white p-6 shadow-sm dark:border-white/10 dark:bg-white/5">
          <div className="flex flex-col gap-4 md:flex-row md:items-center md:justify-between">
            <div>
              <p className="text-sm font-black uppercase tracking-[0.2em] text-slate-500 dark:text-slate-400">
                Services portal
              </p>
              <h2 className="mt-2 text-2xl font-black text-slate-900 dark:text-white">
                One portal to the business
              </h2>
              <p className="mt-2 max-w-2xl text-sm leading-6 text-slate-600 dark:text-slate-400">
                Services will connect property needs, rentals, support, agents, and future business
                modules without changing the core StayFinder identity.
              </p>
            </div>

            <Link
              href="/admin/services"
              className="inline-flex w-fit rounded-2xl bg-slate-950 px-5 py-3 text-sm font-black text-white transition hover:bg-slate-800 dark:bg-white dark:text-slate-950"
            >
              Services control {"\u2192"}
            </Link>
          </div>
        </div>
      </section>

      <section className="hidden" aria-hidden="true">
        <div id="hotels" className="scroll-mt-28">
          Hotels portal placeholder
        </div>
        <div id="bnb" className="scroll-mt-28">
          B&B portal placeholder
        </div>
        <div id="pg" className="scroll-mt-28">
          PG portal placeholder
        </div>
      </section>

      <section id="contact" className="mx-auto max-w-7xl scroll-mt-28 px-4 pb-20 md:px-6">
        <div className="rounded-3xl bg-white p-8 shadow-sm dark:bg-white/5">
          <h2 className="text-2xl font-black text-slate-900 dark:text-white">Contact StayFinder</h2>

          <p className="mt-3 max-w-3xl text-slate-700 dark:text-slate-300">
            For property listings, owner support, buyer enquiries, rental help, partnerships, or
            service questions, contact the StayFinder team.
          </p>

          <div className="mt-5 grid gap-3 text-slate-700 dark:text-slate-300 md:grid-cols-3">
            <p>
              <span className="font-black text-slate-900 dark:text-white">Phone:</span> +91 00000 00000
            </p>

            <p>
              <span className="font-black text-slate-900 dark:text-white">Email:</span> hello@stayfinder.in
            </p>

            <p>
              <span className="font-black text-slate-900 dark:text-white">Location:</span> Goa, India
            </p>
          </div>
        </div>
      </section>
    </main>
  );
}
'@

Set-Content -Path $navbarFile -Value $navbarContent -Encoding UTF8
Set-Content -Path $pageFile -Value $pageContent -Encoding UTF8

Write-Host ""
Write-Host "Homepage correction patch complete."
Write-Host "Updated:"
Write-Host $navbarFile
Write-Host $pageFile
Write-Host ""
Write-Host "Backups saved in:"
Write-Host $backupDir
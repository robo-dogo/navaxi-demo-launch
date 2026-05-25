"use client";

import DemoWorkspaceNav from "@/components/DemoWorkspaceNav";

import { FormEvent, useEffect, useState } from "react";
import { fetchCentralDemoListings, type CentralDemoListing } from "@/lib/demoCentralStore";
import { saveDemoEvent } from "@/lib/demoEventStore";
import { properties } from "@/data/properties";

type ShellMode = "browse" | "listing" | "buildProject" | "detail" | "regularDetail" | "chat" | "saved" | "contact" | "legal" | "inbox" | "notice" | "maintenance" | "notFound" | "signIn" | "workspace" | "maindesk";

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
  { id: "browse", label: "Browse", short: "B" },
  { id: "listing", label: "Post", short: "P" },
  { id: "buildProject", label: "Build", short: "B+" },
  { id: "detail", label: "Detail", short: "D" },
  { id: "regularDetail", label: "Regular", short: "R" },
  { id: "contact", label: "Contact", short: "C" },
  { id: "legal", label: "Legal", short: "L" },
  { id: "inbox", label: "Inbox", short: "I" },
  { id: "notice", label: "Notice", short: "N" },
  { id: "signIn", label: "Sign In", short: "S" },
  { id: "workspace", label: "Work", short: "W" },
  { id: "maindesk", label: "Maindesk", short: "M" },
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
    label: "Post Listing",
    pageTitle: "Regular listing form",
    aiTitle: "AI Listing",
    versionMode: "both",
  },
  buildProject: {
    label: "Build Project",
    pageTitle: "Build a Project walkthrough",
    aiTitle: "Build Project assistant",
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
  contact: {
    label: "Contact",
    pageTitle: "Contact and consultation page",
    aiTitle: "AI consultation assistant",
    versionMode: "both",
  },
  legal: {
    label: "Legal",
    pageTitle: "Legal guide and platform policies",
    aiTitle: "AI legal clarity guide",
    versionMode: "both",
  },
  inbox: {
    label: "Inbox",
    pageTitle: "Messages and conversations",
    aiTitle: "AI conversation memory",
    versionMode: "both",
  },
  notice: {
    label: "Notice",
    pageTitle: "Important notices and updates",
    aiTitle: "AI notice explainer",
    versionMode: "both",
  },
  maintenance: {
    label: "Maintenance",
    pageTitle: "Service temporarily unavailable",
    aiTitle: "AI status assistant",
    versionMode: "both",
  },
  notFound: {
    label: "404",
    pageTitle: "Page not found",
    aiTitle: "AI route helper",
    versionMode: "both",
  },
  signIn: {
    label: "Sign In",
    pageTitle: "Role-based sign in",
    aiTitle: "AI onboarding guide",
    versionMode: "both",
  },
  workspace: {
    label: "Workspace",
    pageTitle: "Team workspace",
    aiTitle: "AI work organizer",
    versionMode: "both",
  },
  maindesk: {
    label: "Maindesk",
    pageTitle: "Contact Maindesk",
    aiTitle: "Maindesk assistant",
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

function readCentralShellString(
  payload: Record<string, unknown>,
  keys: string[],
  fallback = ""
) {
  for (const key of keys) {
    const value = payload[key];

    if (typeof value === "string" && value.trim().length > 0) {
      return value.trim();
    }
  }

  return fallback;
}

function centralRowToShellProperty(row: CentralDemoListing): ShellProperty {
  const payload = row.payload || {};
  const localListingId = readCentralShellString(payload, ["localListingId"]);

  return {
    id: localListingId || `central-${row.id}`,
    title:
      row.title ||
      readCentralShellString(payload, ["title", "propertyTitle", "name"], "Untitled central listing"),
    location: readCentralShellString(payload, ["location", "address", "area"], "Location not provided"),
    city:
      row.city ||
      readCentralShellString(payload, ["city", "locationCity", "propertyCity"], "City not provided"),
    price: readCentralShellString(payload, ["price", "rent", "salePrice"], "Price not provided"),
    type: readCentralShellString(payload, ["type", "category"], "Demo Listing"),
    bedrooms: readCentralShellString(payload, ["bedrooms", "beds"], "2"),
    area: readCentralShellString(payload, ["area", "size"], "Area not provided"),
    image: readCentralShellString(payload, ["image", "coverImage", "photo"], "/property1.jpg"),
    description:
      readCentralShellString(payload, ["description", "note", "notes"]) ||
      "Central shared demo listing.",
    status:
      readCentralShellString(payload, ["status"], row.status || "demo_visible") ||
      "demo_visible",
  };
}

function mergeShellDisplayListings(
  centralListings: ShellProperty[],
  localListings: ShellProperty[]
) {
  const localIds = new Set(localListings.map((listing) => String(listing.id)));

  return centralListings.filter((listing) => !localIds.has(String(listing.id)));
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
  const [propertyMediaIndex, setPropertyMediaIndex] = useState(0);
  const [propertyDetailLiked, setPropertyDetailLiked] = useState(false);
  const isBrowseBasicMode = activeMode === "browse" && viewMode === "basic";
  const isCanvasImmersive =
    ["browse", "detail", "regularDetail"].includes(activeMode) || isBrowseBasicMode;
  const [expandedBasicPropertyId, setExpandedBasicPropertyId] = useState<string | null>(null);
  const [likedBasicPropertyIds, setLikedBasicPropertyIds] = useState<string[]>([]);
  const [basicShareCounts, setBasicShareCounts] = useState<Record<string, number>>({});
  const [basicMediaIndexes, setBasicMediaIndexes] = useState<Record<string, number>>({});
  const [messages, setMessages] = useState<ChatMessage[]>([
    {
      id: "welcome",
      role: "assistant",
      text:
        "Shellpage law: promptbar and chatbot panel share one fixed shell layer. Only inner payloads scroll.",
    },
  ]);

  const [demoListings, setDemoListings] = useState<ShellProperty[]>([]);
  const [centralListings, setCentralListings] = useState<ShellProperty[]>([]);
  const [demoListingSuccess, setDemoListingSuccess] = useState("");
  const [selectedCity, setSelectedCity] = useState("All Cities");
  const [isCitySelectorOpen, setIsCitySelectorOpen] = useState(false);
  const [selectedArea, setSelectedArea] = useState("All Areas");
  const [isAreaSelectorOpen, setIsAreaSelectorOpen] = useState(false);

  const demoListingStorageKey = "navaxi-demo-listings";

  useEffect(() => {
    try {
      const savedListings = window.localStorage.getItem(demoListingStorageKey);

      if (savedListings) {
        const parsedListings = JSON.parse(savedListings) as ShellProperty[];
        setDemoListings(parsedListings);
      }

      const params = new URLSearchParams(window.location.search);
      const sharedListing = params.get("demoListing");

      if (sharedListing) {
        const parsedSharedListing = decodeDemoListing(sharedListing);

        setDemoListings((current) => {
          const exists = current.some(
            (property) => String(property.id) === String(parsedSharedListing.id)
          );

          return exists ? current : [parsedSharedListing, ...current];
        });

        setSelectedPropertyId(String(parsedSharedListing.id));
        setActiveMode("detail");
      }
    } catch {
      // Demo-safe: ignore malformed local storage or malformed shared links.
    }
  }, []);

  useEffect(() => {
    try {
      window.localStorage.setItem(demoListingStorageKey, JSON.stringify(demoListings));
    } catch {
      // Demo-safe: ignore local storage write failures.
    }
  }, [demoListings]);

  useEffect(() => {
    let isMounted = true;

    async function loadCentralListingsForShellpage() {
      try {
        const rows = await fetchCentralDemoListings();

        if (!isMounted) return;

        setCentralListings(rows.map(centralRowToShellProperty));
      } catch (error) {
        console.error("Shellpage central listings load failed:", error);
      }
    }

    void loadCentralListingsForShellpage();

    return () => {
      isMounted = false;
    };
  }, []);
  const [accountStep, setAccountStep] = useState<"signIn" | "intent" | "details" | "prepare" | "ready">("signIn");
  const [selectedIntents, setSelectedIntents] = useState<string[]>(["sellList"]);
  const [accountProfile, setAccountProfile] = useState({
    name: "Demo User",
    contact: "",
    city: "Jamshedpur",
  });

  const [maindeskTickets, setMaindeskTickets] = useState([
    {
      id: "ticket-demo-1",
      title: "Verification photo unclear",
      category: "Verification help",
      priority: "Normal",
      status: "In review",
      body: "Consultant needs Maindesk guidance before approving a property media set.",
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

  const combinedProperties = [...mergeShellDisplayListings(centralListings, demoListings), ...demoListings, ...shellProperties];

  const supportedIndianCityGroups = [
    {
      state: "Jharkhand",
      city: "Jamshedpur",
      areas: ["Sakchi", "Bistupur", "Mango", "Adityapur"],
    },
    {
      state: "Jharkhand",
      city: "Ranchi",
      areas: [],
    },
    {
      state: "Delhi",
      city: "Delhi",
      areas: [],
    },
    {
      state: "Maharashtra",
      city: "Mumbai",
      areas: [],
    },
    {
      state: "Karnataka",
      city: "Bengaluru",
      areas: [],
    },
    {
      state: "West Bengal",
      city: "Kolkata",
      areas: [],
    },
    {
      state: "Tamil Nadu",
      city: "Chennai",
      areas: [],
    },
    {
      state: "Telangana",
      city: "Hyderabad",
      areas: [],
    },
    {
      state: "Maharashtra",
      city: "Pune",
      areas: [],
    },
  ];

  const knownAreaNames = new Set(
    supportedIndianCityGroups
      .flatMap((group) => group.areas)
      .map((area) => area.toLowerCase())
  );

  function propertyLocationText(property: ShellProperty) {
    return `${safeText(property.city)} ${safeText(property.location)} ${safeText(
      property.title
    )}`.toLowerCase();
  }

  const listingCitiesFromFeed = combinedProperties
    .map((property) => safeText(property.city).trim())
    .filter(Boolean)
    .filter((city) => !knownAreaNames.has(city.toLowerCase()));

  const cityOptions = [
    "All Cities",
    ...Array.from(
      new Set([
        ...supportedIndianCityGroups.map((group) => group.city),
        ...listingCitiesFromFeed,
      ])
    ),
  ];

  const selectedCityGroup = supportedIndianCityGroups.find(
    (group) => group.city === selectedCity
  );

  function propertyMatchesCity(property: ShellProperty, city: string) {
    if (city === "All Cities") return true;

    const text = propertyLocationText(property);
    const cityGroup = supportedIndianCityGroups.find((group) => group.city === city);

    if (text.includes(city.toLowerCase())) return true;

    if (cityGroup) {
      return cityGroup.areas.some((area) => text.includes(area.toLowerCase()));
    }

    return false;
  }

  const cityFilteredProperties =
    selectedCity === "All Cities"
      ? combinedProperties
      : combinedProperties.filter((property) => propertyMatchesCity(property, selectedCity));

  const areaOptions =
    selectedCity === "All Cities"
      ? []
      : [
          "All Areas",
          ...Array.from(new Set(selectedCityGroup?.areas || [])),
        ];

  function propertyMatchesArea(property: ShellProperty, area: string) {
    if (area === "All Areas") return true;

    return propertyLocationText(property).includes(area.toLowerCase());
  }

  const visibleProperties =
    selectedCity === "All Cities" || selectedArea === "All Areas"
      ? cityFilteredProperties
      : cityFilteredProperties.filter((property) => propertyMatchesArea(property, selectedArea));

  function cityListingCount(city: string) {
    if (city === "All Cities") return combinedProperties.length;

    return combinedProperties.filter((property) => propertyMatchesCity(property, city)).length;
  }

  function areaListingCount(area: string) {
    if (area === "All Areas") return cityFilteredProperties.length;

    return cityFilteredProperties.filter((property) => propertyMatchesArea(property, area)).length;
  }
  const selectedProperty =
    combinedProperties.find((property) => String(property.id) === selectedPropertyId) ||
    combinedProperties[0];

  function trackShellEvent(input: Parameters<typeof saveDemoEvent>[0]) {
    void saveDemoEvent({
      page: "/shellpage",
      mode: activeMode,
      actor_role: "demo_user",
      ...input,
    }).catch((error) => {
      console.error("Shell interaction event failed:", error);
    });
  }

  function openMode(mode: ShellMode) {
    trackShellEvent({
      event_type: "mode_opened",
      mode,
      journey: "shell_navigation",
      stage: "mode_opened",
      metadata: {
        previousMode: activeMode,
        nextMode: mode,
      },
    });

    setActiveMode(mode);
    setIsOpen(true);
  }

  function openProperty(property: ShellProperty) {
    trackShellEvent({
      event_type: "property_opened",
      mode: "browse",
      journey: "browse_journey",
      stage: "property_detail_opened",
      entity_type: "property",
      entity_id: String(property.id),
      metadata: {
        title: safeText(property.title),
        city: safeText(property.city),
        location: safeText(property.location),
        price: safeText(property.price),
        type: safeText(property.type),
      },
    });

    setSelectedPropertyId(String(property.id));
    setActiveMode("detail");
    setIsOpen(true);
  }

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    const cleanQuery = query.trim();
    if (!cleanQuery) return;

    const lower = cleanQuery.toLowerCase();

    trackShellEvent({
      event_type: "prompt_submitted",
      journey: "promptbar",
      stage: "query_submitted",
      metadata: {
        queryPreview: cleanQuery.slice(0, 160),
      },
    });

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

  function encodeDemoListing(property: ShellProperty) {
    const json = JSON.stringify(property);
    const bytes = new TextEncoder().encode(json);
    const binary = Array.from(bytes, (byte) => String.fromCharCode(byte)).join("");

    return encodeURIComponent(window.btoa(binary));
  }

  function decodeDemoListing(value: string) {
    const safeValue = decodeURIComponent(value).replace(/ /g, "+");
    const binary = window.atob(safeValue);
    const bytes = Uint8Array.from(binary, (char) => char.charCodeAt(0));

    return JSON.parse(new TextDecoder().decode(bytes)) as ShellProperty;
  }

  function copyDemoListingLink(property: ShellProperty) {
    try {
      const encodedListing = encodeDemoListing(property);
      const shareUrl = `${window.location.origin}${window.location.pathname}?demoListing=${encodedListing}`;

      void navigator.clipboard?.writeText(shareUrl);
    } catch {
      // Demo-safe: ignore clipboard failures.
    }
  }

  function handleMaindeskTicketSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    const formData = new FormData(event.currentTarget);

    const title = String(formData.get("title") || "Maindesk request").trim();
    const category = String(formData.get("category") || "General support").trim();
    const priority = String(formData.get("priority") || "Normal").trim();
    const body = String(formData.get("body") || "Support requested from Maindesk.").trim();

    setMaindeskTickets((current) => [
      {
        id: `ticket-${Date.now()}`,
        title,
        category,
        priority,
        status: "Open",
        body,
      },
      ...current,
    ]);

    event.currentTarget.reset();
  }
  function handleDemoListingSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    const formData = new FormData(event.currentTarget);

    const title = String(formData.get("title") || "Demo property").trim();
    const location = String(formData.get("location") || "Demo location").trim();
    const price = String(formData.get("price") || "On request").trim();
    const type = String(formData.get("type") || "Property").trim();
    const description = String(formData.get("description") || "Demo listing created from Shellpage.").trim();
    const image = String(formData.get("image") || "/property1.jpg").trim();
    const status = String(formData.get("status") || "Needs Human Verification").trim();

    const newListing: ShellProperty = {
      id: `demo-${Date.now()}`,
      title,
      location,
      city: location,
      price,
      type,
      bedrooms: String(formData.get("bedrooms") || "2"),
      area: String(formData.get("area") || "1200 sq.ft"),
      image,
      description,
      status,
    };

    trackShellEvent({
      event_type: "listing_saved",
      mode: "listing",
      journey: "listing_journey",
      stage: "shell_listing_submitted",
      entity_type: "listing",
      entity_id: String(newListing.id),
      metadata: {
        title,
        location,
        price,
        type,
        status,
      },
    });

    setDemoListings((current) => [newListing, ...current]);
    setSelectedPropertyId(String(newListing.id));
    setDemoListingSuccess(`${title} is now visible in the demo feed.`);
    setActiveMode("detail");
    setIsOpen(true);

    event.currentTarget.reset();
  }

  function renderCitySelector(surface: "chatbot" | "regular" = "chatbot") {
    const shellMode = surface === "chatbot";

    if (shellMode) {
      return (
        <div className="relative flex justify-end gap-1.5">
          <button
            type="button"
            onClick={() => setIsCitySelectorOpen((current) => !current)}
            className="rounded-lg bg-emerald-300 px-2.5 py-1.5 text-[10px] font-black text-slate-950 transition active:scale-95"
          >
            Choose City
          </button>

          {selectedCity !== "All Cities" && areaOptions.length > 0 && (
            <button
              type="button"
              onClick={() => setIsAreaSelectorOpen((current) => !current)}
              className="rounded-lg bg-amber-300 px-2.5 py-1.5 text-[10px] font-black text-slate-950 transition active:scale-95"
            >
              Area
            </button>
          )}

          {isCitySelectorOpen && (
            <div className="absolute right-0 top-10 z-40 w-[min(18rem,calc(100vw-2rem))] rounded-xl bg-slate-950/95 p-2 shadow-2xl ring-1 ring-white/10">
              <div className="grid max-h-44 grid-cols-2 gap-1.5 overflow-y-auto pr-1">
                {cityOptions.map((city) => {
                  const active = selectedCity === city;
                  const count = cityListingCount(city);
                  const cityGroup = supportedIndianCityGroups.find((group) => group.city === city);
                  const label = cityGroup ? `${city}` : city;

                  return (
                    <button
                      key={city}
                      type="button"
                      onClick={() => {
                        trackShellEvent({
                          event_type: "city_selected",
                          journey: "browse_journey",
                          stage: "city_filter_selected",
                          metadata: {
                            selectedCity: city,
                            listingCount: cityListingCount(city),
                          },
                        });

                        setSelectedCity(city);
                        setSelectedArea("All Areas");
                        setIsCitySelectorOpen(false);
                      }}
                      className={`rounded-lg px-2 py-2 text-[10px] font-black transition active:scale-95 ${
                        active
                          ? "bg-emerald-300 text-slate-950"
                          : "bg-white/10 text-white hover:bg-white/15"
                      } ${count === 0 && city !== "All Cities" ? "opacity-50" : ""}`}
                    >
                      {label} ({count})
                    </button>
                  );
                })}
              </div>
            </div>
          )}

          {isAreaSelectorOpen && selectedCity !== "All Cities" && areaOptions.length > 0 && (
            <div className="absolute right-0 top-10 z-40 w-[min(16rem,calc(100vw-2rem))] rounded-xl bg-slate-950/95 p-2 shadow-2xl ring-1 ring-white/10">
              <div className="grid max-h-36 grid-cols-2 gap-1.5 overflow-y-auto pr-1">
                {areaOptions.map((area) => {
                  const active = selectedArea === area;
                  const count = areaListingCount(area);

                  return (
                    <button
                      key={area}
                      type="button"
                      onClick={() => {
                        trackShellEvent({
                          event_type: "area_selected",
                          journey: "browse_journey",
                          stage: "area_filter_selected",
                          metadata: {
                            selectedCity,
                            selectedArea: area,
                            listingCount: areaListingCount(area),
                          },
                        });

                        setSelectedArea(area);
                        setIsAreaSelectorOpen(false);
                      }}
                      className={`rounded-lg px-2 py-2 text-[10px] font-black transition active:scale-95 ${
                        active
                          ? "bg-amber-300 text-slate-950"
                          : "bg-white/10 text-white hover:bg-white/15"
                      } ${count === 0 && area !== "All Areas" ? "opacity-50" : ""}`}
                    >
                      {area} ({count})
                    </button>
                  );
                })}
              </div>
            </div>
          )}
        </div>
      );
    }

    return (
      <div className="rounded-xl bg-white p-4 text-slate-950 shadow-sm ring-1 ring-slate-200">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div>
            <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
              City Selector
            </p>
            <p className="mt-1 text-sm font-black text-slate-950">
              {selectedCity === "All Cities" ? "Showing all cities" : `Showing ${selectedCity}`}
            </p>
            <p className="mt-1 text-xs font-bold text-slate-500">
              {visibleProperties.length} visible listing{visibleProperties.length === 1 ? "" : "s"}
            </p>
          </div>

          <button
            type="button"
            onClick={() => setIsCitySelectorOpen((current) => !current)}
            className="rounded-lg bg-slate-950 px-2.5 py-1.5 text-[10px] font-black text-white transition active:scale-95"
          >
            {isCitySelectorOpen ? "Hide Cities" : "Choose City"}
          </button>
        </div>

        {isCitySelectorOpen && (
          <div className="mt-3 flex max-h-44 flex-wrap gap-2 overflow-y-auto pr-1">
            {cityOptions.map((city) => {
              const active = selectedCity === city;
              const count = cityListingCount(city);
              const cityGroup = supportedIndianCityGroups.find((group) => group.city === city);
              const label = cityGroup ? `${city}, ${cityGroup.state}` : city;

              return (
                <button
                  key={city}
                  type="button"
                  onClick={() => {
                    trackShellEvent({
                      event_type: "city_selected",
                      journey: "browse_journey",
                      stage: "city_filter_selected",
                      metadata: {
                        selectedCity: city,
                        listingCount: cityListingCount(city),
                      },
                    });

                    setSelectedCity(city);
                    setSelectedArea("All Areas");
                    setIsCitySelectorOpen(false);
                  }}
                  className={`rounded-full px-3 py-2 text-[11px] font-black transition active:scale-95 ${
                    active
                      ? "bg-emerald-300 text-slate-950"
                      : "bg-slate-100 text-slate-700 hover:bg-slate-200"
                  } ${count === 0 && city !== "All Cities" ? "opacity-50" : ""}`}
                >
                  {label} ({count})
                </button>
              );
            })}
          </div>
        )}

        {selectedCity !== "All Cities" && areaOptions.length > 0 && (
          <div className="mt-3 rounded-2xl bg-slate-50 p-3 ring-1 ring-slate-100">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div>
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-amber-600">
                  Area / Locality
                </p>
                <p className="mt-1 text-xs font-bold text-slate-500">
                  {selectedArea === "All Areas" ? `All areas in ${selectedCity}` : selectedArea}
                </p>
              </div>

              <button
                type="button"
                onClick={() => setIsAreaSelectorOpen((current) => !current)}
                className="rounded-full bg-amber-300 px-3 py-2 text-xs font-black text-slate-950 transition active:scale-95"
              >
                {isAreaSelectorOpen ? "Hide Areas" : "Choose Area"}
              </button>
            </div>

            {isAreaSelectorOpen && (
              <div className="mt-3 flex max-h-36 flex-wrap gap-2 overflow-y-auto pr-1">
                {areaOptions.map((area) => {
                  const active = selectedArea === area;
                  const count = areaListingCount(area);

                  return (
                    <button
                      key={area}
                      type="button"
                      onClick={() => {
                        trackShellEvent({
                          event_type: "area_selected",
                          journey: "browse_journey",
                          stage: "area_filter_selected",
                          metadata: {
                            selectedCity,
                            selectedArea: area,
                            listingCount: areaListingCount(area),
                          },
                        });

                        setSelectedArea(area);
                        setIsAreaSelectorOpen(false);
                      }}
                      className={`rounded-full px-3 py-2 text-[11px] font-black transition active:scale-95 ${
                        active
                          ? "bg-amber-300 text-slate-950"
                          : "bg-slate-100 text-slate-700 hover:bg-slate-200"
                      } ${count === 0 && area !== "All Areas" ? "opacity-50" : ""}`}
                    >
                      {area} ({count})
                    </button>
                  );
                })}
              </div>
            )}
          </div>
        )}
      </div>
    );
  }
  function renderBrowseBasicView(surface: "chatbot" | "regular" = "chatbot") {
    return (
      <div
        className={`${
          surface === "regular"
            ? "min-h-screen bg-slate-100 pb-12 pt-4"
            : "h-full min-h-0 overflow-y-auto overscroll-contain bg-slate-900 pb-4"
        }`}
      >
        <div className={`${surface === "regular" ? "grid gap-12 px-0 pb-12" : "grid gap-5 pb-4"}`}>{renderCitySelector(surface)}
          {visibleProperties.slice(0, 12).map((property, index) => {
            const propertyId = String(property.id);
            const numericSeed = Number.parseInt(propertyId.replace(/\D/g, ""), 10) || index + 1;
            const isDemoListing = propertyId.startsWith("demo-");
            const isExpanded = expandedBasicPropertyId === propertyId;
            const isLiked = likedBasicPropertyIds.includes(propertyId);

            const mediaItems = [
              safeText(property.image),
              "/property2.jpg",
              "/property3.jpg",
              "/property4.jpg",
              "/property5.jpg",
            ]
              .filter(Boolean)
              .map((item) => normalizeImageSrc(item));

            const totalMedia = mediaItems.length || 1;
            const activeMediaIndex =
              (((basicMediaIndexes[propertyId] || 0) % totalMedia) + totalMedia) % totalMedia;
            const activeMedia = mediaItems[activeMediaIndex] || normalizeImageSrc(property.image);

            const moveBasicMedia = (direction: number) => {
              setBasicMediaIndexes((current) => {
                const currentIndex = current[propertyId] || 0;

                return {
                  ...current,
                  [propertyId]: (currentIndex + direction + totalMedia) % totalMedia,
                };
              });
            };

            const baseLikes = 24 + (numericSeed % 31);
            const baseShares = 5 + (numericSeed % 12);
            const likeCount = baseLikes + (isLiked ? 1 : 0);
            const shareCount = baseShares + (basicShareCounts[propertyId] || 0);

            const bathrooms = safeText((property as Record<string, unknown>).bathrooms) || "2";
            const parking = safeText((property as Record<string, unknown>).parking) || "1";
            const floor = safeText((property as Record<string, unknown>).floor) || "1";

            const toggleBasicLike = () => {
              setLikedBasicPropertyIds((current) =>
                current.includes(propertyId)
                  ? current.filter((id) => id !== propertyId)
                  : [...current, propertyId]
              );
            };

            const handleBasicShare = () => {
              setBasicShareCounts((current) => ({
                ...current,
                [propertyId]: (current[propertyId] || 0) + 1,
              }));

              copyDemoListingLink(property);
            };

            const dimensionItems = [
              {
                icon: "bed",
                label: "Bedrooms",
                value: safeText(property.bedrooms) || "-",
              },
              {
                icon: "bath",
                label: "Bathrooms",
                value: bathrooms,
              },
              {
                icon: "parking",
                label: "Parking",
                value: parking,
              },
              {
                icon: "floor",
                label: "Floor",
                value: floor,
              },
            ];

            const detailRows = [
              ["Title", safeText(property.title) || "Property listing"],
              ["Price", safeText(property.price) || "On request"],
              ["Type", safeText(property.type) || "Property"],
              ["Bedrooms", safeText(property.bedrooms) || "-"],
              ["Bathrooms", bathrooms],
              ["Parking", parking],
              ["Floor", floor],
              ["Area", safeText(property.area) || "Area pending"],
              ["Location", safeText(property.location) || safeText(property.city) || "Location pending"],
              ["Status", safeText(property.status) || "Verification pending"],
              [
                "Description",
                safeText(property.description) ||
                  "Basic View keeps discovery simple. Expand details when the user wants the full listing information.",
              ],
            ];

            return (
              <article
                key={propertyId}
                className={`${
                  surface === "regular"
                    ? "min-h-[calc(100svh-5.25rem)] bg-transparent text-slate-950"
                    : "min-h-full overflow-hidden rounded-[1.35rem] bg-slate-950 text-white ring-1 ring-white/10"
                }`}
              >
                <div
                  className={`relative h-[70svh] min-h-[25rem] overflow-hidden bg-slate-900 ${
                    surface === "regular" ? "rounded-t-[1.65rem] shadow-xl" : "rounded-t-[1.35rem]"
                  }`}
                >
                  <img
                    src={activeMedia}
                    alt={safeText(property.title) || "Property"}
                    className="h-full w-full object-cover"
                    onDoubleClick={toggleBasicLike}
                  />

                  <div className="absolute inset-0 bg-gradient-to-b from-slate-950/35 via-transparent to-slate-950/85" />

                  <button
                    type="button"
                    onClick={(event) => {
                      event.stopPropagation();
                      moveBasicMedia(-1);
                    }}
                    className="absolute left-2 top-1/2 z-30 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/35 text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/55 active:scale-95"
                    aria-label="Previous property image"
                  >
                    <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="2.6" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                      <path d="M15.5 4.5 8 12l7.5 7.5" />
                    </svg>
                  </button>

                  <button
                    type="button"
                    onClick={(event) => {
                      event.stopPropagation();
                      moveBasicMedia(1);
                    }}
                    className="absolute right-2 top-1/2 z-30 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/35 text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/55 active:scale-95"
                    aria-label="Next property image"
                  >
                    <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="2.6" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                      <path d="M8.5 4.5 16 12l-7.5 7.5" />
                    </svg>
                  </button>

                  <div className="absolute left-2 top-2 z-20 flex items-center gap-1">
                    <span
                      className="grid h-6 w-6 place-items-center rounded-full bg-emerald-400 text-slate-950 shadow-md"
                      title="Verified"
                      aria-label="Verified"
                    >
                      <svg viewBox="0 0 24 24" className="h-3.5 w-3.5" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                        <path d="M5 12.5 9.5 17 19 7" />
                      </svg>
                    </span>

                    {isDemoListing && (
                      <span className="rounded-full bg-white/85 px-2 py-1 text-[10px] font-black uppercase tracking-[0.12em] text-slate-950 shadow-md">
                        Demo
                      </span>
                    )}
                  </div>

                  <div className="absolute right-0 top-0 z-20 text-right">
                    <div className="inline-grid justify-items-end rounded-bl-2xl bg-blue-700/50 px-3 py-2 shadow-[0_2px_10px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
                      <p className="max-w-[8rem] truncate text-sm font-black leading-none text-yellow-300 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                        {safeText(property.price) || "On request"}
                      </p>
                      <p className="mt-1 text-xs font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                        {safeText(property.bedrooms) || "-"} BHK
                      </p>
                    </div>
                  </div>

                  <div className="absolute bottom-0 left-0 z-20 max-w-[54%] rounded-tr-2xl bg-slate-950/55 px-3 py-2 shadow-[0_2px_10px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
                    <p className="line-clamp-1 text-xs font-black leading-none text-white/85 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                      {safeText(property.area) || "Area pending"}
                    </p>
                    <p className="mt-1 line-clamp-1 text-lg font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                      {safeText(property.location) || safeText(property.city) || "Location pending"}
                    </p>
                  </div>

                  <div className="absolute bottom-2 right-1 z-20 grid grid-cols-2 gap-1">
                    {dimensionItems.map((item) => (
                      <div
                        key={item.label}
                        className="relative grid h-8 w-8 place-items-center rounded-xl bg-slate-950/60 text-[10px] font-black text-white shadow-xl ring-1 ring-white/15 backdrop-blur"
                        title={item.label}
                      >
                        {item.icon === "bed" ? (
                          <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                            <path d="M4 11V6" />
                            <path d="M20 11V8a2 2 0 0 0-2-2h-7v5" />
                            <path d="M4 11h16v7" />
                            <path d="M4 18v-3" />
                            <path d="M8 11V8h3" />
                          </svg>
                        ) : item.icon === "bath" ? (
                          <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                            <path d="M5 11h14v3a5 5 0 0 1-5 5H10a5 5 0 0 1-5-5v-3Z" />
                            <path d="M8 11V6a3 3 0 0 1 6 0" />
                            <path d="M4 21h16" />
                          </svg>
                        ) : item.icon === "parking" ? (
                          <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                            <path d="M7 20V4h7a4 4 0 0 1 0 8H7" />
                            <path d="M7 12h7" />
                          </svg>
                        ) : (
                          <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                            <path d="M4 20h16" />
                            <path d="M6 16h12" />
                            <path d="M8 12h8" />
                            <path d="M10 8h4" />
                          </svg>
                        )}

                        <span className="absolute -right-1 -top-1 grid h-4 min-w-4 place-items-center rounded-full bg-emerald-400 px-1 text-[9px] font-black text-slate-950 ring-2 ring-slate-950">
                          {item.value}
                        </span>
                      </div>
                    ))}
                  </div>
                </div>

                <div
                  className={`${
                    surface === "regular"
                      ? "basic-view-slab rounded-b-[1.65rem] bg-white px-3 py-3 text-slate-950 shadow-xl"
                      : "basic-view-slab rounded-b-[1.35rem] bg-slate-950 px-3 py-3 text-white"
                  }`}
                >
                  <div className="flex flex-nowrap items-center gap-3">
                    {[
                      {
                        label: "Like",
                        count: likeCount,
                        onClick: toggleBasicLike,
                        active: isLiked,
                        icon: (
                          <svg viewBox="0 0 24 24" className="h-5 w-5" fill={isLiked ? "currentColor" : "none"} stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                            <path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.6l-1-1a5.5 5.5 0 0 0-7.8 7.8l1 1L12 21l7.8-7.6 1-1a5.5 5.5 0 0 0 0-7.8Z" />
                          </svg>
                        ),
                      },
                      {
                        label: "Share",
                        count: shareCount,
                        onClick: handleBasicShare,
                        active: false,
                        icon: (
                          <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                            <path d="M22 2 11 13" />
                            <path d="M22 2 15 22l-4-9-9-4 20-7Z" />
                          </svg>
                        ),
                      },
                      {
                        label: "Save",
                        count: null,
                        onClick: undefined,
                        active: false,
                        icon: (
                          <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                            <path d="M6 3h12a1 1 0 0 1 1 1v17l-7-4-7 4V4a1 1 0 0 1 1-1Z" />
                          </svg>
                        ),
                      },
                    ].map((item) => (
                      <button
                        key={item.label}
                        type="button"
                        onClick={item.onClick}
                        className={`flex shrink-0 items-center gap-1.5 bg-transparent p-0 text-[11px] font-black shadow-none ring-0 transition active:scale-95 ${
                          item.active ? "text-red-400" : surface === "regular" ? "text-slate-950" : "text-white"
                        }`}
                        title={item.label}
                        aria-label={item.label}
                      >
                        {item.icon}
                        {item.count !== null && (
                          <span className="tabular-nums">{item.count}</span>
                        )}
                      </button>
                    ))}

                    <div className="min-w-3 flex-1" />

                    <button
                      type="button"
                      onClick={(event) => {
                        event.stopPropagation();
                        setExpandedBasicPropertyId((current) =>
                          current === propertyId ? null : propertyId
                        );
                      }}
                      className={`flex shrink-0 items-center gap-1.5 bg-transparent p-0 text-[11px] font-black uppercase tracking-[0.12em] shadow-none ring-0 transition active:scale-95 ${
                        surface === "regular" ? "text-slate-950" : "text-white"
                      }`}
                      title="Toggle details"
                      aria-label="Toggle details"
                    >
                      Details
                      <span className="text-base leading-none">{isExpanded ? "-" : "+"}</span>
                    </button>
                  </div>

                  <h3
                    className={`mt-2 line-clamp-1 text-sm font-black leading-tight ${
                      surface === "regular" ? "text-slate-950" : "text-white"
                    }`}
                  >
                    {safeText(property.title) || "Property listing"}
                  </h3>

                  {isExpanded && (
                    <div
                      className={`mt-3 overflow-hidden border-t ${
                        surface === "regular" ? "border-slate-200" : "border-white/10"
                      }`}
                    >
                      {detailRows.map(([label, value], rowIndex) => (
                        <div
                          key={label}
                          className={`grid grid-cols-[7rem_1fr] gap-3 px-0 py-2 text-sm ${
                            surface === "regular"
                              ? rowIndex % 2 === 0
                                ? "bg-white"
                                : "bg-slate-50/70"
                              : rowIndex % 2 === 0
                                ? "bg-white/5"
                                : "bg-white/[0.025]"
                          }`}
                        >
                          <p
                            className={`pl-1 text-[10px] font-black uppercase tracking-[0.14em] ${
                              surface === "regular" ? "text-slate-400" : "text-white/40"
                            }`}
                          >
                            {label}
                          </p>
                          <p
                            className={`pr-1 font-bold leading-6 ${
                              surface === "regular" ? "text-slate-700" : "text-white/80"
                            }`}
                          >
                            {value}
                          </p>
                        </div>
                      ))}
                    </div>
                  )}
                </div>
              </article>
            );
          })}
        </div>
      </div>
    );
  }

  function renderBrowseMode() {
    if (viewMode === "basic") return renderBrowseBasicView("chatbot");

    return (
      <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-3">
        <div className="shrink-0 rounded-xl bg-white/8 p-2 text-white ring-1 ring-white/10">
          <div className="flex items-center justify-between gap-2">
            <div className="flex shrink-0 gap-1.5">
              
              <button
                type="button"
                onClick={() => setActiveMode("listing")}
                className="rounded-full bg-emerald-300 px-3 py-2 text-xs font-black text-slate-950 transition active:scale-95"
              >
                Post
              </button>

              {demoListings.length > 0 && (
                <button
                  type="button"
                  onClick={() => {
                    setDemoListings([]);
                    setDemoListingSuccess("");
                  }}
                  className="rounded-full bg-white/10 px-3 py-2 text-xs font-black text-white transition hover:bg-white/15 active:scale-95"
                >
                  Clear demo
                </button>
              )}
            
            </div>

            <div className="min-w-0 flex-1">
              {renderCitySelector("chatbot")}
            </div>
          </div>
        </div>

        <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
          <div className="mb-2">
            {renderCitySelector("chatbot")}
          </div>
          {demoListings.length > 0 && (
            <div className="mb-2 rounded-[1.1rem] bg-emerald-300 px-3 py-2 text-slate-950">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-700">
                Demo listings active
              </p>
              <p className="mt-0.5 text-xs font-black">
                {centralListings.length + demoListings.length} shared/demo listing{centralListings.length + demoListings.length === 1 ? "" : "s"} visible in this feed.
              </p>
            </div>
          )}

          <div className="navaxi-mobile-edge-photo-grid grid grid-cols-3 gap-[2px] sm:gap-[6px] lg:grid-cols-5 lg:gap-2">
            {visibleProperties.slice(0, 20).map((property) => {
              const isDemoListing = String(property.id).startsWith("demo-");

              return (
                <button
                  key={String(property.id)}
                  type="button"
                  onClick={() => openProperty(property)}
                  className="group relative aspect-square overflow-hidden bg-slate-200 focus:outline-none"
                  title={safeText(property.title) || "Property"}
                >
                  <img
                    src={normalizeImageSrc(property.image)}
                    alt={safeText(property.title) || "Property image"}
                    className="h-full w-full object-cover transition duration-300 group-hover:scale-105 group-focus:scale-105 group-active:scale-105"
                  />

                                    <div className="absolute bottom-0 left-0 z-20 max-w-[82%] rounded-tr-xl bg-slate-950/55 px-1.5 py-1 text-left shadow-[0_2px_8px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
                    <p className="line-clamp-1 text-left text-[9px] font-black leading-none text-white/85 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                      {safeText(property.area) || "Area pending"}
                    </p>
                    <p className="mt-0.5 line-clamp-1 text-[10px] font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                      {safeText(property.location) || safeText(property.city) || "Location pending"}
                    </p>
                  </div>

                  <div className="absolute left-1.5 top-1.5 flex items-center gap-1">
                    <span
                      className="grid h-4 w-4 place-items-center rounded-full bg-emerald-400 text-[9px] font-black text-slate-950 shadow-md"
                      title="Verified / verification-ready"
                    >
                      âœ“
                    </span>

                    {isDemoListing && (
                      <span className="grid h-4 w-4 place-items-center rounded-full bg-white/85 text-[8px] font-black text-slate-950 shadow-md">
                        D
                      </span>
                    )}
                  </div>

                                    <div className="absolute right-0 top-0 z-20 text-right">
                    <div className="inline-grid justify-items-end rounded-bl-xl bg-blue-700/50 px-1.5 py-1 shadow-[0_2px_8px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
                      <p className="max-w-[5.75rem] truncate text-[10px] font-black leading-none text-yellow-300 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                        {safeText(property.price) || "On request"}
                      </p>
                      <p className="mt-1 text-[10px] font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                        {safeText(property.bedrooms) || "-"} BHK
                      </p>
                    </div>
                  </div>
                </button>
              );
            })}
          </div>
        </div>
      </div>
    );
  }

  function renderListingMode() {
    const demoImageOptions = [
      ["/property1.jpg", "Home"],
      ["/property2.jpg", "Flat"],
      ["/property3.jpg", "Room"],
      ["/property4.jpg", "Villa"],
      ["/property5.jpg", "Commercial"],
    ];

    const listingJourney = [
      ["1", "Basic identity", "Title, city, location, and listing type."],
      ["2", "Price and essentials", "Price, bedrooms, area, and current status."],
      ["3", "Media", "Choose a demo image now. Real upload/storage comes later."],
      ["4", "Verification", "Demo listing can be visible, but real listings need human verification."],
      ["5", "Publish", "Listing enters feed, opens detail, and can be shared."],
    ];

    return (
      <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-3">
        <div className="shrink-0 rounded-[1.35rem] bg-emerald-300 p-3 text-slate-950">
          <p className="text-[10px] font-black uppercase tracking-[0.22em]">
            Demo listing journey
          </p>
          <h2 className="mt-1 text-lg font-black">
            Post â†’ Feed â†’ Detail â†’ Share
          </h2>
          <p className="mt-1 text-xs font-bold text-slate-700">
            This is the core birthday-demo flow. It stores locally and creates a shareable demo link.
          </p>
        </div>

        <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
          <div className="mb-2">
            {renderCitySelector("chatbot")}
          </div>
          {demoListingSuccess && (
            <div className="mb-3 rounded-[1.25rem] bg-emerald-300 p-3 text-slate-950">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-700">
                Posted
              </p>
              <p className="mt-1 text-sm font-black">{demoListingSuccess}</p>
              <p className="mt-1 text-xs font-bold text-slate-700">
                Open Browse to see it in the feed, or stay on Detail to copy the share link.
              </p>
            </div>
          )}

          <div className="mb-3 grid gap-2">
            {listingJourney.map(([num, title, body]) => (
              <div key={title} className="grid grid-cols-[2.25rem_1fr] gap-2 rounded-[1.2rem] bg-white/8 p-3 ring-1 ring-white/10">
                <div className="grid h-8 w-8 place-items-center rounded-xl bg-white text-xs font-black text-slate-950">
                  {num}
                </div>
                <div>
                  <h3 className="text-sm font-black text-white">{title}</h3>
                  <p className="mt-1 text-xs font-semibold leading-5 text-white/55">{body}</p>
                </div>
              </div>
            ))}
          </div>

          <form onSubmit={handleDemoListingSubmit} className="grid gap-2 rounded-[1.35rem] bg-white/8 p-3 ring-1 ring-white/10">
            <div className="grid gap-2">
              <input
                name="title"
                required
                placeholder="Property title e.g. 2BHK near main road"
                className="rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none"
              />
              <input
                name="location"
                required
                placeholder="Location / city / landmark"
                className="rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none"
              />
            </div>

            <div className="grid grid-cols-2 gap-2">
              <input
                name="price"
                placeholder="Price e.g. â‚¹28,000/month"
                className="rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none"
              />
              <select
                name="type"
                className="rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none"
                defaultValue="Flat"
              >
                <option>Flat</option>
                <option>House</option>
                <option>Land / Plot</option>
                <option>Commercial</option>
                <option>PG / Hostel</option>
                <option>Hotel / B&B</option>
              </select>
            </div>

            <div className="grid grid-cols-2 gap-2">
              <input
                name="bedrooms"
                placeholder="Bedrooms"
                className="rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none"
              />
              <input
                name="area"
                placeholder="Area e.g. 1200 sq.ft"
                className="rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none"
              />
            </div>

            <select
              name="status"
              className="rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none"
              defaultValue="Needs Human Verification"
            >
              <option>Needs Human Verification</option>
              <option>Demo Visible</option>
              <option>Owner Review Pending</option>
              <option>Media Incomplete</option>
            </select>

            <div className="rounded-[1.25rem] bg-white/8 p-3 ring-1 ring-white/10">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-white/35">
                Cover image
              </p>
              <div className="mt-2 grid grid-cols-5 gap-2">
                {demoImageOptions.map(([src, label]) => (
                  <label key={src} className="cursor-pointer overflow-hidden rounded-2xl bg-white/8 ring-1 ring-white/10">
                    <input
                      type="radio"
                      name="image"
                      value={src}
                      defaultChecked={src === "/property1.jpg"}
                      className="sr-only peer"
                    />
                    <img src={src} alt={label} className="h-14 w-full object-cover opacity-75 peer-checked:opacity-100" />
                    <div className="px-1 py-1 text-center text-[9px] font-black text-white/60 peer-checked:text-emerald-300">
                      {label}
                    </div>
                  </label>
                ))}
              </div>
            </div>

            <textarea
              name="description"
              placeholder="Short description / notes / owner context"
              rows={3}
              className="resize-none rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none"
            />

            <div className="rounded-[1.25rem] bg-amber-300/15 p-3 ring-1 ring-amber-200/20">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-amber-200">
                Demo note
              </p>
              <p className="mt-1 text-xs font-semibold leading-5 text-white/65">
                Real Navaxi listings will require stronger media standards, legal checks, and human verification before public approval.
              </p>
            </div>

            <button type="submit" className="rounded-full bg-emerald-400 px-5 py-3 text-sm font-black text-slate-950 shadow-lg transition active:scale-95">
              Post demo listing
            </button>
          </form>

          <div className="mt-3 grid gap-2">
            {["Property", "Hotel", "B&B", "PG / Hostel", "Service", "Commercial"].map((item) => (
              <div key={item} className="rounded-[1.25rem] bg-white/8 p-3 ring-1 ring-white/10">
                <h3 className="text-sm font-black text-white">{item}</h3>
                <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
                  Future intake: fields, media rules, AI checks, human verification, approval.
                </p>
              </div>
            ))}
          </div>
        </div>
      </div>
    );
  }

  function renderPropertyDetailExperience(surface: "dark" | "light") {
    if (!selectedProperty) {
      return (
        <div className="grid h-full min-h-[22rem] place-items-center bg-slate-950 p-6 text-center text-white">
          <div>
            <h2 className="text-xl font-black">No property selected</h2>
            <p className="mt-2 text-sm font-semibold text-white/55">
              Open Browse and select a property first.
            </p>
          </div>
        </div>
      );
    }

    const dark = surface === "dark";
    const mediaItems = [
      safeText(selectedProperty.image),
      "/property2.jpg",
      "/property3.jpg",
      "/property4.jpg",
      "/property5.jpg",
    ]
      .filter(Boolean)
      .map((item) => normalizeImageSrc(item));

    const activeMedia =
      mediaItems[((propertyMediaIndex % mediaItems.length) + mediaItems.length) % mediaItems.length] ||
      normalizeImageSrc(selectedProperty.image);

    const dimensionItems = [
      {
        icon: "bed",
        label: "Bedrooms",
        value: safeText(selectedProperty.bedrooms) || "-",
      },
      {
        icon: "bath",
        label: "Bathrooms",
        value: safeText((selectedProperty as Record<string, unknown>).bathrooms) || "2",
      },
      {
        icon: "parking",
        label: "Parking",
        value: safeText((selectedProperty as Record<string, unknown>).parking) || "1",
      },
      {
        icon: "floor",
        label: "Floor",
        value: safeText((selectedProperty as Record<string, unknown>).floor) || "1",
      },
    ];

    const moveMedia = (direction: number) => {
      setPropertyMediaIndex((current) => {
        const total = mediaItems.length || 1;
        return (current + direction + total) % total;
      });
    };

    return (
      <div className={`${dark ? "h-full min-h-0 overflow-y-auto overscroll-contain bg-slate-950 text-white" : "bg-[#f8fafc] text-slate-950"}`}>
        <section
          className="relative h-[56svh] min-h-[22rem] overflow-hidden bg-slate-950"
          onDoubleClick={() => setPropertyDetailLiked(true)}
        >
          <img
            src={activeMedia}
            alt={safeText(selectedProperty.title) || "Property detail"}
            className="h-full w-full object-cover"
          />

          <div className="absolute inset-0 bg-gradient-to-b from-slate-950/45 via-transparent to-slate-950/80" />

          <button
            type="button"
            onClick={() => moveMedia(-1)}
            className="absolute left-2 top-[44%] z-30 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-xl font-black text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/70 active:scale-95"
            aria-label="Previous media"
          >
                        <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="2.6" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
              <path d="M15.5 4.5 8 12l7.5 7.5" />
            </svg>
          </button>

          <button
            type="button"
            onClick={() => moveMedia(1)}
            className="absolute right-2 top-[44%] z-30 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-xl font-black text-white shadow-xl ring-1 ring-white/20 backdrop-blur transition hover:bg-slate-950/70 active:scale-95"
            aria-label="Next media"
          >
                        <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="2.6" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
              <path d="M8.5 4.5 16 12l-7.5 7.5" />
            </svg>
          </button>

          <div className="absolute left-2 top-2 z-20 flex flex-wrap items-center gap-1">
                        <span
              className="grid h-6 w-6 place-items-center rounded-full bg-emerald-400 text-slate-950 shadow-md"
              title="Verified"
              aria-label="Verified"
            >
              <svg viewBox="0 0 24 24" className="h-3.5 w-3.5" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                <path d="M5 12.5 9.5 17 19 7" />
              </svg>
            </span>

            {String(selectedProperty.id).startsWith("demo-") && (
              <span className="rounded-full bg-white/85 px-2 py-1 text-[10px] font-black uppercase tracking-[0.12em] text-slate-950 shadow-md">
                Demo
              </span>
            )}
          </div>

          <div className="absolute right-0 top-0 z-20 text-right">
            <div className="inline-grid justify-items-end rounded-bl-2xl bg-blue-700/50 px-3 py-2 shadow-[0_2px_10px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
              <p className="max-w-[8rem] truncate text-sm font-black leading-none text-yellow-300 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                {safeText(selectedProperty.price) || "On request"}
              </p>
              <p className="mt-1 text-xs font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                {safeText(selectedProperty.bedrooms) || "-"} BHK
              </p>
            </div>
          </div>

          <div className="absolute bottom-0 left-0 z-20 max-w-[54%] rounded-tr-2xl bg-slate-950/55 px-3 py-2 shadow-[0_2px_10px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
            <p className="line-clamp-1 text-lg font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
              {safeText(selectedProperty.title) || "Selected property"}
            </p>
            <p className="mt-1 line-clamp-1 text-xs font-black leading-none text-white/85 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
              {safeText(selectedProperty.area) || "Area pending"} {safeText(selectedProperty.location) || safeText(selectedProperty.city) || "Location pending"}
            </p>
          </div>

          <div className="absolute bottom-2 right-1 z-20 grid grid-cols-2 gap-1">
            {dimensionItems.map((item) => (
              <div
                key={item.label}
                className="relative grid h-8 w-8 place-items-center rounded-xl bg-slate-950/60 text-[10px] font-black text-white shadow-xl ring-1 ring-white/15 backdrop-blur"
                title={item.label}
              >
                {item.icon === "bed" ? (
                  <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                    <path d="M4 11V6" />
                    <path d="M20 11V8a2 2 0 0 0-2-2h-7v5" />
                    <path d="M4 11h16v7" />
                    <path d="M4 18v-3" />
                    <path d="M8 11V8h3" />
                  </svg>
                ) : item.icon === "bath" ? (
                  <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                    <path d="M5 11h14v3a5 5 0 0 1-5 5H10a5 5 0 0 1-5-5v-3Z" />
                    <path d="M8 11V6a3 3 0 0 1 6 0" />
                    <path d="M4 21h16" />
                  </svg>
                ) : item.icon === "parking" ? (
                  <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                    <path d="M7 20V4h7a4 4 0 0 1 0 8H7" />
                    <path d="M7 12h7" />
                  </svg>
                ) : (
                  <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                    <path d="M4 20h16" />
                    <path d="M6 16h12" />
                    <path d="M8 12h8" />
                    <path d="M10 8h4" />
                  </svg>
                )}
                <span className="absolute -right-1 -top-1 grid h-4 min-w-4 place-items-center rounded-full bg-emerald-400 px-1 text-[9px] font-black text-slate-950 ring-2 ring-slate-950">
                  {item.value}
                </span>
              </div>
            ))}
          </div>
        </section>

        <section className={`${dark ? "px-3 pb-5 pt-3" : "px-3 pb-8 pt-3 md:px-4"}`}>
          <div className="flex flex-nowrap items-center gap-2 overflow-x-auto">
                        {[
              {
                label: "Like",
                onClick: () => setPropertyDetailLiked((current) => !current),
                icon: (
                  <svg viewBox="0 0 24 24" className="h-5 w-5" fill={propertyDetailLiked ? "currentColor" : "none"} stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                    <path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.6l-1-1a5.5 5.5 0 0 0-7.8 7.8l1 1L12 21l7.8-7.6 1-1a5.5 5.5 0 0 0 0-7.8Z" />
                  </svg>
                ),
              },
              {
                label: "Share",
                onClick: () => copyDemoListingLink(selectedProperty),
                icon: (
                  <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                    <path d="M22 2 11 13" />
                    <path d="M22 2 15 22l-4-9-9-4 20-7Z" />
                  </svg>
                ),
              },
              {
                label: "Save",
                onClick: undefined,
                icon: (
                  <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                    <path d="M6 3h12a1 1 0 0 1 1 1v17l-7-4-7 4V4a1 1 0 0 1 1-1Z" />
                  </svg>
                ),
              },
            ].map((item) => (
              <button
                key={item.label}
                type="button"
                onClick={item.onClick}
                className={`${dark ? "bg-white/8 text-white ring-white/10 hover:bg-white/12" : "bg-white text-slate-950 ring-slate-200 hover:bg-slate-50"} grid h-9 w-9 shrink-0 place-items-center rounded-full shadow-sm ring-1 transition active:scale-95 ${item.label === "Like" && propertyDetailLiked ? "text-red-400" : ""}`}
                title={item.label}
                aria-label={item.label}
              >
                {item.icon}
              </button>
            ))}

            <div className="min-w-3 flex-1" />

            <button type="button" className={`${dark ? "bg-white/8 text-white ring-white/10 hover:bg-white/12" : "bg-white text-slate-950 ring-slate-200 hover:bg-slate-50"} shrink-0 rounded-full px-4 py-2.5 text-xs font-black shadow-sm ring-1 transition active:scale-95`}>
              Use AI
            </button>
            <button type="button" className="shrink-0 rounded-full bg-emerald-400 px-4 py-2.5 text-xs font-black text-slate-950 shadow-sm">
              Contact Owner
            </button>
          </div>

          <div className={`${dark ? "bg-white/6 ring-white/10" : "bg-white ring-slate-200"} mt-4 rounded-[1.5rem] p-4 ring-1`}>
            <p className={`${dark ? "text-emerald-300" : "text-emerald-600"} text-[11px] font-black uppercase tracking-[0.22em]`}>
              Description
            </p>
            <p className={`${dark ? "text-white/70" : "text-slate-600"} mt-3 text-sm font-semibold leading-6`}>
              {safeText(selectedProperty.description) ||
                "This property detail page is designed to become an immersive proof-and-action page: media first, key facts on the image, social actions below, then description and next steps."}
            </p>
          </div>

          <div className={`${dark ? "bg-white/6 ring-white/10" : "bg-white ring-slate-200"} mt-4 rounded-[1.5rem] p-4 ring-1`}>
            <p className={`${dark ? "text-emerald-300" : "text-emerald-600"} text-[11px] font-black uppercase tracking-[0.22em]`}>
              Details
            </p>

            <div className="mt-3 overflow-hidden rounded-[1.1rem] ring-1 ring-slate-200/20">
              {[
                ["Title", safeText(selectedProperty.title) || "Selected property"],
                ["Location", safeText(selectedProperty.location) || safeText(selectedProperty.city) || "Location pending"],
                ["Price", safeText(selectedProperty.price) || "On request"],
                ["Type", safeText(selectedProperty.type) || "Property"],
                ["Bedrooms", safeText(selectedProperty.bedrooms) || "-"],
                ["Bathrooms", safeText((selectedProperty as Record<string, unknown>).bathrooms) || "2"],
                ["Parking", safeText((selectedProperty as Record<string, unknown>).parking) || "1"],
                ["Area", safeText(selectedProperty.area) || "Area pending"],
                ["Status", safeText(selectedProperty.status) || "Verification pending"],
              ].map(([label, value], index) => (
                <div
                  key={label}
                  className={`${dark ? index % 2 === 0 ? "bg-white/5" : "bg-white/[0.025]" : index % 2 === 0 ? "bg-slate-50" : "bg-white"} grid grid-cols-[8rem_1fr] gap-3 px-3 py-2 text-sm`}
                >
                  <p className={`${dark ? "text-white/40" : "text-slate-400"} font-black uppercase tracking-[0.14em] text-[10px]`}>
                    {label}
                  </p>
                  <p className={`${dark ? "text-white/80" : "text-slate-700"} font-bold`}>
                    {value}
                  </p>
                </div>
              ))}
            </div>
          </div>

          <div className={`${dark ? "bg-white/6 ring-white/10" : "bg-white ring-slate-200"} mt-4 rounded-[1.25rem] px-4 py-3 ring-1`}>
            <div className="flex flex-wrap items-center justify-between gap-3">
              <div>
                <p className={`${dark ? "text-emerald-300" : "text-emerald-600"} text-[10px] font-black uppercase tracking-[0.2em]`}>
                  View in Map
                </p>
                <p className={`${dark ? "text-white/60" : "text-slate-500"} mt-1 text-xs font-semibold`}>
                  Location preview and future 3D/map intelligence.
                </p>
              </div>
              <button type="button" className={`${dark ? "bg-white/8 text-white ring-white/10 hover:bg-white/12" : "bg-slate-950 text-white ring-slate-950 hover:bg-slate-800"} shrink-0 rounded-full px-4 py-2.5 text-xs font-black shadow-sm ring-1 transition active:scale-95`}>
                Open Map
              </button>
            </div>
          </div>
          <div className={`${dark ? "bg-white/6 ring-white/10" : "bg-white ring-slate-200"} mt-4 rounded-[1.5rem] p-4 ring-1`}>
            <p className={`${dark ? "text-emerald-300" : "text-emerald-600"} text-[11px] font-black uppercase tracking-[0.22em]`}>
              AI Property Intelligence
            </p>
            <h3 className={`${dark ? "text-white" : "text-slate-950"} mt-2 text-xl font-black`}>
              Reserved intelligence section
            </h3>
            <p className={`${dark ? "text-white/60" : "text-slate-600"} mt-2 text-sm font-semibold leading-6`}>
              Future data can include verification notes, pricing context, legal awareness, missing information,
              location risk signals, media quality checks, and Navaxi recommendations.
            </p>
          </div>

          <div className={`${dark ? "bg-red-400/10 ring-red-300/20" : "bg-red-50 ring-red-200"} mt-4 rounded-[1.5rem] p-4 ring-1`}>
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-red-500">
              Report Listing
            </p>
            <p className={`${dark ? "text-white/65" : "text-slate-600"} mt-2 text-sm font-semibold leading-6`}>
              Report this listing if the information looks misleading, unsafe, duplicated, suspicious, or legally unclear.
            </p>
            <button type="button" className="mt-3 rounded-full bg-red-500 px-4 py-2.5 text-xs font-black text-white shadow-sm transition active:scale-95">
              Report Listing
            </button>
          </div>
        </section>
      </div>
    );
  }
  function renderDetailMode() {
    return renderPropertyDetailExperience("dark");
  }

  function renderRegularDetailMode() {
    return renderPropertyDetailExperience("light");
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
          <div className="mb-2">
            {renderCitySelector("chatbot")}
          </div>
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
          <div className="mb-2">
            {renderCitySelector("chatbot")}
          </div>
          <div className="grid gap-2">
            {combinedProperties.slice(0, 3).map((property) => (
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

  function renderUtilityShellMode() {
    const config = pageVersionConfig[activeMode];

    const intentLabels: Record<string, string> = {
      buyFind: "Find / Buy / Rent",
      sellList: "List / Sell",
      getDone: "Get Work Done",
      offerWork: "Offer Work / Services",
      consultant: "Consultant",
      operate: "Manage Business",
    };

    const activeIntentLabels = selectedIntents.map((intentId) => intentLabels[intentId] || intentId);

    if (activeMode === "maindesk") {
      const faqItems = [
        "How do I verify a listing?",
        "What details are required before a property goes live?",
        "How do consultant commissions work?",
        "How do I report a suspicious listing?",
        "What should I do if owner details are incomplete?",
      ];

      const legalItems = [
        "Listing policy",
        "Verification policy",
        "Consultant conduct",
        "Privacy and data handling",
        "Real estate legal awareness",
        "Safety and fraud prevention",
      ];

      return (
        <div className="grid gap-4">
          <div className="rounded-[1.7rem] bg-slate-950 p-5 text-white shadow-xl">
            <div className={`${isCanvasImmersive ? "hidden" : "flex flex-wrap items-start justify-between gap-4"}`}>
              <div>
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-300">
                  Contact Maindesk
                </p>
                <h2 className="mt-2 text-3xl font-black">Central support for Navaxi work</h2>
                <p className="mt-2 max-w-2xl text-sm font-semibold leading-6 text-white/60">
                  Consultants, owners, contractors, vendors, and staff can raise tickets,
                  request calls, access FAQs, check policy/legal information, and escalate issues.
                </p>
              </div>

              <div className="rounded-[1.2rem] bg-emerald-300 px-4 py-3 text-slate-950">
                <p className="text-[10px] font-black uppercase tracking-[0.18em] text-slate-700">
                  Maindesk Status
                </p>
                <p className="mt-1 text-lg font-black">Available</p>
                <p className="text-xs font-bold text-slate-700">Requests: Normal load</p>
              </div>
            </div>
          </div>

          <div className="grid gap-4 lg:grid-cols-[1fr_22rem]">
            <form onSubmit={handleMaindeskTicketSubmit} className="grid gap-3 rounded-[1.7rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
              <div>
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                  Create ticket
                </p>
                <h3 className="mt-1 text-2xl font-black text-slate-950">Ask Maindesk for assistance</h3>
              </div>

              <input
                name="title"
                required
                placeholder="Ticket title"
                className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200"
              />

              <div className="grid gap-2 md:grid-cols-2">
                <select name="category" className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200">
                  <option>Listing issue</option>
                  <option>Verification help</option>
                  <option>Client/customer issue</option>
                  <option>Payment or commission question</option>
                  <option>Legal / policy clarification</option>
                  <option>Technical problem</option>
                  <option>Contractor / project support</option>
                  <option>Other</option>
                </select>

                <select name="priority" className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200">
                  <option>Normal</option>
                  <option>Urgent</option>
                  <option>Critical</option>
                </select>
              </div>

              <textarea
                name="body"
                rows={4}
                placeholder="Explain the issue or assistance needed"
                className="resize-none rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200"
              />

              <button type="submit" className="rounded-full bg-slate-950 px-5 py-3 text-sm font-black text-white">
                Submit Ticket
              </button>
            </form>

            <div className="grid gap-3">
              <div className="rounded-[1.7rem] bg-emerald-50 p-5 ring-1 ring-emerald-200">
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-700">
                  Request call
                </p>
                <h3 className="mt-2 text-xl font-black text-slate-950">Call Maindesk directly</h3>
                <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
                  Use this when a consultant or team member needs quick guidance on a live issue.
                </p>
                <button type="button" className="mt-4 rounded-full bg-emerald-400 px-4 py-3 text-sm font-black text-slate-950">
                  Request callback
                </button>
              </div>

              <div className="rounded-[1.7rem] bg-amber-50 p-5 ring-1 ring-amber-200">
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-amber-700">
                  Escalation
                </p>
                <h3 className="mt-2 text-xl font-black text-slate-950">Escalate safety or trust issue</h3>
                <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
                  Suspicious listing, unsafe site visit, client dispute, fraud concern, or document mismatch.
                </p>
              </div>
            </div>
          </div>

          <div className="grid gap-4 lg:grid-cols-2">
            <section className="rounded-[1.7rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
              <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                Consultant tickets
              </p>
              <div className="mt-4 grid gap-3">
                {maindeskTickets.map((ticket) => (
                  <div key={ticket.id} className="rounded-[1.25rem] bg-slate-50 p-4 ring-1 ring-slate-200">
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <h4 className="text-base font-black text-slate-950">{ticket.title}</h4>
                      <span className="rounded-full bg-white px-3 py-1.5 text-[11px] font-black text-slate-700 ring-1 ring-slate-200">
                        {ticket.status}
                      </span>
                    </div>
                    <p className="mt-2 text-xs font-black uppercase tracking-[0.18em] text-slate-400">
                      {ticket.category} Â· {ticket.priority}
                    </p>
                    <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">{ticket.body}</p>
                  </div>
                ))}
              </div>
            </section>

            <section className="grid gap-4">
              <div className="rounded-[1.7rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                  FAQ
                </p>
                <div className="mt-4 grid gap-2">
                  {faqItems.map((item) => (
                    <div key={item} className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold text-slate-700 ring-1 ring-slate-200">
                      {item}
                    </div>
                  ))}
                </div>
              </div>

              <div className="rounded-[1.7rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                  Legal / policy information
                </p>
                <div className="mt-4 grid gap-2">
                  {legalItems.map((item) => (
                    <div key={item} className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold text-slate-700 ring-1 ring-slate-200">
                      {item}
                    </div>
                  ))}
                </div>
                <p className="mt-3 text-xs font-semibold leading-5 text-slate-500">
                  General information only. Not legal advice.
                </p>
              </div>
            </section>
          </div>

          <div className="rounded-[1.7rem] bg-slate-100 p-5 ring-1 ring-slate-200">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-slate-500">
              Maindesk notes
            </p>
            <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
              Future use: support hours, known technical issues, verification delays, policy updates,
              city-specific alerts, and internal admin announcements.
            </p>
          </div>
        </div>
      );
    }
    if (activeMode === "signIn") {
      return (
        <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-3">
          <div className="shrink-0 rounded-[1.35rem] bg-white/8 p-3 ring-1 ring-white/10">
            <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-300">
              Navaxi Access Assistant
            </p>
            <h2 className="mt-1 text-lg font-black text-white">
              One account. Many intentions.
            </h2>
            <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
              I can help prepare the right workspace without forcing the user into one fixed role.
            </p>
          </div>

          <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
          <div className="mb-2">
            {renderCitySelector("chatbot")}
          </div>
            <div className="grid gap-2">
              <button
                type="button"
                onClick={() => {
                  setAccountStep("intent");
                  setIsOpen(false);
                }}
                className="rounded-[1.25rem] bg-emerald-300 p-3 text-left text-slate-950 transition active:scale-[0.99]"
              >
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-700">
                  Start
                </p>
                <h3 className="mt-1 text-sm font-black">Create Account Journey</h3>
                <p className="mt-1 text-xs font-bold leading-5 text-slate-700">
                  Opens the regular page journey: intent â†’ details â†’ workspace.
                </p>
              </button>

              <button
                type="button"
                onClick={() => setActiveMode("workspace")}
                className="rounded-[1.25rem] bg-white/8 p-3 text-left ring-1 ring-white/10 transition hover:bg-white/12 active:scale-[0.99]"
              >
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-white/35">
                  Demo
                </p>
                <h3 className="mt-1 text-sm font-black text-white">Continue to Workspace</h3>
                <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
                  Opens the current demo workspace.
                </p>
              </button>

              <div className="rounded-[1.25rem] bg-white/8 p-3 ring-1 ring-white/10">
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-white/35">
                  Principle
                </p>
                <h3 className="mt-1 text-sm font-black text-white">No role lock</h3>
                <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
                  Navaxi reads intent first. A user can later buy, sell, offer services, join as a consultant, or manage business work from one account.
                </p>
              </div>
            </div>
          </div>
        </div>
      );
    }

    if (activeMode === "workspace") {
      return (
        <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-3">
          <div className="shrink-0 rounded-[1.35rem] bg-white/8 p-3 ring-1 ring-white/10">
            <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-300">
              Workspace Assistant
            </p>
            <h2 className="mt-1 text-lg font-black text-white">
              {accountProfile.name || "Demo User"}
            </h2>
            <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
              Active workspace sections are based on selected intentions.
            </p>
          </div>

          <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
          <div className="mb-2">
            {renderCitySelector("chatbot")}
          </div>
            <div className="grid gap-2">
              <div className="rounded-[1.25rem] bg-white/8 p-3 ring-1 ring-white/10">
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-white/35">
                  Active intentions
                </p>
                <div className="mt-2 flex flex-wrap gap-2">
                  {activeIntentLabels.map((label) => (
                    <span key={label} className="rounded-full bg-emerald-300 px-3 py-1.5 text-[11px] font-black text-slate-950">
                      {label}
                    </span>
                  ))}
                </div>
              </div>

              <button
                type="button"
                onClick={() => setActiveMode("listing")}
                className="rounded-[1.25rem] bg-white/8 p-3 text-left ring-1 ring-white/10 transition hover:bg-white/12 active:scale-[0.99]"
              >
                <h3 className="text-sm font-black text-white">Post Listing</h3>
                <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
                  Create a demo listing and send it to the feed.
                </p>
              </button>

              <button
                type="button"
                onClick={() => setActiveMode("inbox")}
                className="rounded-[1.25rem] bg-white/8 p-3 text-left ring-1 ring-white/10 transition hover:bg-white/12 active:scale-[0.99]"
              >
                <h3 className="text-sm font-black text-white">Open Inbox</h3>
                <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
                  View human, support, and AI conversation placeholders.
                </p>
              </button>

              <button
                type="button"
                onClick={() => setActiveMode("maindesk")}
                className="rounded-[1.25rem] bg-emerald-300 p-3 text-left text-slate-950 transition active:scale-[0.99]"
              >
                <h3 className="text-sm font-black">Contact Maindesk</h3>
                <p className="mt-1 text-xs font-bold leading-5 text-slate-700">
                  Raise tickets, request calls, check FAQs, legal info, and escalation support.
                </p>
              </button>

              <button
                type="button"
                onClick={() => {
                  setSelectedIntents((current) =>
                    current.includes("offerWork") ? current : [...current, "offerWork"]
                  );
                  setActiveMode("workspace");
                }}
                className="rounded-[1.25rem] bg-white/8 p-3 text-left ring-1 ring-white/10 transition hover:bg-white/12 active:scale-[0.99]"
              >
                <h3 className="text-sm font-black text-white">Add Service Domain</h3>
                <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
                  Demonstrates how a user can grow from one activity into another.
                </p>
              </button>

              <button
                type="button"
                onClick={() => {
                  setSelectedIntents((current) =>
                    current.includes("consultant") ? current : [...current, "consultant"]
                  );
                  setActiveMode("workspace");
                }}
                className="rounded-[1.25rem] bg-white/8 p-3 text-left ring-1 ring-white/10 transition hover:bg-white/12 active:scale-[0.99]"
              >
                <h3 className="text-sm font-black text-white">Open Consultant Path</h3>
                <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
                  Adds consultant workspace sections without exposing backend HumanAgent terminology.
                </p>
              </button>
            </div>
          </div>
        </div>
      );
    }

    return (
      <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-3">
        <div className="shrink-0 rounded-[1.35rem] bg-white/8 p-3 ring-1 ring-white/10">
          <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-300">
            {config.aiTitle}
          </p>
          <h2 className="mt-1 text-lg font-black text-white">{config.label}</h2>
          <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
            AI-shell version is represented here while the regular page version appears behind the shell.
          </p>
        </div>

        <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
          <div className="mb-2">
            {renderCitySelector("chatbot")}
          </div>
          <div className="grid gap-2">
            {["AI summary", "User task", "Support / next action"].map((item) => (
              <div key={item} className="rounded-[1.25rem] bg-white/8 p-3 ring-1 ring-white/10">
                <h3 className="text-sm font-black text-white">{item}</h3>
                <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
                  Placeholder for chatbot-assisted workflow.
                </p>
              </div>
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
    if (activeMode === "saved") return renderSavedMode();
    return renderUtilityShellMode();
  }

  function renderPageCanvas() {
    const config = pageVersionConfig[activeMode];

    const accountIntentCards = [
      {
        id: "buyFind",
        title: "Find / Buy / Rent",
        body: "Search properties, save options, inquire, and request visits.",
        icon: "âŒ•",
      },
      {
        id: "sellList",
        title: "List / Sell / Offer Property",
        body: "Post properties, rooms, hotels, PGs, commercial spaces, or land.",
        icon: "âŒ‚",
      },
      {
        id: "getDone",
        title: "Get Work Done",
        body: "Build, renovate, repair, verify, or request support.",
        icon: "âš’",
      },
      {
        id: "offerWork",
        title: "Offer Work / Services",
        body: "Add services, contractor capacity, vendor work, or local business support.",
        icon: "âœ¦",
      },
      {
        id: "consultant",
        title: "Join as Consultant",
        body: "Handle leads, verification, client follow-ups, and field coordination.",
        icon: "â—†",
      },
      {
        id: "operate",
        title: "Manage Business / System",
        body: "Operate listings, teams, verification, notices, and platform workflows.",
        icon: "7D",
      },
    ];

    function toggleIntent(intentId: string) {
      setSelectedIntents((current) =>
        current.includes(intentId)
          ? current.filter((item) => item !== intentId)
          : [...current, intentId]
      );
    }

    const workspaceCards = [
      ...(selectedIntents.includes("buyFind")
        ? [
            ["Search Workspace", "Saved properties, inquiries, visit requests, and recommendations."],
            ["Buyer / Renter Tasks", "Track what you are looking for and what needs follow-up."],
          ]
        : []),
      ...(selectedIntents.includes("sellList")
        ? [
            ["Listing Workspace", "Post listings, track listing status, inquiries, and verification."],
            ["Seller / Owner Desk", "Manage property information and customer interest."],
          ]
        : []),
      ...(selectedIntents.includes("getDone")
        ? [
            ["Project Requests", "Build, renovation, repair, verification, and support requests."],
            ["Work Status", "See what Navaxi or the team is doing for you."],
          ]
        : []),
      ...(selectedIntents.includes("offerWork")
        ? [
            ["Service Profile", "Show what work you offer, your area, capacity, and availability."],
            ["Work Requests", "Receive project, service, repair, or contractor opportunities."],
          ]
        : []),
      ...(selectedIntents.includes("consultant")
        ? [
            ["Consultant Workspace", "Assigned leads, verification tasks, client follow-ups, and performance."],
            ["Senior Consultant Path", "Grow into higher-trust coordination, training, and leadership work."],
          ]
        : []),
      ...(selectedIntents.includes("operate")
        ? [
            ["Business Operations", "Listings, leads, notices, team activity, and verification queue."],
            ["System Overview", "Performance, platform health, and business control previews."],
          ]
        : []),
      ["Inbox", "Human conversations, AI conversations, support threads, and business messages."],
      ["Trust / Verification", "Phone, identity, business details, service proof, and credibility status."],
      ["Growth Map", "Relevant next opportunities based on your current intent and activity."],
      ["Contact Maindesk", "Raise tickets, request a call, access FAQs, legal information, and escalation support."],
    ];

    if (activeMode === "browse") {
      if (viewMode === "basic") {
        return renderBrowseBasicView("regular");
      }
      return (
        <div className="grid gap-4">
          <div className="flex flex-wrap items-end justify-between gap-3">
            <div>

            </div>
            <span className="rounded-full bg-slate-950 px-4 py-2 text-xs font-black text-white">
              {visibleProperties.length} visible listings
            </span>
          </div>

          <div className="navaxi-mobile-edge-photo-grid grid grid-cols-3 gap-[2px] sm:gap-[6px] lg:grid-cols-5 lg:gap-2">
            {visibleProperties.slice(0, 20).map((property) => {
              const isDemoListing = String(property.id).startsWith("demo-");

              return (
                <button
                  key={String(property.id)}
                  type="button"
                  onClick={() => openProperty(property)}
                  className="group relative aspect-square overflow-hidden bg-slate-200 focus:outline-none"
                  title={safeText(property.title) || "Property"}
                >
                  <img
                    src={normalizeImageSrc(property.image)}
                    alt={safeText(property.title) || "Property image"}
                    className="h-full w-full object-cover transition duration-300 group-hover:scale-105 group-focus:scale-105 group-active:scale-105"
                  />

                                    <div className="absolute bottom-0 left-0 z-20 max-w-[82%] rounded-tr-xl bg-slate-950/55 px-1.5 py-1 text-left shadow-[0_2px_8px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
                    <p className="line-clamp-1 text-left text-[9px] font-black leading-none text-white/85 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                      {safeText(property.area) || "Area pending"}
                    </p>
                    <p className="mt-0.5 line-clamp-1 text-[10px] font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                      {safeText(property.location) || safeText(property.city) || "Location pending"}
                    </p>
                  </div>

                  <div className="absolute left-1.5 top-1.5 flex items-center gap-1">
                    <span
                      className="grid h-4 w-4 place-items-center rounded-full bg-emerald-400 text-[9px] font-black text-slate-950 shadow-md"
                      title="Verified / verification-ready"
                    >
                      âœ“
                    </span>

                    {isDemoListing && (
                      <span className="grid h-4 w-4 place-items-center rounded-full bg-white/85 text-[8px] font-black text-slate-950 shadow-md">
                        D
                      </span>
                    )}
                  </div>

                                    <div className="absolute right-0 top-0 z-20 text-right">
                    <div className="inline-grid justify-items-end rounded-bl-xl bg-blue-700/50 px-1.5 py-1 shadow-[0_2px_8px_rgba(0,0,0,0.45)] backdrop-blur-[1px]">
                      <p className="max-w-[5.75rem] truncate text-[10px] font-black leading-none text-yellow-300 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                        {safeText(property.price) || "On request"}
                      </p>
                      <p className="mt-1 text-[10px] font-black leading-none text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
                        {safeText(property.bedrooms) || "-"} BHK
                      </p>
                    </div>
                  </div>
                </button>
              );
            })}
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
              Full-page listing form outline
            </h2>
            <p className="mt-2 max-w-2xl text-sm font-semibold leading-6 text-slate-500">
              This is the normal website version. The same listing system can render as AI flow,
              full form, or carousel journey.
            </p>
          </div>

          <div className="grid gap-3 md:grid-cols-2">
            {["Property", "Hotel", "B&B", "PG / Hostel", "Service", "Commercial"].map((item) => (
              <div key={item} className="rounded-[1.4rem] bg-white p-4 shadow-sm ring-1 ring-slate-200">
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-400">
                  Intake module
                </p>
                <h3 className="mt-2 text-lg font-black text-slate-950">{item}</h3>
                <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">
                  Guided fields, media standards, verification, support, and approval.
                </p>
              </div>
            ))}
          </div>
        </div>
      );
    }

    if (activeMode === "buildProject") {
      const projectTypes = [
        "New house construction",
        "Renovation",
        "Bathroom / kitchen work",
        "Electrical / plumbing",
        "Interior work",
        "Commercial setup",
      ];

      const contractorCategories = [
        ["Civil Contractor", "Foundation, structure, brickwork, plaster, site execution."],
        ["Plumber", "Pipes, bathroom fittings, water flow, leakage and repair work."],
        ["Electrician", "Wiring, lighting, safety checks, panels, and load planning."],
        ["Interior / Carpenter", "Furniture, storage, finishing, design execution."],
        ["Painter / Finishing", "Paint, polish, surface finish, final visual quality."],
        ["Consultant / Supervisor", "Site coordination, verification, updates, and Maindesk connection."],
      ];

      const journeySteps = [
        ["1", "Project Request", "Customer explains what they want built, repaired, or renovated."],
        ["2", "Scope Builder", "Navaxi converts rough input into project categories and missing information."],
        ["3", "Contractor Capacity", "Contractors list skills, team size, area, availability, and ability to scale."],
        ["4", "Team Assembly", "System prepares a possible execution team based on budget, location, capacity, and trust."],
        ["5", "Human Verification", "Site visit, measurements, photos, and final estimate before serious commitment."],
        ["6", "Project Workspace", "Messages, tickets, status, tasks, timeline, and Maindesk support live in one place."],
      ];

      return (
        <div className="grid gap-4">
          <div className="rounded-[1.7rem] bg-slate-950 p-5 text-white shadow-xl">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-300">
              Navaxi Build Project
            </p>
            <h2 className="mt-2 text-3xl font-black">Assemble a project team from the ground up</h2>
            <p className="mt-2 max-w-3xl text-sm font-semibold leading-6 text-white/60">
              A customer asks for construction, renovation, repair, or setup work. Contractors and consultants
              list capacity, skills, availability, and service areas. Navaxi helps organize the right execution team.
            </p>
          </div>

          <section className="grid gap-3 md:grid-cols-2 lg:grid-cols-3">
            {projectTypes.map((type) => (
              <div key={type} className="rounded-[1.4rem] bg-white p-4 shadow-sm ring-1 ring-slate-200">
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-400">
                  Project type
                </p>
                <h3 className="mt-2 text-lg font-black text-slate-950">{type}</h3>
                <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">
                  Can start as a rough request and become a structured project plan.
                </p>
              </div>
            ))}
          </section>

          <section className="rounded-[1.7rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
              Journey walkthrough
            </p>
            <div className="mt-4 grid gap-3">
              {journeySteps.map(([num, title, body]) => (
                <div key={title} className="grid gap-3 rounded-[1.3rem] bg-slate-50 p-4 ring-1 ring-slate-200 md:grid-cols-[3rem_1fr]">
                  <div className="grid h-11 w-11 place-items-center rounded-2xl bg-slate-950 text-sm font-black text-white">
                    {num}
                  </div>
                  <div>
                    <h3 className="text-base font-black text-slate-950">{title}</h3>
                    <p className="mt-1 text-sm font-semibold leading-6 text-slate-500">{body}</p>
                  </div>
                </div>
              ))}
            </div>
          </section>

          <section className="grid gap-4 lg:grid-cols-[1fr_22rem]">
            <div className="rounded-[1.7rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
              <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                Contractor network
              </p>
              <div className="mt-4 grid gap-3 md:grid-cols-2">
                {contractorCategories.map(([title, body]) => (
                  <div key={title} className="rounded-[1.3rem] bg-slate-50 p-4 ring-1 ring-slate-200">
                    <h3 className="text-base font-black text-slate-950">{title}</h3>
                    <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">{body}</p>
                  </div>
                ))}
              </div>
            </div>

            <aside className="rounded-[1.7rem] bg-emerald-50 p-5 ring-1 ring-emerald-200">
              <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-700">
                India-first alternate methods
              </p>
              <h3 className="mt-2 text-xl font-black text-slate-950">Do not force perfect forms</h3>
              <ul className="mt-3 grid gap-2 text-sm font-semibold leading-6 text-slate-600">
                <li>â€¢ User can say â€œI am not sure.â€</li>
                <li>â€¢ WhatsApp/photos/call-assisted entry later.</li>
                <li>â€¢ Consultant site visit can complete missing information.</li>
                <li>â€¢ Contractor capacity can be flexible and expandable.</li>
                <li>â€¢ Maindesk can assist when scope or trust is unclear.</li>
              </ul>
            </aside>
          </section>

          <section className="rounded-[1.7rem] bg-amber-50 p-5 ring-1 ring-amber-200">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-amber-700">
              Demo boundary
            </p>
            <h3 className="mt-2 text-xl font-black text-slate-950">Skeleton only for now</h3>
            <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
              Build Project needs real contractor input before becoming product-ready. For the demo, this page shows
              the journey, roles, and team-assembly concept without pretending the engine is complete.
            </p>
          </section>
        </div>
      );
    }
    if (activeMode === "detail" || activeMode === "regularDetail") {
      return renderPropertyDetailExperience("light");
    }

    if (activeMode === "maindesk") {
      const faqItems = [
        "How do I verify a listing?",
        "What details are required before a property goes live?",
        "How do consultant commissions work?",
        "How do I report a suspicious listing?",
        "What should I do if owner details are incomplete?",
      ];

      const legalItems = [
        "Listing policy",
        "Verification policy",
        "Consultant conduct",
        "Privacy and data handling",
        "Real estate legal awareness",
        "Safety and fraud prevention",
      ];

      return (
        <div className="grid gap-4">
          <div className="rounded-[1.7rem] bg-slate-950 p-5 text-white shadow-xl">
            <div className={`${isCanvasImmersive ? "hidden" : "flex flex-wrap items-start justify-between gap-4"}`}>
              <div>
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-300">
                  Contact Maindesk
                </p>
                <h2 className="mt-2 text-3xl font-black">Central support for Navaxi work</h2>
                <p className="mt-2 max-w-2xl text-sm font-semibold leading-6 text-white/60">
                  Consultants, owners, contractors, vendors, and staff can raise tickets,
                  request calls, access FAQs, check policy/legal information, and escalate issues.
                </p>
              </div>

              <div className="rounded-[1.2rem] bg-emerald-300 px-4 py-3 text-slate-950">
                <p className="text-[10px] font-black uppercase tracking-[0.18em] text-slate-700">
                  Maindesk Status
                </p>
                <p className="mt-1 text-lg font-black">Available</p>
                <p className="text-xs font-bold text-slate-700">Requests: Normal load</p>
              </div>
            </div>
          </div>

          <div className="grid gap-4 lg:grid-cols-[1fr_22rem]">
            <form onSubmit={handleMaindeskTicketSubmit} className="grid gap-3 rounded-[1.7rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
              <div>
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                  Create ticket
                </p>
                <h3 className="mt-1 text-2xl font-black text-slate-950">Ask Maindesk for assistance</h3>
              </div>

              <input
                name="title"
                required
                placeholder="Ticket title"
                className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200"
              />

              <div className="grid gap-2 md:grid-cols-2">
                <select name="category" className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200">
                  <option>Listing issue</option>
                  <option>Verification help</option>
                  <option>Client/customer issue</option>
                  <option>Payment or commission question</option>
                  <option>Legal / policy clarification</option>
                  <option>Technical problem</option>
                  <option>Contractor / project support</option>
                  <option>Other</option>
                </select>

                <select name="priority" className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200">
                  <option>Normal</option>
                  <option>Urgent</option>
                  <option>Critical</option>
                </select>
              </div>

              <textarea
                name="body"
                rows={4}
                placeholder="Explain the issue or assistance needed"
                className="resize-none rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200"
              />

              <button type="submit" className="rounded-full bg-slate-950 px-5 py-3 text-sm font-black text-white">
                Submit Ticket
              </button>
            </form>

            <div className="grid gap-3">
              <div className="rounded-[1.7rem] bg-emerald-50 p-5 ring-1 ring-emerald-200">
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-700">
                  Request call
                </p>
                <h3 className="mt-2 text-xl font-black text-slate-950">Call Maindesk directly</h3>
                <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
                  Use this when a consultant or team member needs quick guidance on a live issue.
                </p>
                <button type="button" className="mt-4 rounded-full bg-emerald-400 px-4 py-3 text-sm font-black text-slate-950">
                  Request callback
                </button>
              </div>

              <div className="rounded-[1.7rem] bg-amber-50 p-5 ring-1 ring-amber-200">
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-amber-700">
                  Escalation
                </p>
                <h3 className="mt-2 text-xl font-black text-slate-950">Escalate safety or trust issue</h3>
                <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
                  Suspicious listing, unsafe site visit, client dispute, fraud concern, or document mismatch.
                </p>
              </div>
            </div>
          </div>

          <div className="grid gap-4 lg:grid-cols-2">
            <section className="rounded-[1.7rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
              <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                Consultant tickets
              </p>
              <div className="mt-4 grid gap-3">
                {maindeskTickets.map((ticket) => (
                  <div key={ticket.id} className="rounded-[1.25rem] bg-slate-50 p-4 ring-1 ring-slate-200">
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <h4 className="text-base font-black text-slate-950">{ticket.title}</h4>
                      <span className="rounded-full bg-white px-3 py-1.5 text-[11px] font-black text-slate-700 ring-1 ring-slate-200">
                        {ticket.status}
                      </span>
                    </div>
                    <p className="mt-2 text-xs font-black uppercase tracking-[0.18em] text-slate-400">
                      {ticket.category} Â· {ticket.priority}
                    </p>
                    <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">{ticket.body}</p>
                  </div>
                ))}
              </div>
            </section>

            <section className="grid gap-4">
              <div className="rounded-[1.7rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                  FAQ
                </p>
                <div className="mt-4 grid gap-2">
                  {faqItems.map((item) => (
                    <div key={item} className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold text-slate-700 ring-1 ring-slate-200">
                      {item}
                    </div>
                  ))}
                </div>
              </div>

              <div className="rounded-[1.7rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                  Legal / policy information
                </p>
                <div className="mt-4 grid gap-2">
                  {legalItems.map((item) => (
                    <div key={item} className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold text-slate-700 ring-1 ring-slate-200">
                      {item}
                    </div>
                  ))}
                </div>
                <p className="mt-3 text-xs font-semibold leading-5 text-slate-500">
                  General information only. Not legal advice.
                </p>
              </div>
            </section>
          </div>

          <div className="rounded-[1.7rem] bg-slate-100 p-5 ring-1 ring-slate-200">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-slate-500">
              Maindesk notes
            </p>
            <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
              Future use: support hours, known technical issues, verification delays, policy updates,
              city-specific alerts, and internal admin announcements.
            </p>
          </div>
        </div>
      );
    }
    if (activeMode === "signIn") {
      return (
        <div className="grid gap-4">
          <div>
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
              Navaxi AI Access
            </p>
            <h2 className="mt-1 text-3xl font-black tracking-tight text-slate-950">
              One account for the real-estate ecosystem
            </h2>
            <p className="mt-2 max-w-2xl text-sm font-semibold leading-6 text-slate-500">
              Sign in normally. Create Account helps Navaxi understand your intention and prepare only the workspaces relevant to you.
            </p>
          </div>

          {accountStep === "signIn" && (
            <div className="grid gap-4 lg:grid-cols-[1fr_24rem]">
              <div className="rounded-[1.7rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
                <h3 className="text-xl font-black text-slate-950">Sign in</h3>
                <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">
                  Common entrance for owners, customers, consultants, contractors, vendors, teams, and admins.
                </p>

                <div className="mt-5 grid gap-3">
                  <input
                    placeholder="Email or phone number"
                    className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200"
                  />
                  <input
                    type="password"
                    placeholder="Password"
                    className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200"
                  />

                  <button
                    type="button"
                    onClick={() => setActiveMode("workspace")}
                    className="rounded-full bg-slate-950 px-5 py-3 text-sm font-black text-white shadow-lg transition active:scale-95"
                  >
                    Sign In Demo
                  </button>

                  <button
                    type="button"
                    onClick={() => {
                      setAccountStep("intent");
                      setIsOpen(false);
                    }}
                    className="rounded-full bg-emerald-400 px-5 py-3 text-sm font-black text-slate-950 shadow-lg transition active:scale-95"
                  >
                    Create Account
                  </button>
                </div>
              </div>

              <div className="rounded-[1.7rem] bg-slate-950 p-5 text-white shadow-xl">
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-300">
                  Account law
                </p>
                <h3 className="mt-2 text-2xl font-black">One human. Many intentions.</h3>
                <p className="mt-3 text-sm font-semibold leading-6 text-white/60">
                  Navaxi does not lock users into one title. The account grows as the user buys, sells, gets work done, offers work, joins as a consultant, or manages operations.
                </p>
              </div>
            </div>
          )}

          {accountStep === "intent" && (
            <div className="grid gap-4">
              <div className="flex flex-wrap items-end justify-between gap-3">
                <div>
                  <h3 className="text-2xl font-black text-slate-950">What brings you to Navaxi?</h3>
                  <p className="mt-2 text-sm font-semibold text-slate-500">
                    Choose one or more. You can add more intentions later from your account page.
                  </p>
                </div>
                <button
                  type="button"
                  onClick={() => setAccountStep("details")}
                  className="rounded-full bg-slate-950 px-5 py-3 text-sm font-black text-white"
                >
                  Continue
                </button>
              </div>

              <div className="grid gap-3 md:grid-cols-2 lg:grid-cols-3">
                {accountIntentCards.map((intent) => {
                  const active = selectedIntents.includes(intent.id);

                  return (
                    <button
                      key={intent.id}
                      type="button"
                      onClick={() => toggleIntent(intent.id)}
                      className={`rounded-[1.5rem] p-4 text-left shadow-sm ring-1 transition ${
                        active
                          ? "bg-slate-950 text-white ring-slate-950"
                          : "bg-white text-slate-950 ring-slate-200 hover:-translate-y-0.5 hover:shadow-xl"
                      }`}
                    >
                      <div className={`grid h-12 w-12 place-items-center rounded-2xl text-sm font-black ${
                        active ? "bg-emerald-300 text-slate-950" : "bg-emerald-50 text-emerald-700"
                      }`}>
                        {intent.icon}
                      </div>
                      <h4 className="mt-4 text-lg font-black">{intent.title}</h4>
                      <p className={`mt-2 text-sm font-semibold leading-6 ${
                        active ? "text-white/65" : "text-slate-500"
                      }`}>
                        {intent.body}
                      </p>
                    </button>
                  );
                })}
              </div>
            </div>
          )}

          {accountStep === "details" && (
            <div className="grid gap-4 lg:grid-cols-[1fr_22rem]">
              <div className="rounded-[1.7rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
                <h3 className="text-2xl font-black text-slate-950">Tell us your basic details</h3>
                <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">
                  Keep it simple. Navaxi can collect deeper information only when it becomes useful.
                </p>

                <div className="mt-5 grid gap-3">
                  <input
                    value={accountProfile.name}
                    onChange={(event) =>
                      setAccountProfile((current) => ({ ...current, name: event.target.value }))
                    }
                    placeholder="Your name"
                    className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200"
                  />
                  <input
                    value={accountProfile.contact}
                    onChange={(event) =>
                      setAccountProfile((current) => ({ ...current, contact: event.target.value }))
                    }
                    placeholder="Phone or email"
                    className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200"
                  />
                  <input
                    value={accountProfile.city}
                    onChange={(event) =>
                      setAccountProfile((current) => ({ ...current, city: event.target.value }))
                    }
                    placeholder="City / working area"
                    className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200"
                  />
                </div>
              </div>

              <div className="rounded-[1.7rem] bg-emerald-50 p-5 ring-1 ring-emerald-200">
                <h4 className="text-lg font-black text-slate-950">Alternate methods allowed</h4>
                <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
                  Users can complete details later, get consultant support, upload photos, or use phone/WhatsApp-assisted entry in future versions.
                </p>
                <button
                  type="button"
                  onClick={() => setAccountStep("prepare")}
                  className="mt-5 rounded-full bg-slate-950 px-5 py-3 text-sm font-black text-white"
                >
                  Continue
                </button>
              </div>
            </div>
          )}

          {accountStep === "prepare" && (
            <div className="grid gap-4">
              <div>
                <h3 className="text-2xl font-black text-slate-950">
                  What should Navaxi prepare for you?
                </h3>
                <p className="mt-2 text-sm font-semibold text-slate-500">
                  Your account page will show only relevant workspace sections. You can activate more later.
                </p>
              </div>

              <div className="grid gap-3 md:grid-cols-2">
                {workspaceCards.slice(0, 8).map(([title, body]) => (
                  <div key={title} className="rounded-[1.4rem] bg-white p-4 shadow-sm ring-1 ring-slate-200">
                    <p className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-400">
                      Prepared workspace
                    </p>
                    <h4 className="mt-2 text-lg font-black text-slate-950">{title}</h4>
                    <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">{body}</p>
                  </div>
                ))}
              </div>

              <button
                type="button"
                onClick={() => {
                  setAccountStep("ready");
                  setActiveMode("workspace");
                }}
                className="w-fit rounded-full bg-emerald-400 px-5 py-3 text-sm font-black text-slate-950"
              >
                Prepare my workspace
              </button>
            </div>
          )}
        </div>
      );
    }

    if (activeMode === "workspace") {
      return (
        <div className="grid gap-4">
          <div className="rounded-[1.7rem] bg-slate-950 p-5 text-white">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-300">
              My Navaxi Workspace
            </p>
            <h2 className="mt-2 text-3xl font-black">
              {accountProfile.name || "Demo User"}
            </h2>
            <p className="mt-2 text-sm font-semibold leading-6 text-white/60">
              One account, many intentions. This page shows only the workspaces relevant to the user right now.
            </p>

            <div className="mt-4 flex flex-wrap gap-2">
              {selectedIntents.map((intentId) => {
                const intent = accountIntentCards.find((item) => item.id === intentId);

                return (
                  <span key={intentId} className="rounded-full bg-white/10 px-3 py-2 text-xs font-black text-white">
                    {intent?.title || intentId}
                  </span>
                );
              })}
            </div>
          </div>

          <div className="grid gap-3 md:grid-cols-2">
            {workspaceCards.map(([title, body]) => (
              <div key={title} className="rounded-[1.4rem] bg-white p-4 shadow-sm ring-1 ring-slate-200 transition hover:-translate-y-0.5 hover:shadow-xl">
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-400">
                  Workspace section
                </p>
                <h3 className="mt-2 text-lg font-black text-slate-950">{title}</h3>
                <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">
                  {body}
                </p>
              </div>
            ))}
          </div>

          <div className="rounded-[1.5rem] bg-emerald-50 p-5 ring-1 ring-emerald-200">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-700">
              Growth Map / Next Axis
            </p>
            <h3 className="mt-2 text-2xl font-black text-slate-950">
              Navaxi can grow with the user
            </h3>
            <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
              A consultant can later add a service business. A seller can become a consultant.
              A contractor can join Build Project teams. The account evolves without forcing the user into one fixed title.
            </p>
          </div>
        </div>
      );
    }

    if (activeMode === "inbox") {
      return (
        <div className="grid gap-3">
          {[
            ["Owner inquiry", "A customer asked about price negotiation and visit timing."],
            ["AI conversation", "AI helped prepare a listing description and missing media checklist."],
            ["Support thread", "Human verification requested extra location proof."],
          ].map(([title, body]) => (
            <div key={title} className="rounded-[1.4rem] bg-white p-4 shadow-sm ring-1 ring-slate-200">
              <h3 className="text-lg font-black text-slate-950">{title}</h3>
              <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">{body}</p>
            </div>
          ))}
        </div>
      );
    }

    if (activeMode === "legal") {
      return (
        <div className="grid gap-3">
          {[
            ["RERA awareness", "Check whether a project or agent falls under local/state real-estate registration requirements."],
            ["Listing responsibility", "Owners/agents should provide accurate price, location, ownership, availability, and media."],
            ["Platform disclaimer", "This page provides general information, not legal advice."],
            ["Privacy and data", "Chats, contacts, images, and documents need a clear privacy and retention policy."],
          ].map(([title, body]) => (
            <div key={title} className="rounded-[1.4rem] bg-white p-4 shadow-sm ring-1 ring-slate-200">
              <h3 className="text-lg font-black text-slate-950">{title}</h3>
              <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">{body}</p>
            </div>
          ))}
        </div>
      );
    }

    if (activeMode === "contact") {
      return (
        <div className="grid gap-4 md:grid-cols-[1fr_22rem]">
          <div>
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
              Contact / consultation
            </p>
            <h2 className="mt-1 text-2xl font-black tracking-tight text-slate-950">
              Talk to Navaxi AI
            </h2>
            <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">
              A normal contact page can coexist with AI-led support.
            </p>
          </div>
          <div className="grid gap-2 rounded-[1.5rem] bg-white p-4 shadow-sm ring-1 ring-slate-200">
            <input placeholder="Name" className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200" />
            <input placeholder="Phone / email" className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200" />
            <textarea placeholder="Message" rows={4} className="resize-none rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200" />
            <button className="rounded-full bg-slate-950 px-4 py-3 text-sm font-black text-white">Create support request</button>
          </div>
        </div>
      );
    }

    if (activeMode === "notice") {
      return (
        <div className="rounded-[1.5rem] bg-amber-50 p-5 ring-1 ring-amber-200">
          <p className="text-[11px] font-black uppercase tracking-[0.22em] text-amber-700">
            Important notice
          </p>
          <h2 className="mt-2 text-2xl font-black text-slate-950">Business update / government notice area</h2>
          <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
            Use this page for service updates, rule changes, city launch announcements, verification delays, or safety advisories.
          </p>
        </div>
      );
    }

    if (activeMode === "maintenance") {
      return (
        <div className="grid min-h-[18rem] place-items-center rounded-[1.5rem] bg-slate-950 p-6 text-center text-white">
          <div>
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-300">
              Maintenance
            </p>
            <h2 className="mt-2 text-3xl font-black">Service temporarily unavailable</h2>
            <p className="mt-2 text-sm font-semibold text-white/60">
              We are upgrading this section. Please check back soon.
            </p>
          </div>
        </div>
      );
    }

    if (activeMode === "notFound") {
      return (
        <div className="grid min-h-[18rem] place-items-center rounded-[1.5rem] bg-white p-6 text-center ring-1 ring-slate-200">
          <div>
            <p className="text-7xl font-black text-slate-950">404</p>
            <h2 className="mt-2 text-2xl font-black text-slate-950">Page not found</h2>
            <p className="mt-2 text-sm font-semibold text-slate-500">
              The AI shell can help route the user back to Browse, Listing, or Support.
            </p>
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
          onClick={() => {
            setActiveMode("browse");
            setViewMode((current) => (current === "photo" ? "basic" : "photo"));
          }}
          className="grid h-8 shrink-0 place-items-center rounded-full bg-white/10 px-2 text-[10px] font-black text-white ring-1 ring-white/15 transition hover:bg-white/15 md:h-9 md:px-3 md:text-[11px]"
          title={viewMode === "photo" ? "Switch to Basic View" : "Switch to Photo Grid"}
        >
          {viewMode === "photo" ? "Basic" : "Grid"}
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
      <DemoWorkspaceNav />
      <section className={`mx-auto min-h-screen max-w-7xl pb-28 ${isBrowseBasicMode ? "pt-[4.35rem] md:pt-[4.35rem] lg:pt-[4.7rem]" : ["detail", "regularDetail"].includes(activeMode) ? "pt-[2.35rem] md:pt-[2.35rem] lg:pt-[2.65rem]" : "pt-24"} ${["browse", "detail", "regularDetail"].includes(activeMode) ? "px-0 lg:px-4" : "px-4"}`}>
        <div className={`${["browse", "detail", "regularDetail"].includes(activeMode) ? "rounded-none bg-transparent p-0 shadow-none ring-0 md:p-0" : "rounded-[2rem] bg-white/85 p-4 shadow-xl ring-1 ring-slate-200/80 backdrop-blur md:p-6"}`}>
          <div className={`${isCanvasImmersive ? "hidden" : "flex flex-wrap items-start justify-between gap-4"}`}>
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

          <div className={`${isCanvasImmersive ? "mt-0" : "mt-6"}`}>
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
                <button
                  type="button"
                  onClick={() => setIsOpen(false)}
                  className="rounded-lg bg-sky-200 px-3 py-2 text-[10px] font-black uppercase tracking-[0.14em] text-slate-950 shadow-sm"
                >
                  Minimize
                </button>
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

                <div className={`min-h-0 ${["browse", "detail", "regularDetail"].includes(activeMode) ? "overflow-visible p-0" : "overflow-hidden p-2 md:p-3"}`}>
                  <div className={`h-full min-h-0 ${["browse", "detail", "regularDetail"].includes(activeMode) ? "overflow-visible rounded-none bg-transparent p-0 ring-0" : "overflow-hidden rounded-[1.55rem] bg-white/5 p-2 ring-1 ring-white/10"}`}>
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







































































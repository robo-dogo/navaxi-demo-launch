export const DEMO_VAULT_VERSION = "navaxi-demo-vault-v1";

export type DemoPosterType = "regular" | "consultant" | "admin" | "unknown";

export type DemoListing = {
  id: string;
  title: string;
  location: string;
  city: string;
  price: string;
  type: string;
  bedrooms: string;
  area: string;
  image: string;
  description: string;
  status: string;
  postedBy: string;
  posterType: DemoPosterType;
  createdAt: string;
  updatedAt: string;
  openCount: number;
  shareCount: number;
  source: "demo_form" | "import" | "manual_seed" | "shared_link";
  notes?: string;
};

export type DemoActivityType =
  | "listing_created"
  | "listing_opened"
  | "listing_shared"
  | "share_link_opened"
  | "basic_view_opened"
  | "grid_view_opened"
  | "account_created"
  | "workspace_opened"
  | "admin_preview_opened"
  | "demo_data_exported"
  | "demo_data_imported"
  | "demo_data_cleared"
  | "vault_opened";

export type DemoActivityEvent = {
  id: string;
  type: DemoActivityType;
  timestamp: string;
  listingId?: string;
  actorName?: string;
  actorType?: DemoPosterType;
  sourcePage?: string;
  meta?: Record<string, string | number | boolean | null>;
};

export type DemoVaultSnapshot = {
  version: string;
  exportedAt: string;
  listings: DemoListing[];
  events: DemoActivityEvent[];
};

export const DEMO_LISTINGS_KEY = "navaxi.demoVault.listings.v1";
export const DEMO_EVENTS_KEY = "navaxi.demoVault.events.v1";

function hasBrowserStorage() {
  return typeof window !== "undefined" && typeof window.localStorage !== "undefined";
}

function makeId(prefix: string) {
  if (typeof crypto !== "undefined" && "randomUUID" in crypto) {
    return `${prefix}-${crypto.randomUUID()}`;
  }

  return `${prefix}-${Date.now()}-${Math.random().toString(16).slice(2)}`;
}

function safeParseArray<T>(raw: string | null): T[] {
  if (!raw) return [];

  try {
    const parsed = JSON.parse(raw);
    return Array.isArray(parsed) ? parsed : [];
  } catch {
    return [];
  }
}

export function loadDemoListings(): DemoListing[] {
  if (!hasBrowserStorage()) return [];
  return safeParseArray<DemoListing>(window.localStorage.getItem(DEMO_LISTINGS_KEY));
}

export function loadDemoEvents(): DemoActivityEvent[] {
  if (!hasBrowserStorage()) return [];
  return safeParseArray<DemoActivityEvent>(window.localStorage.getItem(DEMO_EVENTS_KEY));
}

export function saveDemoListings(listings: DemoListing[]) {
  if (!hasBrowserStorage()) return;
  window.localStorage.setItem(DEMO_LISTINGS_KEY, JSON.stringify(listings));
}

export function saveDemoEvents(events: DemoActivityEvent[]) {
  if (!hasBrowserStorage()) return;
  window.localStorage.setItem(DEMO_EVENTS_KEY, JSON.stringify(events));
}

export function createDemoEvent(
  type: DemoActivityType,
  input: Omit<Partial<DemoActivityEvent>, "id" | "type" | "timestamp"> = {}
): DemoActivityEvent {
  return {
    id: makeId("event"),
    type,
    timestamp: new Date().toISOString(),
    ...input,
  };
}

export function recordDemoEvent(
  type: DemoActivityType,
  input: Omit<Partial<DemoActivityEvent>, "id" | "type" | "timestamp"> = {}
) {
  const events = loadDemoEvents();
  const event = createDemoEvent(type, input);
  saveDemoEvents([event, ...events].slice(0, 500));
  return event;
}

export function createDemoListing(
  input: Partial<DemoListing> = {},
  source: DemoListing["source"] = "demo_form"
): DemoListing {
  const now = new Date().toISOString();

  return {
    id: input.id || makeId("listing"),
    title: input.title || "Demo 2BHK Apartment",
    location: input.location || "Central Jamshedpur",
    city: input.city || "Jamshedpur",
    price: input.price || "â‚¹28,000/month",
    type: input.type || "Apartment",
    bedrooms: input.bedrooms || "2",
    area: input.area || "1200 sq.ft",
    image: input.image || "/property1.jpg",
    description:
      input.description ||
      "Demo listing saved inside the Navaxi Demo Data Vault. This record can be exported, imported, reviewed, and migrated later.",
    status: input.status || "Demo verification pending",
    postedBy: input.postedBy || "Demo Consultant",
    posterType: input.posterType || "consultant",
    createdAt: input.createdAt || now,
    updatedAt: input.updatedAt || now,
    openCount: Number(input.openCount || 0),
    shareCount: Number(input.shareCount || 0),
    source,
    notes: input.notes || "",
  };
}

export function addDemoListing(listing: DemoListing) {
  const listings = loadDemoListings();
  const next = [listing, ...listings.filter((item) => item.id !== listing.id)];
  saveDemoListings(next);

  recordDemoEvent("listing_created", {
    listingId: listing.id,
    actorName: listing.postedBy,
    actorType: listing.posterType,
    sourcePage: "demo-vault",
    meta: {
      title: listing.title,
      city: listing.city,
      source: listing.source,
    },
  });

  return next;
}

export function incrementDemoListingCounter(listingId: string, counter: "openCount" | "shareCount") {
  const listings = loadDemoListings();
  const next = listings.map((listing) =>
    listing.id === listingId
      ? {
          ...listing,
          [counter]: Number(listing[counter] || 0) + 1,
          updatedAt: new Date().toISOString(),
        }
      : listing
  );

  saveDemoListings(next);
  return next;
}

export function getDemoVaultSnapshot(): DemoVaultSnapshot {
  return {
    version: DEMO_VAULT_VERSION,
    exportedAt: new Date().toISOString(),
    listings: loadDemoListings(),
    events: loadDemoEvents(),
  };
}

export function saveDemoVaultSnapshot(snapshot: DemoVaultSnapshot) {
  if (!snapshot || !Array.isArray(snapshot.listings) || !Array.isArray(snapshot.events)) {
    throw new Error("Invalid demo vault snapshot.");
  }

  const normalizedListings = snapshot.listings.map((listing) =>
    createDemoListing(
      {
        ...listing,
        updatedAt: listing.updatedAt || new Date().toISOString(),
      },
      listing.source || "import"
    )
  );

  saveDemoListings(normalizedListings);
  saveDemoEvents(snapshot.events);

  recordDemoEvent("demo_data_imported", {
    sourcePage: "demo-vault",
    meta: {
      listingCount: normalizedListings.length,
      eventCount: snapshot.events.length,
    },
  });
}

export function importDemoVaultText(text: string) {
  const parsed = JSON.parse(text) as DemoVaultSnapshot;
  saveDemoVaultSnapshot(parsed);
  return parsed;
}

export function clearDemoVault() {
  if (!hasBrowserStorage()) return;

  window.localStorage.removeItem(DEMO_LISTINGS_KEY);
  window.localStorage.removeItem(DEMO_EVENTS_KEY);

  recordDemoEvent("demo_data_cleared", {
    sourcePage: "demo-vault",
  });
}

export function downloadDemoVaultSnapshot(filename = "navaxi-demo-vault.json") {
  const snapshot = getDemoVaultSnapshot();
  const blob = new Blob([JSON.stringify(snapshot, null, 2)], {
    type: "application/json",
  });

  const url = URL.createObjectURL(blob);
  const anchor = document.createElement("a");

  anchor.href = url;
  anchor.download = filename;
  anchor.click();

  URL.revokeObjectURL(url);

  recordDemoEvent("demo_data_exported", {
    sourcePage: "demo-vault",
    meta: {
      listingCount: snapshot.listings.length,
      eventCount: snapshot.events.length,
    },
  });
}

export function formatDemoDate(value: string) {
  try {
    return new Intl.DateTimeFormat("en-IN", {
      dateStyle: "medium",
      timeStyle: "short",
    }).format(new Date(value));
  } catch {
    return value;
  }
}

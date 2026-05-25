import { createClient } from "@supabase/supabase-js";

export type CentralDemoListing = {
  id: string;
  created_at: string;
  updated_at: string | null;
  title: string | null;
  city: string | null;
  submitted_by: string | null;
  status: string;
  source: string;
  payload: Record<string, unknown>;
};

function getSupabaseEnv() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const publishableKey =
    process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY ||
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

  if (!url || !publishableKey) {
    throw new Error(
      "Missing Supabase environment variables. Check .env.local for NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY, then restart npm run dev."
    );
  }

  return { url, publishableKey };
}

export function getSupabaseBrowserClient() {
  const { url, publishableKey } = getSupabaseEnv();

  return createClient(url, publishableKey);
}

function readStringField(payload: Record<string, unknown>, keys: string[]) {
  for (const key of keys) {
    const value = payload[key];

    if (typeof value === "string" && value.trim().length > 0) {
      return value.trim();
    }
  }

  return null;
}

export async function fetchCentralDemoListings(limit = 200) {
  const supabase = getSupabaseBrowserClient();

  const { data, error } = await supabase
    .from("demo_listings")
    .select("*")
    .order("created_at", { ascending: false })
    .limit(limit);

  if (error) {
    console.warn(
      "[demoCentralStore] Central demo listings fetch failed; using local/demo fallback.",
      error.message
    );

    return [];
  }

  return (data || []) as CentralDemoListing[];
}

export async function saveCentralDemoListing(
  payload: Record<string, unknown>,
  submittedBy = "Demo Team Member"
) {
  const supabase = getSupabaseBrowserClient();

  const title = readStringField(payload, ["title", "propertyTitle", "name"]);
  const city = readStringField(payload, ["city", "locationCity", "propertyCity"]);

  const row = {
    title,
    city,
    submitted_by: submittedBy,
    status: "demo_visible",
    source: "demo",
    payload,
  };

  const { data, error } = await supabase
    .from("demo_listings")
    .insert(row)
    .select("*")
    .single();

  if (error) {
    throw new Error(error.message);
  }

  return data as CentralDemoListing;
}

export function normalizeImportedListings(input: unknown) {
  if (Array.isArray(input)) {
    return input;
  }

  if (input && typeof input === "object") {
    const objectInput = input as Record<string, unknown>;

    if (Array.isArray(objectInput.listings)) return objectInput.listings;
    if (Array.isArray(objectInput.data)) return objectInput.data;
    if (Array.isArray(objectInput.items)) return objectInput.items;
  }

  return [];
}

export async function importCentralDemoListings(input: unknown) {
  const supabase = getSupabaseBrowserClient();
  const items = normalizeImportedListings(input);

  if (items.length === 0) {
    throw new Error("No listing array found in imported JSON.");
  }

  const rows = items.map((item, index) => {
    const payload =
      item && typeof item === "object"
        ? (item as Record<string, unknown>)
        : { value: item };

    const title =
      readStringField(payload, ["title", "propertyTitle", "name"]) ||
      `Imported Listing ${index + 1}`;

    const city = readStringField(payload, ["city", "locationCity", "propertyCity"]);

    return {
      title,
      city,
      submitted_by: "Bulk Import",
      status: "demo_visible",
      source: "bulk_import",
      payload,
    };
  });

  const { data, error } = await supabase
    .from("demo_listings")
    .insert(rows)
    .select("*");

  if (error) {
    console.warn(
      "[demoCentralStore] Central demo listings fetch failed; using local/demo fallback.",
      error.message
    );

    return [];
  }

  return (data || []) as CentralDemoListing[];
}


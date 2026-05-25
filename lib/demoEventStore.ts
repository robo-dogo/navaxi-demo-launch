import { createClient } from "@supabase/supabase-js";

export type DemoIntentCategory =
  | "browse_general"
  | "rental_search"
  | "luxury_search"
  | "investment_search"
  | "sell_property"
  | "agent_inventory_push"
  | "lead_management"
  | "admin_operations"
  | "service_discovery"
  | "fullscreen_workspace"
  | "unknown";

export type DemoEventInput = {
  event_type: string;
  page?: string;
  mode?: string;
  journey?: string;
  stage?: string;
  entity_type?: string;
  entity_id?: string;
  actor_role?: string;
  actor_name?: string;
  intent_category?: DemoIntentCategory;
  intent_strength?: number;
  metadata?: Record<string, unknown>;
};

export type DemoEventRow = {
  id: string;
  created_at: string;
  session_id: string | null;
  actor_role: string | null;
  actor_name: string | null;
  event_type: string;
  page: string | null;
  mode: string | null;
  journey: string | null;
  stage: string | null;
  entity_type: string | null;
  entity_id: string | null;
  intent_category: DemoIntentCategory | null;
  intent_strength: number | null;
  metadata: Record<string, unknown>;
};

function getSupabaseEnv() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const publishableKey =
    process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY ||
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

  if (!url || !publishableKey) {
    throw new Error("Missing Supabase environment variables for demo event store.");
  }

  return { url, publishableKey };
}

function getSupabaseBrowserClient() {
  const { url, publishableKey } = getSupabaseEnv();
  return createClient(url, publishableKey);
}

function hasBrowserStorage() {
  return typeof window !== "undefined" && typeof window.localStorage !== "undefined";
}

export function getDemoSessionId() {
  if (!hasBrowserStorage()) return "server-session";

  const key = "navaxi.demo.session.v1";
  const existing = window.localStorage.getItem(key);

  if (existing) return existing;

  const generated =
    typeof crypto !== "undefined" && "randomUUID" in crypto
      ? crypto.randomUUID()
      : `demo-session-${Date.now()}-${Math.random().toString(16).slice(2)}`;

  window.localStorage.setItem(key, generated);
  return generated;
}

export function inferDemoIntent(input: DemoEventInput): DemoIntentCategory {
  const joined = [
    input.event_type,
    input.page,
    input.mode,
    input.journey,
    input.stage,
    input.entity_type,
    JSON.stringify(input.metadata || {}),
  ]
    .join(" ")
    .toLowerCase();

  if (joined.includes("luxury") || joined.includes("premium") || joined.includes("villa")) {
    return "luxury_search";
  }

  if (joined.includes("investment") || joined.includes("invest")) {
    return "investment_search";
  }

  if (joined.includes("rent") || joined.includes("rental") || joined.includes("pg")) {
    return "rental_search";
  }

  if (joined.includes("lead")) {
    return "lead_management";
  }

  if (joined.includes("admin") || joined.includes("export") || joined.includes("import")) {
    return "admin_operations";
  }

  if (joined.includes("fullscreen")) {
    return "fullscreen_workspace";
  }

  if (joined.includes("listing") || joined.includes("save") || joined.includes("post")) {
    return "sell_property";
  }

  if (joined.includes("browse") || joined.includes("property_opened") || joined.includes("city")) {
    return "browse_general";
  }

  if (joined.includes("service")) {
    return "service_discovery";
  }

  return "unknown";
}

export function inferIntentStrength(input: DemoEventInput) {
  const eventType = input.event_type.toLowerCase();

  if (
    eventType.includes("saved") ||
    eventType.includes("shared") ||
    eventType.includes("exported") ||
    eventType.includes("imported")
  ) {
    return 0.9;
  }

  if (
    eventType.includes("opened") ||
    eventType.includes("selected") ||
    eventType.includes("review")
  ) {
    return 0.7;
  }

  if (eventType.includes("page")) {
    return 0.4;
  }

  return 0.5;
}

export async function saveDemoEvent(input: DemoEventInput) {
  const supabase = getSupabaseBrowserClient();

  const inferredIntent = input.intent_category || inferDemoIntent(input);
  const inferredStrength =
    typeof input.intent_strength === "number"
      ? input.intent_strength
      : inferIntentStrength(input);

  const row = {
    session_id: getDemoSessionId(),
    actor_role: input.actor_role || "unknown",
    actor_name: input.actor_name || null,
    event_type: input.event_type,
    page: input.page || null,
    mode: input.mode || null,
    journey: input.journey || null,
    stage: input.stage || null,
    entity_type: input.entity_type || null,
    entity_id: input.entity_id || null,
    intent_category: inferredIntent,
    intent_strength: inferredStrength,
    metadata: {
      ...(input.metadata || {}),
      userAgent:
        typeof navigator !== "undefined" ? navigator.userAgent.slice(0, 180) : "unknown",
      recordedAt: new Date().toISOString(),
    },
  };

  const { data, error } = await supabase
    .from("demo_events")
    .insert(row)
    .select("*")
    .single();

  if (error) {
    console.warn(
      "[demoEventStore] Demo event save failed; continuing without remote event log.",
      error.message
    );

    return null as unknown as DemoEventRow;
  }

  return data as DemoEventRow;
}

export async function fetchDemoEvents(limit = 500) {
  const supabase = getSupabaseBrowserClient();

  const { data, error } = await supabase
    .from("demo_events")
    .select("*")
    .order("created_at", { ascending: false })
    .limit(limit);

  if (error) {
    throw new Error(error.message);
  }

  return (data || []) as DemoEventRow[];
}

export function summarizeDemoEvents(events: DemoEventRow[]) {
  const byType = new Map<string, number>();
  const byIntent = new Map<string, number>();
  const byPage = new Map<string, number>();
  const byJourney = new Map<string, number>();

  for (const event of events) {
    byType.set(event.event_type, (byType.get(event.event_type) || 0) + 1);

    if (event.intent_category) {
      byIntent.set(event.intent_category, (byIntent.get(event.intent_category) || 0) + 1);
    }

    if (event.page) {
      byPage.set(event.page, (byPage.get(event.page) || 0) + 1);
    }

    if (event.journey) {
      byJourney.set(event.journey, (byJourney.get(event.journey) || 0) + 1);
    }
  }

  const toSortedArray = (map: Map<string, number>) =>
    Array.from(map.entries())
      .map(([name, count]) => ({ name, count }))
      .sort((a, b) => b.count - a.count);

  return {
    totalEvents: events.length,
    uniqueSessions: new Set(events.map((event) => event.session_id).filter(Boolean)).size,
    byType: toSortedArray(byType),
    byIntent: toSortedArray(byIntent),
    byPage: toSortedArray(byPage),
    byJourney: toSortedArray(byJourney),
  };
}


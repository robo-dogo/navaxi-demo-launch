import { createClient } from "@supabase/supabase-js";

export type CentralDemoLead = {
  id: string;
  created_at: string;
  updated_at: string | null;
  customer_name: string | null;
  phone: string | null;
  requirement: string | null;
  budget: string | null;
  preferred_location: string | null;
  assigned_to: string | null;
  status: string;
  source: string;
  notes: string | null;
  payload: Record<string, unknown>;
};

export const demoLeadStatuses = [
  "Raw",
  "Needs Review",
  "Needs Verification",
  "Contacted",
  "Converted To Listing",
  "Archived / Rejected",
] as const;

export type DemoLeadStatus = (typeof demoLeadStatuses)[number];

export type DemoLeadInput = {
  customer_name?: string;
  phone?: string;
  requirement?: string;
  budget?: string;
  preferred_location?: string;
  assigned_to?: string;
  status?: string;
  source?: string;
  notes?: string;
  payload?: Record<string, unknown>;
};

function getSupabaseEnv() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const publishableKey =
    process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY ||
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

  if (!url || !publishableKey) {
    throw new Error(
      "Missing Supabase environment variables. Check .env.local, then restart npm run dev."
    );
  }

  return { url, publishableKey };
}

function getSupabaseBrowserClient() {
  const { url, publishableKey } = getSupabaseEnv();
  return createClient(url, publishableKey);
}

function cleanString(value: unknown) {
  if (typeof value !== "string") return null;
  const trimmed = value.trim();
  return trimmed.length > 0 ? trimmed : null;
}

function normalizeLeadStatus(value: unknown): DemoLeadStatus {
  const normalized = cleanString(value)?.toLowerCase();

  if (!normalized) return "Raw";
  if (normalized === "raw") return "Raw";
  if (normalized === "needs review" || normalized === "review") {
    return "Needs Review";
  }
  if (normalized === "needs verification" || normalized === "verification") {
    return "Needs Verification";
  }
  if (normalized === "contacted") return "Contacted";
  if (normalized === "converted to listing" || normalized === "converted") {
    return "Converted To Listing";
  }
  if (
    normalized === "archived / rejected" ||
    normalized === "archived" ||
    normalized === "rejected" ||
    normalized === "closed"
  ) {
    return "Archived / Rejected";
  }

  return "Raw";
}

function leadInputToRow(input: DemoLeadInput) {
  const payload = input.payload || {};

  return {
    customer_name: cleanString(input.customer_name),
    phone: cleanString(input.phone),
    requirement: cleanString(input.requirement),
    budget: cleanString(input.budget),
    preferred_location: cleanString(input.preferred_location),
    assigned_to: cleanString(input.assigned_to),
    status: normalizeLeadStatus(input.status),
    source: cleanString(input.source) || "admin_input",
    notes: cleanString(input.notes),
    payload: {
      ...payload,
      importedAt: new Date().toISOString(),
    },
  };
}

export async function fetchCentralDemoLeads(limit = 300) {
  const supabase = getSupabaseBrowserClient();

  const { data, error } = await supabase
    .from("demo_leads")
    .select("*")
    .order("created_at", { ascending: false })
    .limit(limit);

  if (error) {
    throw new Error(error.message);
  }

  return (data || []) as CentralDemoLead[];
}

export async function saveCentralDemoLead(input: DemoLeadInput) {
  const supabase = getSupabaseBrowserClient();

  const { data, error } = await supabase
    .from("demo_leads")
    .insert(leadInputToRow(input))
    .select("*")
    .single();

  if (error) {
    throw new Error(error.message);
  }

  return data as CentralDemoLead;
}

export async function updateCentralDemoLead(id: string, input: DemoLeadInput) {
  const supabase = getSupabaseBrowserClient();

  const { data, error } = await supabase
    .from("demo_leads")
    .update(leadInputToRow(input))
    .eq("id", id)
    .select("*")
    .single();

  if (error) {
    throw new Error(error.message);
  }

  return data as CentralDemoLead;
}

export function normalizeImportedLeads(input: unknown) {
  if (Array.isArray(input)) return input;

  if (input && typeof input === "object") {
    const objectInput = input as Record<string, unknown>;

    if (Array.isArray(objectInput.leads)) return objectInput.leads;
    if (Array.isArray(objectInput.data)) return objectInput.data;
    if (Array.isArray(objectInput.items)) return objectInput.items;
  }

  return [];
}

export async function importCentralDemoLeads(input: unknown) {
  const supabase = getSupabaseBrowserClient();
  const items = normalizeImportedLeads(input);

  if (items.length === 0) {
    throw new Error("No lead array found in imported JSON.");
  }

  const rows = items.map((item) => {
    const payload =
      item && typeof item === "object"
        ? (item as Record<string, unknown>)
        : { value: item };

    const payloadRecord = payload as Record<string, unknown>;

    

    return leadInputToRow({
      customer_name: cleanString(payloadRecord["customer_name"]) || cleanString(payloadRecord["name"]) || "",
      phone: cleanString(payloadRecord["phone"]) || cleanString(payloadRecord["contact"]) || "",
      requirement: cleanString(payloadRecord["requirement"]) || cleanString(payloadRecord["need"]) || "",
      budget: cleanString(payloadRecord["budget"]) || "",
      preferred_location:
        cleanString(payloadRecord["preferred_location"]) ||
        cleanString(payloadRecord["location"]) ||
        cleanString(payloadRecord["area"]) ||
        "",
      assigned_to:
        cleanString(payloadRecord["assigned_to"]) ||
        cleanString(payloadRecord["assignedConsultant"]) ||
        cleanString(payloadRecord["agent"]) ||
        "",
      status: cleanString(payloadRecord["status"]) || "new",
      source: cleanString(payloadRecord["source"]) || "bulk_import",
      notes: cleanString(payloadRecord["notes"]) || "",
      payload,
    });
  });

  const { data, error } = await supabase
    .from("demo_leads")
    .insert(rows)
    .select("*");

  if (error) {
    throw new Error(error.message);
  }

  return (data || []) as CentralDemoLead[];
}




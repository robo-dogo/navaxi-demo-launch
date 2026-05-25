import type { User } from "@supabase/supabase-js";
import { getSupabaseBrowserClient } from "@/lib/supabaseBrowserClient";

export type AccountIntent =
  | "find_property"
  | "list_property"
  | "get_work_done"
  | "offer_services"
  | "join_consultant"
  | "build_project";

export type AccountCapability = "admin" | "consultant" | "listing_manager" | "lead_reviewer";

export type AccountConsultantStatus = "none" | "requested" | "active";

export type AccountProfile = {
  id: string;
  auth_user_id: string;
  full_name: string;
  email: string;
  phone: string;
  active_intent: AccountIntent;
  intents: AccountIntent[];
  capabilities: AccountCapability[];
  is_admin: boolean;
  consultant_status: AccountConsultantStatus;
  created_at: string;
  updated_at: string;
};

export type AccountProfileInput = {
  full_name: string;
  email: string;
  phone: string;
  active_intent: AccountIntent;
  intents: AccountIntent[];
  capabilities?: AccountCapability[];
  is_admin?: boolean;
  consultant_status?: AccountConsultantStatus;
};

function normalizeProfileRow(row: Record<string, unknown>): AccountProfile {
  const intents = Array.isArray(row.intents) ? (row.intents as AccountIntent[]) : [];
  const capabilities = Array.isArray(row.capabilities)
    ? (row.capabilities as AccountCapability[])
    : [];

  return {
    id: String(row.id || ""),
    auth_user_id: String(row.auth_user_id || ""),
    full_name: String(row.full_name || ""),
    email: String(row.email || ""),
    phone: String(row.phone || ""),
    active_intent: String(row.active_intent || "find_property") as AccountIntent,
    intents,
    capabilities,
    is_admin: Boolean(row.is_admin),
    consultant_status: String(row.consultant_status || "none") as AccountConsultantStatus,
    created_at: String(row.created_at || ""),
    updated_at: String(row.updated_at || ""),
  };
}

function asIntentSet(intents: AccountIntent[]) {
  return Array.from(new Set(intents));
}

export async function getCurrentAuthUser() {
  const supabase = getSupabaseBrowserClient();
  const { data, error } = await supabase.auth.getUser();

  if (error) {
    throw error;
  }

  return data.user;
}

export async function getCurrentSessionUser() {
  const supabase = getSupabaseBrowserClient();
  const { data, error } = await supabase.auth.getSession();

  if (error) {
    throw error;
  }

  return data.session?.user || null;
}

export async function createAccountWithEmail(input: {
  email: string;
  password: string;
  fullName: string;
  phone: string;
  emailRedirectTo?: string;
}) {
  const supabase = getSupabaseBrowserClient();
  const { data, error } = await supabase.auth.signUp({
    email: input.email,
    password: input.password,
    options: {
      emailRedirectTo: input.emailRedirectTo,
      data: {
        full_name: input.fullName,
        phone: input.phone,
      },
    },
  });

  if (error) {
    throw error;
  }

  return data;
}

export async function signInWithEmail(input: { email: string; password: string }) {
  const supabase = getSupabaseBrowserClient();
  const { data, error } = await supabase.auth.signInWithPassword({
    email: input.email,
    password: input.password,
  });

  if (error) {
    throw error;
  }

  return data;
}

export async function requestPasswordResetForEmail(input: {
  email: string;
  redirectTo?: string;
}) {
  const supabase = getSupabaseBrowserClient();
  const { data, error } = await supabase.auth.resetPasswordForEmail(input.email, {
    redirectTo: input.redirectTo,
  });

  if (error) {
    throw error;
  }

  return data;
}

export async function signOutAccount() {
  const supabase = getSupabaseBrowserClient();
  const { error } = await supabase.auth.signOut();

  if (error) {
    throw error;
  }
}

export async function upsertProfileForUser(user: User, input: AccountProfileInput) {
  const supabase = getSupabaseBrowserClient();
  const intents = asIntentSet(input.intents.length ? input.intents : [input.active_intent]);
  const capabilities = Array.isArray(input.capabilities) ? input.capabilities : [];

  const payload = {
    auth_user_id: user.id,
    full_name: input.full_name,
    email: input.email,
    phone: input.phone,
    active_intent: input.active_intent,
    intents,
    capabilities,
    is_admin: Boolean(input.is_admin || capabilities.includes("admin")),
    consultant_status: input.consultant_status || "none",
    updated_at: new Date().toISOString(),
  };

  const { data, error } = await supabase
    .from("profiles")
    .upsert(payload, { onConflict: "auth_user_id" })
    .select("*")
    .single();

  if (error) {
    throw error;
  }

  return normalizeProfileRow((data || {}) as Record<string, unknown>);
}

export async function getProfileByUserId(authUserId: string) {
  const supabase = getSupabaseBrowserClient();
  const { data, error } = await supabase
    .from("profiles")
    .select("*")
    .eq("auth_user_id", authUserId)
    .maybeSingle();

  if (error) {
    throw error;
  }

  if (!data) return null;
  return normalizeProfileRow(data as Record<string, unknown>);
}

export async function addProfileIntent(authUserId: string, intent: AccountIntent) {
  const profile = await getProfileByUserId(authUserId);

  if (!profile) {
    throw new Error("Profile not found for current user.");
  }

  const intents = asIntentSet([...profile.intents, intent]);

  const supabase = getSupabaseBrowserClient();
  const { data, error } = await supabase
    .from("profiles")
    .update({
      active_intent: intent,
      intents,
      consultant_status:
        intent === "join_consultant" && profile.consultant_status === "none"
          ? "requested"
          : profile.consultant_status,
      updated_at: new Date().toISOString(),
    })
    .eq("auth_user_id", authUserId)
    .select("*")
    .single();

  if (error) {
    throw error;
  }

  return normalizeProfileRow((data || {}) as Record<string, unknown>);
}

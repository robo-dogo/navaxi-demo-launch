import { getSupabaseBrowserClient } from "@/lib/supabaseBrowserClient";

export type ListingRow = {
  id: string;
  user_id: string | null;
  submitter_email: string | null;
  title: string | null;
  category: string | null;
  purpose: string | null;
  city: string | null;
  locality: string | null;
  address: string | null;
  pin_code: string | null;
  price: string | null;
  admin_verification_status: string;
  public_demo_visible: boolean;
  listing_status: string;
  listing_snapshot: Record<string, unknown>;
  created_at: string;
  updated_at: string;
};

export async function saveListing(input: {
  userId?: string | null;
  submitterEmail?: string | null;
  title?: string | null;
  category?: string | null;
  purpose?: string | null;
  city?: string | null;
  locality?: string | null;
  address?: string | null;
  pinCode?: string | null;
  price?: string | null;
  snapshot: Record<string, unknown>;
}) {
  const supabase = getSupabaseBrowserClient();

  const payload = {
    user_id: input.userId || null,
    submitter_email: input.submitterEmail || null,
    title: input.title || null,
    category: input.category || null,
    purpose: input.purpose || null,
    city: input.city || null,
    locality: input.locality || null,
    address: input.address || null,
    pin_code: input.pinCode || null,
    price: input.price || null,
    listing_snapshot: input.snapshot,
    admin_verification_status: "pending",
    listing_status: "submitted",
    public_demo_visible: true,
  };

  const { data, error } = await supabase
    .from("listings")
    .insert(payload)
    .select("*")
    .single();

  if (error) {
    throw error;
  }

  return data as ListingRow;
}

export async function getListing(id: string) {
  const supabase = getSupabaseBrowserClient();
  const { data, error } = await supabase
    .from("listings")
    .select("*")
    .eq("id", id)
    .single();

  if (error) {
    throw error;
  }

  return data as ListingRow;
}

export async function updateListing(id: string, input: {
  userId?: string | null;
  submitterEmail?: string | null;
  title?: string | null;
  category?: string | null;
  purpose?: string | null;
  city?: string | null;
  locality?: string | null;
  address?: string | null;
  pinCode?: string | null;
  price?: string | null;
  snapshot: Record<string, unknown>;
}) {
  const supabase = getSupabaseBrowserClient();

  const payload = {
    user_id: input.userId || null,
    submitter_email: input.submitterEmail || null,
    title: input.title || null,
    category: input.category || null,
    purpose: input.purpose || null,
    city: input.city || null,
    locality: input.locality || null,
    address: input.address || null,
    pin_code: input.pinCode || null,
    price: input.price || null,
    listing_snapshot: input.snapshot,
    admin_verification_status: "pending",
    listing_status: "submitted",
    updated_at: new Date().toISOString(),
  };

  const { data, error } = await supabase
    .from("listings")
    .update(payload)
    .eq("id", id)
    .select("*")
    .single();

  if (error) {
    throw error;
  }

  return data as ListingRow;
}

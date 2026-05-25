-- supabase_listings_setup.sql
-- Run this in your Supabase SQL Editor

create table if not exists public.listings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid nullable references auth.users(id) on delete set null,
  submitter_email text nullable,
  title text nullable,
  category text nullable,
  purpose text nullable,
  city text nullable,
  locality text nullable,
  address text nullable,
  pin_code text nullable,
  price text nullable,
  admin_verification_status text not null default 'pending',
  public_demo_visible boolean not null default true,
  listing_status text not null default 'submitted',
  listing_snapshot jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- RLS
alter table public.listings enable row level security;

-- Policy: Authenticated users can insert listings where auth.uid() = user_id OR user_id IS NULL
drop policy if exists "listings_insert_own" on public.listings;
create policy "listings_insert_own"
  on public.listings
  for insert
  with check (auth.uid() = user_id or user_id is null);

-- Policy: Authenticated users can select their own listings
drop policy if exists "listings_select_own" on public.listings;
create policy "listings_select_own"
  on public.listings
  for select
  using (auth.uid() = user_id);

-- Policy: Public can select public_demo_visible listings
drop policy if exists "listings_select_public" on public.listings;
create policy "listings_select_public"
  on public.listings
  for select
  using (public_demo_visible = true);

-- Policy: Authenticated users can update their own listings
drop policy if exists "listings_update_own" on public.listings;
create policy "listings_update_own"
  on public.listings
  for update
  using (auth.uid() = user_id);

-- Policy: Authenticated users can delete their own listings
drop policy if exists "listings_delete_own" on public.listings;
create policy "listings_delete_own"
  on public.listings
  for delete
  using (auth.uid() = user_id);

-- If Supabase still reports schema cache issues after running this SQL, run:
-- select pg_notify('pgrst', 'reload schema');

# Navaxi Demo Launch

## Supabase Auth foundation

This project uses Supabase Auth for account creation and sign-in.

Required environment variables:

- `NEXT_PUBLIC_SUPABASE_URL`
- `NEXT_PUBLIC_SUPABASE_ANON_KEY`
- `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` (optional alias fallback)
- `SUPABASE_SERVICE_ROLE_KEY` (server/admin only, never expose in client)

Copy `.env.example` to `.env.local`, set values, then restart dev/build.

## Supabase Auth redirect URL setup

This app uses `/auth/callback` for email confirmation and password reset return flow.

In Supabase Dashboard → Authentication → URL Configuration, configure both site URL and redirect URLs.

Recommended local setup:

- Site URL: `http://localhost:3000`
- Redirect URL: `http://localhost:3000/auth/callback`

Recommended deployed setup (for later, e.g. Vercel):

- Site URL: `https://YOUR-PRODUCTION-DOMAIN`
- Redirect URL: `https://YOUR-PRODUCTION-DOMAIN/auth/callback`

If you use preview deployments, also add each preview domain callback URL.

## One human account model

The account system uses one stable human account with flexible intents. It does not split users into permanent buyer/seller/agent account types.

Intent examples:

- `find_property`
- `list_property`
- `get_work_done`
- `offer_services`
- `join_consultant`
- `build_project`

Admin is represented as a capability (`admin`) in profile data, not a separate account type.

## Profile schema setup

Run `supabase_profiles_setup.sql` in Supabase SQL editor before using account profile features.

It creates `public.profiles` with fields:

- `id`
- `auth_user_id`
- `full_name`
- `email`
- `phone`
- `active_intent`
- `intents`
- `capabilities`
- `is_admin`
- `consultant_status`
- `created_at`
- `updated_at`

and applies row-level security policies so users can only read/update their own profile.

## TODO if Supabase is not configured yet

- Create a Supabase project
- Enable email/password provider in Supabase Auth
- Add env vars in `.env.local`
- Run `supabase_profiles_setup.sql`
- Rebuild with `npm run build`

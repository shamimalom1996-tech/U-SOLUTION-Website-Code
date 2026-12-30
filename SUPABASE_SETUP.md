# Supabase setup — U SOLUTION

This repository now includes the first database migration:
- `supabase/migrations/0001_initial_schema.sql`

## What this creates
- User profiles linked to Supabase Auth.
- Nine service categories.
- A services directory with moderation states: pending, published, rejected.
- Row Level Security (RLS): public visitors can read published services; signed-in users can submit pending entries; only admins can moderate.
- A protected admin role. Ordinary users cannot grant themselves admin access.

## Setup (requires the project owner's Supabase account)
1. Create a Supabase project at https://supabase.com/dashboard.
2. Open **SQL Editor**, create a new query, paste the complete contents of `supabase/migrations/0001_initial_schema.sql`, and run it.
3. In **Project Settings → API**, copy the Project URL and the publishable (or legacy anon) key. These are intended for browser use when protected by RLS.
4. Do not share or place the `service_role` / secret key in website code or chat.
5. Register the owner's account once. In Supabase SQL Editor, find that account's UUID in Authentication → Users, then run the commented admin-promotion statement at the bottom of the migration with that UUID.

## Important
The SQL schema is prepared, but it is not yet connected to the live website. Front-end integration and end-to-end tests require the project URL and publishable/anon key from the owner. No Supabase project or credentials are created by this repository commit.

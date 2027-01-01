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

## Website connection (front-end code added)
The search page now checks the central Supabase `services` table for published records before showing the local JSON/device records. To activate that connection:

1. Run the migration above in the Supabase SQL Editor.
2. In the repository root, copy `supabase-config.example.js` to a new file named `supabase-config.js`.
3. In `supabase-config.js`, replace the placeholder with the project's **Publishable key** (or legacy **anon public** key). The project URL is already filled in.
4. Commit the new `supabase-config.js` file. It is safe to publish only the publishable/anon key when the RLS policies in this migration are active. Never use a service_role/secret key.
5. Wait for GitHub Pages to redeploy, then test a search for a published service.

The website code is prepared for the central directory, but the database is not confirmed active until the migration is run and the browser config is added. User accounts, profile screens, and admin moderation UI are still separate future work.

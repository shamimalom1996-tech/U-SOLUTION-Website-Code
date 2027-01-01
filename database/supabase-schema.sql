-- U SOLUTION central database (Supabase / PostgreSQL)
-- Run this in Supabase SQL Editor after creating a project.
create extension if not exists pgcrypto;

create table if not exists public.service_entries (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 2 and 180),
  category text not null,
  description text not null check (char_length(description) between 2 and 12000),
  keywords text[] not null default '{}',
  source_url text,
  status text not null default 'draft' check (status in ('draft','published','archived')),
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.admin_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'admin' check (role = 'admin'),
  created_at timestamptz not null default now()
);

create index if not exists service_entries_status_idx on public.service_entries(status);
create index if not exists service_entries_category_idx on public.service_entries(category);
create index if not exists service_entries_search_idx on public.service_entries using gin (
  to_tsvector('simple', coalesce(title,'') || ' ' || coalesce(description,'') || ' ' || array_to_string(keywords,' '))
);

create or replace function public.set_service_entries_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists service_entries_updated_at on public.service_entries;
create trigger service_entries_updated_at before update on public.service_entries
for each row execute function public.set_service_entries_updated_at();

alter table public.service_entries enable row level security;
alter table public.admin_profiles enable row level security;

drop policy if exists "Anyone can read published entries" on public.service_entries;
create policy "Anyone can read published entries"
on public.service_entries for select
using (status = 'published');

drop policy if exists "Admins can read all entries" on public.service_entries;
create policy "Admins can read all entries"
on public.service_entries for select to authenticated
using (exists (select 1 from public.admin_profiles p where p.user_id = auth.uid()));

drop policy if exists "Admins can add entries" on public.service_entries;
create policy "Admins can add entries"
on public.service_entries for insert to authenticated
with check (exists (select 1 from public.admin_profiles p where p.user_id = auth.uid()) and (created_by is null or created_by = auth.uid()));

drop policy if exists "Admins can edit entries" on public.service_entries;
create policy "Admins can edit entries"
on public.service_entries for update to authenticated
using (exists (select 1 from public.admin_profiles p where p.user_id = auth.uid()))
with check (exists (select 1 from public.admin_profiles p where p.user_id = auth.uid()));

drop policy if exists "Admins can delete entries" on public.service_entries;
create policy "Admins can delete entries"
on public.service_entries for delete to authenticated
using (exists (select 1 from public.admin_profiles p where p.user_id = auth.uid()));

-- Admins can read only their own admin profile row.
drop policy if exists "Admins can read own profile" on public.admin_profiles;
create policy "Admins can read own profile"
on public.admin_profiles for select to authenticated
using (user_id = auth.uid());

-- IMPORTANT:
-- Never put the Supabase service_role key in website code.
-- Create your account in Supabase Authentication first. Then, as project owner,
-- add your own Auth user UUID to admin_profiles using the SQL shown in SETUP-BN.md.

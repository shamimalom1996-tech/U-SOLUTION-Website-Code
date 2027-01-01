-- U SOLUTION: initial Supabase database schema
-- Run this file in Supabase Dashboard -> SQL Editor.
-- Safe defaults: public visitors can read published services only.
-- Never put the service_role key in browser code.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  phone text,
  role text not null default 'user' check (role in ('user','admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.service_categories (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name_bn text not null,
  description_bn text,
  created_at timestamptz not null default now()
);

create table if not exists public.services (
  id uuid primary key default gen_random_uuid(),
  category_id uuid not null references public.service_categories(id),
  title text not null,
  description text not null,
  keywords text[] not null default '{}',
  source_url text,
  status text not null default 'pending' check (status in ('pending','published','rejected')),
  submitted_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists services_category_status_idx
  on public.services(category_id, status);
create index if not exists services_search_idx
  on public.services using gin (to_tsvector('simple', coalesce(title,'') || ' ' || coalesce(description,'')));

insert into public.service_categories (slug,name_bn,description_bn) values
 ('service-support','সেবা ও সহায়তা','প্রয়োজনীয় সেবা ও সহায়তার তথ্য'),
 ('health','স্বাস্থ্য','স্বাস্থ্যসচেতনতা ও স্বাস্থ্যসেবার তথ্য'),
 ('education','শিক্ষা','শিক্ষা ও শেখার উপকরণ'),
 ('training-skills','প্রশিক্ষণ ও দক্ষতা','দক্ষতা উন্নয়ন ও প্রশিক্ষণ'),
 ('jobs-career','কাজ ও ক্যারিয়ার','চাকরি ও পেশাগত সুযোগ'),
 ('marketplace','মার্কেটপ্লেস','পণ্য ও সেবার পরিচিতি'),
 ('community','কমিউনিটি','যোগাযোগ ও সহযোগিতা'),
 ('needs-solutions','প্রয়োজন ও সমাধান','প্রয়োজন ও সমাধানের সংযোগ'),
 ('digital-platform','ডিজিটাল প্ল্যাটফর্ম','ডিজিটাল সেবা ও প্রযুক্তি')
on conflict (slug) do nothing;

-- Create a profile automatically when a person registers.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'full_name',''));
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- Admin status is read from the protected profiles table, never from user metadata.
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid()) and p.role = 'admin'
  );
$$;

alter table public.profiles enable row level security;
alter table public.service_categories enable row level security;
alter table public.services enable row level security;

drop policy if exists "Users can read own profile" on public.profiles;
create policy "Users can read own profile"
  on public.profiles for select to authenticated
  using (id = (select auth.uid()) or (select public.is_admin()));

drop policy if exists "Admins can read all profiles" on public.profiles;
create policy "Admins can read all profiles"
  on public.profiles for select to authenticated
  using ((select public.is_admin()));

drop policy if exists "Admins can update profiles" on public.profiles;
create policy "Admins can update profiles"
  on public.profiles for update to authenticated
  using ((select public.is_admin()))
  with check ((select public.is_admin()));

-- Users may update only their own ordinary profile fields; role is not granted.
drop policy if exists "Users can update own profile fields" on public.profiles;
create policy "Users can update own profile fields"
  on public.profiles for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

-- Explicit table grants: do not rely on project-wide default privileges.
revoke all on public.profiles from anon, authenticated;
grant select on public.profiles to authenticated;
grant update (full_name, phone) on public.profiles to authenticated;

drop policy if exists "Categories are publicly readable" on public.service_categories;
create policy "Categories are publicly readable"
  on public.service_categories for select to anon, authenticated
  using (true);

drop policy if exists "Published services are publicly readable" on public.services;
create policy "Published services are publicly readable"
  on public.services for select to anon, authenticated
  using (status = 'published' or (select public.is_admin()));

drop policy if exists "Signed-in users can submit pending services" on public.services;
create policy "Signed-in users can submit pending services"
  on public.services for insert to authenticated
  with check (submitted_by = (select auth.uid()) and status = 'pending');

drop policy if exists "Admins can update services" on public.services;
create policy "Admins can update services"
  on public.services for update to authenticated
  using ((select public.is_admin()))
  with check ((select public.is_admin()));

drop policy if exists "Admins can delete services" on public.services;
create policy "Admins can delete services"
  on public.services for delete to authenticated
  using ((select public.is_admin()));

-- Explicit grants paired with the RLS policies above.
revoke all on public.service_categories from anon, authenticated;
revoke all on public.services from anon, authenticated;
grant select on public.service_categories to anon, authenticated;
grant select on public.services to anon, authenticated;
grant insert on public.services to authenticated;
grant update, delete on public.services to authenticated;

-- After the owner registers once, promote that account manually in SQL Editor:
-- update public.profiles set role = 'admin' where id = 'AUTH_USER_UUID';
-- Do not expose the Supabase service_role key in website JavaScript.

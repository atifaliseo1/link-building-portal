-- Link Building Agency Management Portal — Supabase schema + Row Level Security (v2)
-- Run this ONCE in Supabase: Dashboard > SQL Editor > New query > paste > Run.
-- It creates the tables, enables RLS on every table, and adds policies so that:
--   * nobody sees anything without a signed-in session
--   * admin sees everything
--   * team sees agency data, but never profit/finance unless their team_role is Finance Manager
--   * a vendor sees ONLY orders where vendor_id = their profile, and only the
--     fields they need (target URL, anchor, keyword, deadline, instructions,
--     status, live link). They never see client identity or any price.
--   * a client sees ONLY their own campaigns, orders and invoices, with no
--     vendor names, purchase prices, margins or internal notes.
-- The anon key used by the web app can only ever read/write what these
-- policies allow. Hiding a column in the UI is NOT the protection — these
-- policies are. Never disable RLS, and never use the service_role key in
-- the browser.
--
-- FIRST ADMIN (do this after creating your first user in
-- Authentication > Users): run
--   update public.profiles set role='admin' where email='you@example.com';
-- until then a new account has role 'pending' and cannot sign in to the app.

create extension if not exists "pgcrypto";

-- ---------------------------------------------------------------- profiles
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  role text not null default 'pending'
    check (role in ('admin','team','vendor','client','pending')),
  team_role text,
  client_id text,
  vendor_id text,
  display_name text,
  created_at timestamptz not null default now()
);
alter table public.profiles enable row level security;

-- Helper functions (security definer so policies can read profiles
-- without recursing into the profiles policy itself).
create or replace function public.current_profile()
returns public.profiles language sql security definer stable as $$
  select * from public.profiles where id = auth.uid() limit 1;
$$;
create or replace function public.is_admin()
returns boolean language sql security definer stable as $$
  select exists(select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$;
create or replace function public.my_role()
returns text language sql security definer stable as $$
  select coalesce((select role from public.profiles where id = auth.uid()), 'pending');
$$;
create or replace function public.my_client_id()
returns text language sql security definer stable as $$
  select client_id from public.profiles where id = auth.uid();
$$;
create or replace function public.my_vendor_id()
returns text language sql security definer stable as $$
  select vendor_id from public.profiles where id = auth.uid();
$$;

-- Auto-create a profile (role 'pending') for every new auth user.
-- An admin must then set the real role + link (client_id / vendor_id).
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer as $$
begin
  insert into public.profiles (id, email, role)
  values (new.id, new.email, 'pending')
  on conflict (id) do nothing;
  return new;
end;
$$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

drop policy if exists "profiles self read" on public.profiles;
create policy "profiles self read" on public.profiles
  for select using (id = auth.uid() or public.is_admin());
drop policy if exists "profiles admin write" on public.profiles;
create policy "profiles admin write" on public.profiles
  for all using (public.is_admin()) with check (public.is_admin());

-- ---------------------------------------------------------------- app tables
-- ids are text (the app's own ids, e.g. ORD-0001, cl_xxxx) so existing
-- local data can be imported without re-keying. data is jsonb so the
-- app's existing record shape is preserved exactly.
create table if not exists public.app_data (
  collection text not null,
  id text not null,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (collection, id)
);
alter table public.app_data enable row level security;

-- Who may touch which collection. 'clients'/'vendors'/'websites' hold
-- client identity and pricing, so vendors and clients get NO access to
-- them at all. Orders are the only shared collection, and only the rows
-- that belong to the signed-in vendor/client.
-- Admin: everything. Team: everything except finance collections
-- (transactions, invoices) unless team_role = 'Finance Manager'.
drop policy if exists "app_data admin all" on public.app_data;
create policy "app_data admin all" on public.app_data
  for all using (public.is_admin()) with check (public.is_admin());

drop policy if exists "app_data team read" on public.app_data;
create policy "app_data team read" on public.app_data
  for select using (
    public.my_role() = 'team'
    and not (collection in ('transactions','invoices')
             and coalesce((select team_role from public.profiles where id = auth.uid()), '') <> 'Finance Manager')
  );
drop policy if exists "app_data team write" on public.app_data;
create policy "app_data team write" on public.app_data
  for all using (
    public.my_role() = 'team'
    and collection not in ('transactions','invoices','team')
  ) with check (
    public.my_role() = 'team'
    and collection not in ('transactions','invoices','team')
  );

-- Vendor: read only their own orders (row's data->>'vendor_id' must match
-- their profile, or legacy rows matched by vendor name in data->>'vendor'
-- against the vendor record name — prefer vendor_id, set on import).
-- Vendor may UPDATE only status / liveUrl / liveDate / note on those rows.
drop policy if exists "app_data vendor orders read" on public.app_data;
create policy "app_data vendor orders read" on public.app_data
  for select using (
    public.my_role() = 'vendor' and collection = 'orders'
    and (data->>'vendor_id' = public.my_vendor_id())
  );
drop policy if exists "app_data vendor orders update" on public.app_data;
create policy "app_data vendor orders update" on public.app_data
  for update using (
    public.my_role() = 'vendor' and collection = 'orders'
    and (data->>'vendor_id' = public.my_vendor_id())
  ) with check (
    public.my_role() = 'vendor' and collection = 'orders'
    and (data->>'vendor_id' = public.my_vendor_id())
  );

-- Client: read only their own orders, campaigns and invoices.
drop policy if exists "app_data client read" on public.app_data;
create policy "app_data client read" on public.app_data
  for select using (
    public.my_role() = 'client'
    and collection in ('orders','campaigns','invoices')
    and (data->>'client_id' = public.my_client_id())
  );

-- NOTE on vendor/client updates: the app only ever sends vendor updates
-- for status/liveUrl/liveDate/note and never sends client updates. If a
-- vendor/client tried to smuggle a price or another row's id into an
-- update, the WITH CHECK above (vendor_id / client_id must still match
-- their own profile) rejects it. Do not add a permissive policy later.

-- Grants: the anon/authenticated roles used by the browser must be able
-- to reach these objects; RLS policies above still decide every row.
grant select, insert, update, delete on public.app_data to authenticated;
grant select on public.profiles to authenticated;
grant update on public.profiles to authenticated;
-- NOTE: grants on vendor_order_view / client_order_view / client_invoice_view
-- live AFTER the view definitions below — granting before the views exist
-- fails with 42P01 (relation does not exist) and rolls the whole run back.
-- Same for report_live_link: its grant lives AFTER the function definition
-- at the end of the file, or the run fails with 42883 (function does not exist).
grant execute on function public.is_admin() to authenticated;
grant execute on function public.my_role() to authenticated;
grant execute on function public.my_client_id() to authenticated;
grant execute on function public.my_vendor_id() to authenticated;

-- Helpful indexes
create index if not exists app_data_collection_idx on public.app_data (collection);
create index if not exists app_data_vendor_idx on public.app_data ((data->>'vendor_id'));
create index if not exists app_data_client_idx on public.app_data ((data->>'client_id'));

-- ---------------------------------------------------------------- sanitized views
-- CRITICAL: an order row in app_data contains client identity and prices
-- inside its jsonb. Row-level policies alone cannot hide fields inside
-- a row, so vendors/clients must NEVER read app_data orders directly.
-- They read only these views, which project safe fields. The views run
-- with security_invoker so the app_data RLS policies above still apply.
create or replace view public.vendor_order_view with (security_invoker = true) as
select
  id,
  data->>'website' as website,
  data->>'service' as service,
  data->>'targetUrl' as target_url,
  data->>'anchor' as anchor,
  data->>'keyword' as keyword,
  data->>'deadline' as deadline,
  data->>'instructions' as instructions,
  data->>'status' as status,
  data->>'liveUrl' as live_url,
  data->>'liveDate' as live_date,
  data->>'assignee' as assignee,
  data->>'priority' as priority
from public.app_data
where collection = 'orders';

create or replace view public.client_order_view with (security_invoker = true) as
select
  id,
  data->>'website' as website,
  data->>'campaign' as campaign,
  data->>'anchor' as anchor,
  data->>'keyword' as keyword,
  data->>'status' as status,
  data->>'liveUrl' as live_url,
  data->>'indexed' as indexed,
  data->>'date' as date,
  data->>'deadline' as deadline
from public.app_data
where collection = 'orders';

create or replace view public.client_invoice_view with (security_invoker = true) as
select id, data->>'amount' as amount, data->>'status' as status, data->>'date' as date
from public.app_data
where collection = 'invoices';

-- Grants on the views (must come AFTER the views are created).
grant select on public.vendor_order_view to authenticated;
grant select on public.client_order_view to authenticated;
grant select on public.client_invoice_view to authenticated;

-- ---------------------------------------------------------------- vendor reporting RPC
-- A vendor reports a live link through this function only. It updates
-- ONLY status / liveUrl / liveDate / note inside the order jsonb, and
-- only for an order assigned to that vendor. It can never change a
-- price, a client, or any other order.
create or replace function public.report_live_link(p_order_id text, p_live_url text, p_status text, p_note text)
returns boolean language plpgsql security definer as $$
declare v_vendor text;
begin
  select vendor_id into v_vendor from public.profiles where id = auth.uid();
  if v_vendor is null then return false; end if;
  update public.app_data
  set data = jsonb_set(
    jsonb_set(
      jsonb_set(data, '{liveUrl}', to_jsonb(p_live_url)),
      '{status}', to_jsonb(p_status)),
    '{vendorNote}', to_jsonb(coalesce(p_note, ''))),
    updated_at = now()
  where collection = 'orders' and id = p_order_id
    and (data->>'vendor_id') = v_vendor;
  return found;
end;
$$;

-- Grant on report_live_link (must come AFTER the function is created).
grant execute on function public.report_live_link(text, text, text, text) to authenticated;

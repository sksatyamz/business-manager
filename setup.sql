-- Run this once in Supabase: SQL Editor -> New query -> paste -> Run

create table if not exists agencies (
  owner_id uuid primary key references auth.users on delete cascade,
  data jsonb not null,
  updated_at timestamptz not null default now()
);
alter table agencies enable row level security;
create policy "owner reads and writes own row" on agencies
  for all using (auth.uid() = owner_id) with check (auth.uid() = owner_id);

create table if not exists customer_pages (
  token text primary key,
  owner_id uuid not null references auth.users on delete cascade,
  payload jsonb not null,
  updated_at timestamptz not null default now()
);
create index if not exists customer_pages_owner on customer_pages(owner_id);
alter table customer_pages enable row level security;
create policy "owner manages own customer pages" on customer_pages
  for all using (auth.uid() = owner_id) with check (auth.uid() = owner_id);

-- Customers open their page with a secret token. They can only fetch the one page
-- that matches the token; they cannot list or search any other data.
create or replace function get_customer_page(p_token text)
returns jsonb language sql security definer set search_path = public as $$
  select payload from customer_pages where token = p_token
$$;
grant execute on function get_customer_page(text) to anon, authenticated;

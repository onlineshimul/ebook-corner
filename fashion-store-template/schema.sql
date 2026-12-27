-- Run this SQL in the SQL Editor of a NEW Supabase project for each client.
create extension if not exists pgcrypto;
create table if not exists public.categories (
 id uuid primary key default gen_random_uuid(),
 name text not null unique,
 created_at timestamptz not null default now()
);
create table if not exists public.products (
 id uuid primary key default gen_random_uuid(),
 name text not null,
 description text,
 price numeric(12,2) not null default 0 check(price >= 0),
 old_price numeric(12,2),
 image_url text,
 category_id uuid references public.categories(id) on delete set null,
 active boolean not null default true,
 created_at timestamptz not null default now()
);
create table if not exists public.orders (
 id bigint generated always as identity primary key,
 customer_name text not null,
 phone text not null,
 address text not null,
 payment_method text not null default 'Cash on Delivery',
 items jsonb not null,
 total numeric(12,2) not null check(total >= 0),
 status text not null default 'pending',
 created_at timestamptz not null default now()
);
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.orders enable row level security;
-- Public storefront can read categories and active products.
create policy "Public can read categories" on public.categories for select using (true);
create policy "Public can read active products" on public.products for select using (active = true);
-- Authenticated store admin can manage catalog.
create policy "Admin can manage categories" on public.categories for all to authenticated using (true) with check (true);
create policy "Admin can manage products" on public.products for all to authenticated using (true) with check (true);
-- Customers can submit orders; only authenticated admins can read/update them.
create policy "Public can place orders" on public.orders for insert with check (true);
create policy "Admin can read orders" on public.orders for select to authenticated using (true);
create policy "Admin can update orders" on public.orders for update to authenticated using (true) with check (true);
grant select on public.categories, public.products to anon, authenticated;
grant insert on public.orders to anon, authenticated;
grant select, update on public.orders to authenticated;
grant insert, update, delete on public.categories, public.products to authenticated;

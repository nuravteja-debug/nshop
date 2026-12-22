-- NShop Supabase Schema & Seed Data
-- Run this in your Supabase SQL Editor to enable live database & auth sync.

create extension if not exists "pgcrypto";

-- 1. Profiles
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email text not null,
  tier text not null default 'TIER 1',
  shipping_address text not null default '742 Valencia St, Apt 4B, San Francisco, CA 94110',
  payment_summary text not null default 'Apple Pay ·••• 4242',
  wallet_balance numeric(10, 2) not null default 620.00,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
create policy "Users can view own profile" on public.profiles
  for select using (auth.uid() = id);
create policy "Users can upsert own profile" on public.profiles
  for all using (auth.uid() = id) with check (auth.uid() = id);

-- 2. Products
create table if not exists public.products (
  id text primary key,
  sku text not null,
  name text not null,
  subtitle text not null,
  category text not null,
  default_colorway text not null,
  price numeric(10, 2) not null,
  rating numeric(3, 2) not null default 4.9,
  review_count int not null default 0,
  image_asset text not null,
  stock_label text not null default 'IN STOCK',
  is_low_stock boolean not null default false,
  sizes text[] not null default '{}',
  materials_description text not null default '',
  shipping_description text not null default ''
);

alter table public.products enable row level security;
create policy "Products are publicly readable" on public.products
  for select using (true);

insert into public.products (
  id, sku, name, subtitle, category, default_colorway, price, rating,
  review_count, image_asset, stock_label, is_low_stock, sizes,
  materials_description, shipping_description
) values
  (
    'runner-01', 'NS-RUN-01', 'Runner 01',
    'Suede & ballistic mesh trail runner', 'footwear', 'Forest / Cream',
    185.00, 4.9, 142, 'assets/images/product_sneaker_forest.jpg',
    'IN STOCK', false, array['US 8','US 8.5','US 9','US 9.5','US 10','US 11'],
    'Water-repellent Italian suede overlays paired with breathable ripstop mesh and a dual-density Vibram outsole.',
    'Complimentary 2-day express courier on orders over $150. Free 30-day returns in original packaging.'
  ),
  (
    'studio-anc', 'NS-AUD-02', 'Studio ANC',
    'Wireless active noise-canceling headphones', 'audio', 'Matte Olive',
    290.00, 4.8, 98, 'assets/images/product_headphones_olive.jpg',
    'IN STOCK', false, array['One Size'],
    'Anodized aluminum yokes, memory-foam lambskin earpads, and custom 40mm beryllium drivers with 42-hour battery life.',
    'Complimentary 2-day express courier on orders over $150. Includes molded felt travel case.'
  ),
  (
    'field-shell', 'NS-OUT-03', 'Field Shell',
    '3-layer seam-sealed technical jacket', 'outerwear', 'Terracotta',
    240.00, 4.9, 64, 'assets/images/product_jacket_terracotta.jpg',
    'LOW STOCK · M', true, array['XS','S','M','L','XL'],
    'Japanese 3-layer recycled nylon ripstop with 20,000mm waterproof membrane and matte AquaGuard zippers.',
    'Complimentary 2-day express courier on orders over $150. Free 30-day returns in original packaging.'
  ),
  (
    'chrono-38', 'NS-TIM-04', 'Chrono 38',
    '38mm brushed steel field chronograph', 'carry', 'Brushed Steel',
    320.00, 4.9, 51, 'assets/images/product_watch_steel.jpg',
    'IN STOCK', false, array['38mm'],
    '316L brushed stainless steel case, anti-reflective sapphire crystal, and Swiss-regulated quartz movement.',
    'Complimentary 2-day express courier with insured signature delivery.'
  )
on conflict (id) do nothing;

-- 3. Wishlists
create table if not exists public.wishlists (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  product_id text not null references public.products(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (user_id, product_id)
);

alter table public.wishlists enable row level security;
create policy "Users manage own wishlist" on public.wishlists
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- 4. Bag Items
create table if not exists public.bag_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  product_id text not null references public.products(id) on delete cascade,
  colorway text not null,
  size text not null,
  quantity int not null default 1 check (quantity > 0),
  created_at timestamptz not null default now(),
  unique (user_id, product_id, colorway, size)
);

alter table public.bag_items enable row level security;
create policy "Users manage own bag" on public.bag_items
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- 5. Orders
create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  order_number text not null,
  status_label text not null default 'CONFIRMED',
  eta_label text not null default 'Arriving in 2 Days',
  total numeric(10, 2) not null,
  product_name text not null,
  variant_label text not null,
  image_asset text not null,
  product_id text not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.orders enable row level security;
create policy "Users manage own orders" on public.orders
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- 6. Notifications
create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  body text not null,
  time_ago text not null default 'Just now',
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.notifications enable row level security;
create policy "Users manage own notifications" on public.notifications
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- NShop Horology Supabase Schema & 10-Watch Seed Data
-- Run this in your Supabase SQL Editor to enable live database & auth sync.

create extension if not exists "pgcrypto";

-- 1. Profiles
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email text not null,
  phone_number text not null default '',
  city text not null default '',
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

-- 2. Products (10 NShop Horology Watches)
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

delete from public.products;

insert into public.products (
  id, sku, name, subtitle, category, default_colorway, price, rating,
  review_count, image_asset, stock_label, is_low_stock, sizes,
  materials_description, shipping_description
) values
  ('chrono-38', 'NH-CHR-01', 'Chrono 38', '38mm brushed steel field chronograph', 'chronograph', 'Brushed Steel', 32000.00, 4.9, 142, 'assets/images/watch_01_chrono38.png', 'IN STOCK', false, array['38mm','40mm'], '316L brushed stainless steel case, sapphire crystal, and Swiss-regulated quartz chronograph movement.', 'Insured 2-day express courier with signature delivery.'),
  ('meridian-40', 'NH-AUT-02', 'Meridian 40', '40mm automatic GMT exhibition caseback', 'automatic', 'Forest Dial', 48000.00, 4.9, 98, 'assets/images/watch_02_meridian40.png', 'IN STOCK', false, array['40mm','42mm'], 'Miyota 9075 true-GMT automatic movement with 42-hour power reserve and anti-reflective sapphire.', 'Insured 2-day express courier with signature delivery.'),
  ('apex-field-36', 'NH-FLD-03', 'Apex Field 36', '36mm bead-blasted titanium field watch', 'field', 'Titanium Matte', 26500.00, 4.8, 114, 'assets/images/watch_03_apex36.png', 'IN STOCK', false, array['36mm','38mm'], 'Grade 2 titanium case, Super-LumiNova BGW9 indices, and 100m water resistance.', 'Complimentary 2-day express courier.'),
  ('solstice-dress', 'NH-DRS-04', 'Solstice 37', '37mm ultra-thin dress timepiece', 'dress', 'Warm Cream', 39000.00, 4.9, 76, 'assets/images/watch_04_solstice37.png', 'LOW STOCK · 37MM', true, array['37mm','39mm'], '7.2mm slim profile steel case, Italian calfskin strap, and domed sapphire crystal.', 'Insured 2-day express courier with presentation box.'),
  ('atelier-chrono', 'NH-CHR-05', 'Atelier Chrono', '39mm bicompax tachymeter chronograph', 'chronograph', 'Obsidian Dial', 45000.00, 4.9, 64, 'assets/images/watch_05_atelier.png', 'IN STOCK', false, array['39mm','41mm'], 'Column-wheel meca-quartz chronograph with recessed sub-dials and solid steel bracelet.', 'Insured 2-day express courier with signature delivery.'),
  ('valencia-auto', 'NH-AUT-06', 'Valencia Auto', '39mm textured dial automatic', 'automatic', 'Emerald Sunburst', 52000.00, 5.0, 53, 'assets/images/watch_06_valencia.png', 'LIMITED · 50 PCS', true, array['39mm'], '28,800 vph automatic caliber, sunburst emerald dial, and quick-release steel links.', 'Insured 2-day express courier with presentation box.'),
  ('scout-gmt-38', 'NH-FLD-07', 'Scout 38', '38mm 24-hour bezel expedition watch', 'field', 'Slate Steel', 31000.00, 4.8, 89, 'assets/images/watch_07_scout38.png', 'IN STOCK', false, array['38mm','40mm'], 'Screw-down crown, 200m water resistance, and woven nylon + steel strap kit.', 'Complimentary 2-day express courier.'),
  ('monolith-36', 'NH-DRS-08', 'Monolith 36', '36mm integrated bracelet dress watch', 'dress', 'Satin Silver', 41000.00, 4.9, 47, 'assets/images/watch_08_monolith36.png', 'IN STOCK', false, array['36mm','38mm'], 'Chamfered integrated steel bracelet, applied baton markers, and butterfly clasp.', 'Insured 2-day express courier with presentation box.'),
  ('nordic-chrono', 'NH-CHR-09', 'Nordic 41', '41mm panda dial racing chronograph', 'chronograph', 'Cream / Ink', 43500.00, 4.9, 71, 'assets/images/watch_09_nordic41.png', 'IN STOCK', false, array['41mm'], 'High-contrast cream panda dial with terracotta sweep hand and perforated leather strap.', 'Insured 2-day express courier with signature delivery.'),
  ('horizon-auto', 'NH-AUT-10', 'Horizon 40', '40mm power-reserve automatic', 'automatic', 'Brushed Steel', 56000.00, 5.0, 39, 'assets/images/watch_10_horizon40.png', 'EDITION 01', false, array['40mm','42mm'], '48-hour power reserve indicator, blued steel hands, and double-domed sapphire.', 'Insured 2-day express courier with presentation box.');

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

-- Safe to run more than once. Paste in Supabase > SQL Editor > Run.
create table if not exists products(id text primary key,name text not null,price numeric not null,category text);
alter table products add column if not exists image_url text;
alter table products add column if not exists in_stock boolean not null default true;
alter table products add column if not exists active boolean not null default true;
alter table products add column if not exists created_at timestamptz default now();
create table if not exists orders(id uuid primary key default gen_random_uuid(),reference text unique,name text,phone text,network text,address text,items jsonb,amount numeric,status text default 'pending',created_at timestamptz default now());
create table if not exists categories(slug text primary key,image_url text);
create table if not exists offers(id uuid primary key default gen_random_uuid(),title text not null,text text,badge text,link text,image_url text,active boolean not null default true,created_at timestamptz default now());
create table if not exists admins(email text primary key);
alter table products enable row level security; alter table orders enable row level security;
alter table categories enable row level security; alter table offers enable row level security; alter table admins enable row level security;
create or replace function is_admin() returns boolean language sql stable security definer set search_path=public as $$ select exists(select 1 from admins where lower(email)=lower(coalesce(auth.jwt()->>'email',''))) $$;
drop policy if exists "public read products" on products; drop policy if exists "read products" on products; drop policy if exists "admin products" on products;
create policy "read products" on products for select using (true);
create policy "admin products" on products for all using (is_admin()) with check (is_admin());
drop policy if exists "read categories" on categories; drop policy if exists "admin categories" on categories;
create policy "read categories" on categories for select using (true);
create policy "admin categories" on categories for all using (is_admin()) with check (is_admin());
drop policy if exists "read offers" on offers; drop policy if exists "admin offers" on offers;
create policy "read offers" on offers for select using (active or is_admin());
create policy "admin offers" on offers for all using (is_admin()) with check (is_admin());
insert into storage.buckets(id,name,public) values('media','media',true) on conflict do nothing;
drop policy if exists "media read" on storage.objects; drop policy if exists "media admin" on storage.objects;
create policy "media read" on storage.objects for select using (bucket_id='media');
create policy "media admin" on storage.objects for all using (bucket_id='media' and is_admin()) with check (bucket_id='media' and is_admin());
insert into products(id,name,price,category) values
('choc','Chocolate Dream Cake',320,'cakes'),('van','Vanilla Bliss Cake',280,'cakes'),('cup','Assorted Cupcakes (6pcs)',120,'cupcakes'),
('puff','Puff Pastries (6pcs)',90,'pastries'),('pie','Meat Pie (6pcs)',80,'pastries'),('plat','Snack Platter',150,'snacks') on conflict do nothing;
-- LAST STEP (run separately, with YOUR email): insert into admins values ('you@example.com');

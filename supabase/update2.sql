-- Run AFTER update.sql. Safe to run more than once.
alter table products add column if not exists description text;
alter table products add column if not exists flavours text[] not null default '{}';
alter table products add column if not exists sold_out_flavours text[] not null default '{}';
create table if not exists settings(key text primary key, value text);
alter table settings enable row level security;
drop policy if exists "read settings" on settings; drop policy if exists "admin settings" on settings;
create policy "read settings" on settings for select using (true);
create policy "admin settings" on settings for all using (is_admin()) with check (is_admin());

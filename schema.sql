-- Gift Studio database setup for Supabase
create extension if not exists pgcrypto;

create table if not exists public.gifts (
  id uuid primary key,
  owner_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  recipient text default '',
  year integer not null default 2027,
  target_at timestamptz not null,
  message text default '',
  signature text default '',
  slug text not null unique,
  status text not null default 'draft' check (status in ('draft','published')),
  music_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.memories (
  id uuid primary key default gen_random_uuid(),
  gift_id uuid not null references public.gifts(id) on delete cascade,
  title text default '',
  date_label text default '',
  caption text default '',
  image_url text,
  sort_order integer not null default 0
);

alter table public.gifts enable row level security;
alter table public.memories enable row level security;

drop policy if exists "owner manages own gifts" on public.gifts;
create policy "owner manages own gifts" on public.gifts
for all to authenticated using (auth.uid() = owner_id) with check (auth.uid() = owner_id);

drop policy if exists "public reads published gifts" on public.gifts;
create policy "public reads published gifts" on public.gifts
for select to anon, authenticated using (status = 'published');

drop policy if exists "owner manages memories" on public.memories;
create policy "owner manages memories" on public.memories
for all to authenticated using (
  exists (select 1 from public.gifts g where g.id = gift_id and g.owner_id = auth.uid())
) with check (
  exists (select 1 from public.gifts g where g.id = gift_id and g.owner_id = auth.uid())
);

drop policy if exists "public reads memories of published gifts" on public.memories;
create policy "public reads memories of published gifts" on public.memories
for select to anon, authenticated using (
  exists (select 1 from public.gifts g where g.id = gift_id and g.status = 'published')
);

-- Create a PUBLIC storage bucket named gift-assets in Storage dashboard.
-- Files are uploaded under: <owner UUID>/<gift UUID>/<filename>
-- Public read access is needed for the published page to show images/audio.
-- Authenticated users can upload/update/delete only inside their own top-level folder.
drop policy if exists "owners upload gift assets" on storage.objects;
create policy "owners upload gift assets" on storage.objects
for insert to authenticated with check (
  bucket_id = 'gift-assets' and (storage.foldername(name))[1] = auth.uid()::text
);
drop policy if exists "owners update gift assets" on storage.objects;
create policy "owners update gift assets" on storage.objects
for update to authenticated using (
  bucket_id = 'gift-assets' and (storage.foldername(name))[1] = auth.uid()::text
) with check (
  bucket_id = 'gift-assets' and (storage.foldername(name))[1] = auth.uid()::text
);
drop policy if exists "owners delete gift assets" on storage.objects;
create policy "owners delete gift assets" on storage.objects
for delete to authenticated using (
  bucket_id = 'gift-assets' and (storage.foldername(name))[1] = auth.uid()::text
);

-- Run this once in Supabase SQL Editor for the Neverland forest photo manager.
create table if not exists public.forest_assets (
  id uuid primary key default gen_random_uuid(),
  name text not null default '',
  image_url text not null,
  storage_path text not null,
  spot integer not null check (spot between 0 and 359),
  active boolean not null default true,
  created_by uuid,
  created_at timestamptz not null default now()
);

alter table public.forest_assets enable row level security;

drop policy if exists "Public can view active forest assets" on public.forest_assets;
create policy "Public can view active forest assets"
on public.forest_assets for select
to anon, authenticated
using (active = true or (select public.is_admin()));

drop policy if exists "Admins manage forest assets" on public.forest_assets;
create policy "Admins manage forest assets"
on public.forest_assets for all
to authenticated
using ((select public.is_admin()))
with check ((select public.is_admin()));

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('forest-assets', 'forest-assets', true, 6291456, array['image/jpeg','image/png','image/webp','image/gif'])
on conflict (id) do update set public = true, file_size_limit = 6291456,
  allowed_mime_types = array['image/jpeg','image/png','image/webp','image/gif'];

drop policy if exists "Public can view forest asset images" on storage.objects;
create policy "Public can view forest asset images"
on storage.objects for select
to anon, authenticated
using (bucket_id = 'forest-assets');

drop policy if exists "Admins upload forest asset images" on storage.objects;
create policy "Admins upload forest asset images"
on storage.objects for insert
to authenticated
with check (bucket_id = 'forest-assets' and (select public.is_admin()));

drop policy if exists "Admins delete forest asset images" on storage.objects;
create policy "Admins delete forest asset images"
on storage.objects for delete
to authenticated
using (bucket_id = 'forest-assets' and (select public.is_admin()));

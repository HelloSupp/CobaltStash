-- Cobalt Stash: run this once in Supabase → SQL Editor → New query → Run.
-- Everyone can read the library. Only the owner email can add, rename, move or delete.
-- If you ever change the owner email, replace it in every policy below and in config.js.

-- 1. Folders and sounds
create table if not exists public.items (
  id         uuid primary key default gen_random_uuid(),
  parent_id  uuid references public.items(id) on delete cascade,
  kind       text not null check (kind in ('folder','sound')),
  name       text not null,
  path       text,            -- where the audio file sits in storage (sounds only)
  size       bigint,
  mime       text,
  created_at timestamptz not null default now()
);
create index if not exists items_parent_idx on public.items(parent_id);

alter table public.items enable row level security;

drop policy if exists "anyone can read items" on public.items;
create policy "anyone can read items" on public.items
  for select using (true);

drop policy if exists "owner manages items" on public.items;
create policy "owner manages items" on public.items
  for all to authenticated
  using      ((auth.jwt() ->> 'email') = 'kaishi.tejima@outlook.com')
  with check ((auth.jwt() ->> 'email') = 'kaishi.tejima@outlook.com');

-- 2. Audio files: public bucket, .mp3 / .wav only, 50 MB per file
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('sounds', 'sounds', true, 52428800,
        array['audio/mpeg','audio/mp3','audio/wav','audio/x-wav','audio/wave'])
on conflict (id) do update
  set public = true,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "anyone can read sounds" on storage.objects;
create policy "anyone can read sounds" on storage.objects
  for select using (bucket_id = 'sounds');

drop policy if exists "owner uploads sounds" on storage.objects;
create policy "owner uploads sounds" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'sounds' and (auth.jwt() ->> 'email') = 'kaishi.tejima@outlook.com');

drop policy if exists "owner updates sounds" on storage.objects;
create policy "owner updates sounds" on storage.objects
  for update to authenticated
  using (bucket_id = 'sounds' and (auth.jwt() ->> 'email') = 'kaishi.tejima@outlook.com');

drop policy if exists "owner deletes sounds" on storage.objects;
create policy "owner deletes sounds" on storage.objects
  for delete to authenticated
  using (bucket_id = 'sounds' and (auth.jwt() ->> 'email') = 'kaishi.tejima@outlook.com');

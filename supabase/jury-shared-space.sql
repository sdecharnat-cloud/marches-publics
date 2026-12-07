-- Espace jury partagé — projet Supabase existant
-- Compte jury dédié : c73a12d4-6ed0-4190-a4c7-f1b76179f462
-- Le bucket "solsouple" existant est conservé et reste privé.
-- Réexécuter ce script après chaque changement de politique.

create table if not exists public.jury_shared_state (
  id text primary key,
  payload jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users(id)
);

alter table public.jury_shared_state enable row level security;
grant select, insert, update on public.jury_shared_state to authenticated;

drop policy if exists "jury_demo_read_authenticated" on public.jury_shared_state;
drop policy if exists "jury_demo_insert_authenticated" on public.jury_shared_state;
drop policy if exists "jury_demo_update_authenticated" on public.jury_shared_state;
drop policy if exists "jury_demo_read_account" on public.jury_shared_state;
drop policy if exists "jury_demo_insert_account" on public.jury_shared_state;
drop policy if exists "jury_demo_update_account" on public.jury_shared_state;

create policy "jury_demo_read_account"
  on public.jury_shared_state
  for select to authenticated
  using (auth.uid() = 'c73a12d4-6ed0-4190-a4c7-f1b76179f462'::uuid);

create policy "jury_demo_insert_account"
  on public.jury_shared_state
  for insert to authenticated
  with check (auth.uid() = 'c73a12d4-6ed0-4190-a4c7-f1b76179f462'::uuid);

create policy "jury_demo_update_account"
  on public.jury_shared_state
  for update to authenticated
  using (auth.uid() = 'c73a12d4-6ed0-4190-a4c7-f1b76179f462'::uuid)
  with check (auth.uid() = 'c73a12d4-6ed0-4190-a4c7-f1b76179f462'::uuid);

-- Bucket existant : privé, sans recréation ni déplacement des fichiers.
update storage.buckets
set public = false
where id = 'solsouple';

drop policy if exists "jury_demo_storage_read" on storage.objects;
drop policy if exists "jury_demo_storage_insert" on storage.objects;
drop policy if exists "jury_demo_storage_update" on storage.objects;
drop policy if exists "jury_demo_storage_read_account" on storage.objects;
drop policy if exists "jury_demo_storage_insert_account" on storage.objects;
drop policy if exists "jury_demo_storage_update_account" on storage.objects;

create policy "jury_demo_storage_read_account"
  on storage.objects
  for select to authenticated
  using (bucket_id = 'solsouple' and auth.uid() = 'c73a12d4-6ed0-4190-a4c7-f1b76179f462'::uuid);

create policy "jury_demo_storage_insert_account"
  on storage.objects
  for insert to authenticated
  with check (bucket_id = 'solsouple' and auth.uid() = 'c73a12d4-6ed0-4190-a4c7-f1b76179f462'::uuid);

create policy "jury_demo_storage_update_account"
  on storage.objects
  for update to authenticated
  using (bucket_id = 'solsouple' and auth.uid() = 'c73a12d4-6ed0-4190-a4c7-f1b76179f462'::uuid)
  with check (bucket_id = 'solsouple' and auth.uid() = 'c73a12d4-6ed0-4190-a4c7-f1b76179f462'::uuid);

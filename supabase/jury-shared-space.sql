-- Espace jury partagé — projet Supabase existant
-- À exécuter une seule fois dans SQL Editor du projet déjà utilisé par l'application.
-- Le bucket "solsouple" est conservé : ce script ne le recrée pas.

create table if not exists public.jury_shared_state (
  id text primary key,
  payload jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users(id)
);

alter table public.jury_shared_state enable row level security;

grant select, insert, update on public.jury_shared_state to authenticated;

drop policy if exists "jury_demo_read_authenticated" on public.jury_shared_state;
create policy "jury_demo_read_authenticated"
  on public.jury_shared_state
  for select
  to authenticated
  using (true);

drop policy if exists "jury_demo_insert_authenticated" on public.jury_shared_state;
create policy "jury_demo_insert_authenticated"
  on public.jury_shared_state
  for insert
  to authenticated
  with check (true);

drop policy if exists "jury_demo_update_authenticated" on public.jury_shared_state;
create policy "jury_demo_update_authenticated"
  on public.jury_shared_state
  for update
  to authenticated
  using (true)
  with check (true);

-- Les documents restent privés et ne sont accessibles qu'aux utilisateurs connectés.
-- Le bucket existant est conservé ; on le force en privé si nécessaire.
update storage.buckets
set public = false
where id = 'solsouple';

drop policy if exists "jury_demo_storage_read" on storage.objects;
create policy "jury_demo_storage_read"
  on storage.objects
  for select
  to authenticated
  using (bucket_id = 'solsouple');

drop policy if exists "jury_demo_storage_insert" on storage.objects;
create policy "jury_demo_storage_insert"
  on storage.objects
  for insert
  to authenticated
  with check (bucket_id = 'solsouple');

drop policy if exists "jury_demo_storage_update" on storage.objects;
create policy "jury_demo_storage_update"
  on storage.objects
  for update
  to authenticated
  using (bucket_id = 'solsouple')
  with check (bucket_id = 'solsouple');

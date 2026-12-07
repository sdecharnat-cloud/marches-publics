-- Espace jury partagé — projet Supabase existant
-- À exécuter une seule fois dans Supabase > SQL Editor.
-- Ne crée aucun bucket et ne touche pas aux fichiers déjà stockés.

create table if not exists public.jury_shared_state (
  id text primary key default 'jury-demo',
  payload jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users(id)
);

alter table public.jury_shared_state enable row level security;

drop policy if exists "jury users can read shared demo state" on public.jury_shared_state;
create policy "jury users can read shared demo state"
on public.jury_shared_state
for select
to authenticated
using (id = 'jury-demo');

drop policy if exists "jury users can insert shared demo state" on public.jury_shared_state;
create policy "jury users can insert shared demo state"
on public.jury_shared_state
for insert
to authenticated
with check (id = 'jury-demo' and (updated_by is null or updated_by = auth.uid()));

drop policy if exists "jury users can update shared demo state" on public.jury_shared_state;
create policy "jury users can update shared demo state"
on public.jury_shared_state
for update
to authenticated
using (id = 'jury-demo')
with check (id = 'jury-demo' and (updated_by is null or updated_by = auth.uid()));

grant select, insert, update on public.jury_shared_state to authenticated;

-- Accès aux objets du bucket existant "solsouple" pour les membres authentifiés du jury.
-- Le bucket doit rester en visibilité PRIVATE dans Storage > Buckets.
drop policy if exists "jury users access existing solsouple bucket" on storage.objects;
create policy "jury users access existing solsouple bucket"
on storage.objects
for all
to authenticated
using (bucket_id = 'solsouple')
with check (bucket_id = 'solsouple');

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

-- Supprimer toutes les anciennes politiques de cette table.
-- Important : une ancienne règle permissive resterait sinon applicable en parallèle.
do $$
declare p record;
begin
  for p in
    select policyname
    from pg_policies
    where schemaname = 'public' and tablename = 'jury_shared_state'
  loop
    execute format('drop policy %I on public.jury_shared_state', p.policyname);
  end loop;
end $$;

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

-- Supprimer les anciennes politiques concernant le bucket solsouple
-- et les anciennes politiques de démonstration jury, sans toucher aux autres buckets.
do $$
declare p record;
begin
  for p in
    select policyname
    from pg_policies
    where schemaname = 'storage'
      and tablename = 'objects'
      and policyname ilike 'jury_demo_%'
  loop
    execute format('drop policy %I on storage.objects', p.policyname);
  end loop;
end $$;

create policy "jury_demo_storage_read_account"
  on storage.objects
  for select to authenticated
  using (bucket_id = 'solsouple' and (left(name, length('00_Socle_Entreprise/')) = '00_Socle_Entreprise/' or left(name, length('01_Marches/LEON_MOUSSINAC/')) = '01_Marches/LEON_MOUSSINAC/') and auth.uid() = 'c73a12d4-6ed0-4190-a4c7-f1b76179f462'::uuid);

-- Ajout autorisé uniquement dans le dossier de démonstration dédié.
create policy "jury_demo_storage_insert_account"
  on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'solsouple'
    and (left(name, length('01_Marches/LEON_MOUSSINAC/99_DEMONSTRATION_UPLOADS/')) = '01_Marches/LEON_MOUSSINAC/99_DEMONSTRATION_UPLOADS/' or left(name, length('01_Marches/LEON_MOUSSINAC/01_DCE/')) = '01_Marches/LEON_MOUSSINAC/01_DCE/'
      or left(name, length('01_Marches/LEON_MOUSSINAC/03_Reponse/')) = '01_Marches/LEON_MOUSSINAC/03_Reponse/'
      or left(name, length('01_Marches/LEON_MOUSSINAC/02-CANDIDATURE_DUME/')) = '01_Marches/LEON_MOUSSINAC/02-CANDIDATURE_DUME/'
      or left(name, length('01_Marches/LEON_MOUSSINAC/03_OFFRE/')) = '01_Marches/LEON_MOUSSINAC/03_OFFRE/'
      or left(name, length('01_Marches/LEON_MOUSSINAC/04_Depots/')) = '01_Marches/LEON_MOUSSINAC/04_Depots/'
      or left(name, length('01_Marches/LEON_MOUSSINAC/04_PREUVE_DEPOT/')) = '01_Marches/LEON_MOUSSINAC/04_PREUVE_DEPOT/')
    and auth.uid() = 'c73a12d4-6ed0-4190-a4c7-f1b76179f462'::uuid
  );

create policy "jury_demo_storage_update_account"
  on storage.objects
  for update to authenticated
  using (bucket_id = 'solsouple' and (left(name, length('00_Socle_Entreprise/')) = '00_Socle_Entreprise/' or left(name, length('01_Marches/LEON_MOUSSINAC/')) = '01_Marches/LEON_MOUSSINAC/') and auth.uid() = 'c73a12d4-6ed0-4190-a4c7-f1b76179f462'::uuid)
  with check (bucket_id = 'solsouple' and (left(name, length('00_Socle_Entreprise/')) = '00_Socle_Entreprise/' or left(name, length('01_Marches/LEON_MOUSSINAC/')) = '01_Marches/LEON_MOUSSINAC/') and auth.uid() = 'c73a12d4-6ed0-4190-a4c7-f1b76179f462'::uuid);

-- Garde-fous restrictifs : même si une ancienne politique permissive générale
-- existe sur storage.objects, le compte jury reste limité à son dossier.
-- Les autres utilisateurs et les autres buckets conservent leurs règles existantes.
create policy "jury_demo_storage_guard_read"
  on storage.objects
  as restrictive
  for select to authenticated
  using (
    bucket_id <> 'solsouple'
    or auth.uid() <> 'c73a12d4-6ed0-4190-a4c7-f1b76179f462'::uuid
    or (left(name, length('00_Socle_Entreprise/')) = '00_Socle_Entreprise/' or left(name, length('01_Marches/LEON_MOUSSINAC/')) = '01_Marches/LEON_MOUSSINAC/')
  );

create policy "jury_demo_storage_guard_insert"
  on storage.objects
  as restrictive
  for insert to authenticated
  with check (
    bucket_id <> 'solsouple'
    or auth.uid() <> 'c73a12d4-6ed0-4190-a4c7-f1b76179f462'::uuid
    or left(name, length('01_Marches/LEON_MOUSSINAC/99_DEMONSTRATION_UPLOADS/')) = '01_Marches/LEON_MOUSSINAC/99_DEMONSTRATION_UPLOADS/'
    or left(name, length('01_Marches/LEON_MOUSSINAC/01_DCE/')) = '01_Marches/LEON_MOUSSINAC/01_DCE/'
    or left(name, length('01_Marches/LEON_MOUSSINAC/03_Reponse/')) = '01_Marches/LEON_MOUSSINAC/03_Reponse/'
    or left(name, length('01_Marches/LEON_MOUSSINAC/02-CANDIDATURE_DUME/')) = '01_Marches/LEON_MOUSSINAC/02-CANDIDATURE_DUME/'
    or left(name, length('01_Marches/LEON_MOUSSINAC/03_OFFRE/')) = '01_Marches/LEON_MOUSSINAC/03_OFFRE/'
    or left(name, length('01_Marches/LEON_MOUSSINAC/04_Depots/')) = '01_Marches/LEON_MOUSSINAC/04_Depots/'
    or left(name, length('01_Marches/LEON_MOUSSINAC/04_PREUVE_DEPOT/')) = '01_Marches/LEON_MOUSSINAC/04_PREUVE_DEPOT/'
  );

create policy "jury_demo_storage_guard_update"
  on storage.objects
  as restrictive
  for update to authenticated
  using (
    bucket_id <> 'solsouple'
    or auth.uid() <> 'c73a12d4-6ed0-4190-a4c7-f1b76179f462'::uuid
    or (left(name, length('00_Socle_Entreprise/')) = '00_Socle_Entreprise/' or left(name, length('01_Marches/LEON_MOUSSINAC/')) = '01_Marches/LEON_MOUSSINAC/')
  )
  with check (
    bucket_id <> 'solsouple'
    or auth.uid() <> 'c73a12d4-6ed0-4190-a4c7-f1b76179f462'::uuid
    or (left(name, length('00_Socle_Entreprise/')) = '00_Socle_Entreprise/' or left(name, length('01_Marches/LEON_MOUSSINAC/')) = '01_Marches/LEON_MOUSSINAC/')
  );

-- Le jury ne peut ni remplacer les pièces permanentes, ni supprimer les fichiers existants.
create policy "jury_demo_storage_guard_no_update"
  on storage.objects
  as restrictive
  for update to authenticated
  using (
    bucket_id <> 'solsouple'
    or auth.uid() <> 'c73a12d4-6ed0-4190-a4c7-f1b76179f462'::uuid
  )
  with check (
    bucket_id <> 'solsouple'
    or auth.uid() <> 'c73a12d4-6ed0-4190-a4c7-f1b76179f462'::uuid
  );

-- Exception strictement limitée aux fichiers déposés par le jury dans son sous-dossier dédié.
create policy "jury_demo_storage_delete_uploads"
  on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'solsouple'
    and left(name, length('01_Marches/LEON_MOUSSINAC/01_DCE/99_DEMONSTRATION_UPLOADS/')) = '01_Marches/LEON_MOUSSINAC/01_DCE/99_DEMONSTRATION_UPLOADS/'
    and auth.uid() = 'c73a12d4-6ed0-4190-a4c7-f1b76179f462'::uuid
  );

-- Garde-fou : même si une autre politique permissive existe, le jury ne peut supprimer
-- aucun fichier hors de son sous-dossier de dépôts de démonstration.
create policy "jury_demo_storage_guard_delete"
  on storage.objects
  as restrictive
  for delete to authenticated
  using (
    bucket_id <> 'solsouple'
    or auth.uid() <> 'c73a12d4-6ed0-4190-a4c7-f1b76179f462'::uuid
    or left(name, length('01_Marches/LEON_MOUSSINAC/01_DCE/99_DEMONSTRATION_UPLOADS/')) = '01_Marches/LEON_MOUSSINAC/01_DCE/99_DEMONSTRATION_UPLOADS/'
  );



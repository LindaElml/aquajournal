-- AquaJournal Update 3: Daten teilen (Mitglieder)
-- Supabase: SQL Editor → New query → alles einfügen → Run

create table if not exists members (
  member_id uuid primary key references auth.users on delete cascade,
  owner_id uuid not null references auth.users on delete cascade,
  role text not null default 'editor' check (role in ('editor','helper'))
);
alter table members enable row level security;
drop policy if exists "members_read" on members;
create policy "members_read" on members for select to authenticated using (member_id = auth.uid() or owner_id = auth.uid());
grant select on members to authenticated;

-- Wessen Daten sieht der eingeloggte Account? (eigene oder die des Besitzers)
create or replace function public.data_owner() returns uuid
language sql stable security definer set search_path = public as $$
  select coalesce((select owner_id from members where member_id = auth.uid()), auth.uid())
$$;
create or replace function public.my_role() returns text
language sql stable security definer set search_path = public as $$
  select coalesce((select role from members where member_id = auth.uid()), 'owner')
$$;
grant execute on function public.data_owner(), public.my_role() to authenticated;

-- Alle Tabellen auf den Daten-Besitzer umstellen
do $$
declare t text;
begin
  foreach t in array array['tanks','organisms','entries','entry_organisms','photos','parameters','measurements','tasks','orders','order_items','expenses'] loop
    execute format('alter table %I alter column user_id set default public.data_owner()', t);
    execute format('drop policy if exists "own_%s" on %I', t, t);
    if t in ('orders','order_items','expenses') then
      execute format('create policy "own_%s" on %I for all to authenticated using (user_id = public.data_owner() and public.my_role() <> ''helper'') with check (user_id = public.data_owner() and public.my_role() <> ''helper'')', t, t);
    else
      execute format('create policy "own_%s" on %I for all to authenticated using (user_id = public.data_owner()) with check (user_id = public.data_owner())', t, t);
    end if;
  end loop;
end $$;

-- Fotos: Zugriff auf den Ordner des Daten-Besitzers
drop policy if exists "photos_own" on storage.objects;
create policy "photos_own" on storage.objects for all to authenticated
  using (bucket_id = 'photos' and (storage.foldername(name))[1] = public.data_owner()::text)
  with check (bucket_id = 'photos' and (storage.foldername(name))[1] = public.data_owner()::text);

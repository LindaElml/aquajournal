-- AquaJournal Update 4: Futtersorten als Buttons
-- Supabase: SQL Editor → New query → alles einfügen → Run

create table if not exists foods (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default public.data_owner() references auth.users on delete cascade,
  name text not null,
  sort int not null default 0,
  created_at timestamptz not null default now()
);
alter table foods enable row level security;
drop policy if exists "own_foods" on foods;
create policy "own_foods" on foods for all to authenticated using (user_id = public.data_owner()) with check (user_id = public.data_owner());
grant select, insert, update, delete on foods to authenticated;

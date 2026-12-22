-- AquaJournal Update 5: Zucht-Angaben + Bestandsverlauf
-- Supabase: SQL Editor → New query → alles einfügen → Run

alter table entries add column if not exists breed_stage text;
alter table entries add column if not exists breed_count int;
alter table entries add column if not exists breed_estimate boolean not null default true;
alter table entries add column if not exists breed_target uuid references organisms on delete set null;

create table if not exists stock_log (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default public.data_owner() references auth.users on delete cascade,
  organism_id uuid not null references organisms on delete cascade,
  date date not null default current_date,
  count int not null,
  created_at timestamptz not null default now()
);
alter table stock_log enable row level security;
drop policy if exists "own_stock_log" on stock_log;
create policy "own_stock_log" on stock_log for all to authenticated using (user_id = public.data_owner()) with check (user_id = public.data_owner());
grant select, insert, update, delete on stock_log to authenticated;

-- Startpunkt: heutiger Bestand (bzw. Einsetzdatum) für alle vorhandenen Profile
insert into stock_log (user_id, organism_id, date, count)
select o.user_id, o.id, coalesce(o.added_on, current_date), o.count
from organisms o
where o.count is not null and not exists (select 1 from stock_log s where s.organism_id = o.id);

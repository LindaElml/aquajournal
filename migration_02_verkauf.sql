-- AquaJournal Update 2: Verkauf (Bestellungen, Ausgaben)
-- Supabase: SQL Editor → New query → alles einfügen → Run

create table if not exists orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  buyer text,
  platform text default 'Kleinanzeigen',
  description text,
  pickup_date date,
  pickup_time text,
  price numeric,
  status text not null default 'offen' check (status in ('offen','abgeholt','abgesagt')),
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists order_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  order_id uuid not null references orders on delete cascade,
  organism_id uuid references organisms on delete set null,
  qty int not null default 1
);

create table if not exists expenses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  date date not null default current_date,
  amount numeric not null,
  category text,
  description text,
  tank_id uuid references tanks on delete set null,
  created_at timestamptz not null default now()
);

alter table tasks add column if not exists order_id uuid references orders on delete cascade;

do $$
declare t text;
begin
  foreach t in array array['orders','order_items','expenses'] loop
    execute format('alter table %I enable row level security', t);
    execute format('drop policy if exists "own_%s" on %I', t, t);
    execute format('create policy "own_%s" on %I for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid())', t, t);
  end loop;
end $$;

grant select, insert, update, delete on orders, order_items, expenses to authenticated;

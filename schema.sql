-- AquaJournal – Datenbank-Schema für Supabase
-- Im Supabase-Dashboard: SQL Editor → New query → alles einfügen → Run

create extension if not exists pgcrypto;

-- Becken
create table if not exists tanks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  name text not null,
  volume_l numeric,
  notes text,
  created_at timestamptz not null default now()
);

-- Fische, Pflanzen, Sonstiges (Profile)
create table if not exists organisms (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  tank_id uuid references tanks on delete set null,
  kind text not null default 'fisch' check (kind in ('fisch','pflanze','sonstiges')),
  name text not null,
  species text,
  count int,
  added_on date,
  notes text,
  archived boolean not null default false,
  created_at timestamptz not null default now()
);

-- Protokoll-Einträge
create table if not exists entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  tank_id uuid references tanks on delete set null,
  category text not null default 'notiz',
  date date not null default current_date,
  title text,
  body text,
  food text,
  links text[] not null default '{}',
  created_at timestamptz not null default now()
);

-- Verknüpfung Eintrag ↔ Fisch/Pflanze (Tags)
create table if not exists entry_organisms (
  entry_id uuid not null references entries on delete cascade,
  organism_id uuid not null references organisms on delete cascade,
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  primary key (entry_id, organism_id)
);

-- Fotos (Datei liegt im Storage-Bucket "photos")
create table if not exists photos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  entry_id uuid references entries on delete cascade,
  organism_id uuid references organisms on delete cascade,
  path text not null,
  created_at timestamptz not null default now()
);

-- Messgrößen (Temperatur, später pH usw.)
create table if not exists parameters (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  name text not null,
  unit text,
  min_ok numeric,
  max_ok numeric,
  sort int not null default 0
);

-- Messwerte
create table if not exists measurements (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  tank_id uuid references tanks on delete cascade,
  parameter_id uuid not null references parameters on delete cascade,
  value numeric not null,
  measured_at timestamptz not null default now()
);

-- To-dos (einmalig oder wiederkehrend)
create table if not exists tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  tank_id uuid references tanks on delete set null,
  organism_id uuid references organisms on delete set null,
  title text not null,
  category text not null default 'wartung',
  notes text,
  due_date date default current_date,
  interval_days int,
  log_entry boolean not null default true,
  done boolean not null default false,
  last_done date,
  created_at timestamptz not null default now()
);

-- Row Level Security: jeder Account sieht nur seine eigenen Daten
do $$
declare t text;
begin
  foreach t in array array['tanks','organisms','entries','entry_organisms','photos','parameters','measurements','tasks'] loop
    execute format('alter table %I enable row level security', t);
    execute format('drop policy if exists "own_%s" on %I', t, t);
    execute format('create policy "own_%s" on %I for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid())', t, t);
  end loop;
end $$;

-- Storage-Bucket für Fotos (privat) + Zugriff nur auf den eigenen Ordner
insert into storage.buckets (id, name, public)
values ('photos', 'photos', false)
on conflict (id) do nothing;

drop policy if exists "photos_own" on storage.objects;
create policy "photos_own" on storage.objects for all to authenticated
  using (bucket_id = 'photos' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'photos' and (storage.foldername(name))[1] = auth.uid()::text);

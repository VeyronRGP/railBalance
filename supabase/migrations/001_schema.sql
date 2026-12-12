-- RailBalance - 001: skema tabel
-- Jalankan di Supabase SQL Editor. Aman dijalankan ulang.

-- profiles: satu baris per akun auth.users.
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null check (char_length(full_name) between 1 and 100),
  role text not null default 'passenger' check (role in ('passenger', 'admin')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- stations: data master stasiun (hanya admin yang boleh mengubah).
create table if not exists public.stations (
  id uuid primary key default gen_random_uuid(),
  code text not null unique
    check (code = upper(code) and char_length(code) between 2 and 10),
  name text not null check (char_length(name) between 1 and 100),
  created_at timestamptz not null default now()
);

-- trips: data master perjalanan (hanya admin yang boleh mengubah).
create table if not exists public.trips (
  id uuid primary key default gen_random_uuid(),
  train_code text not null unique check (char_length(train_code) between 1 and 30),
  origin_station_id uuid not null references public.stations (id) on delete restrict,
  destination_station_id uuid not null references public.stations (id) on delete restrict,
  departure_time time not null,
  carriage_count smallint not null default 8
    check (carriage_count between 1 and 20),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint trips_origin_destination_differ
    check (origin_station_id <> destination_station_id)
);

-- crowd_reports: laporan kepadatan penumpang.
-- level: 1 Lengang, 2 Sedang, 3 Padat, 4 Sangat Padat.
-- Satu pengguna hanya boleh punya satu laporan per gerbong per perjalanan.
create table if not exists public.crowd_reports (
  id uuid primary key default gen_random_uuid(),
  trip_id uuid not null references public.trips (id) on delete cascade,
  carriage_number smallint not null check (carriage_number >= 1),
  user_id uuid not null default auth.uid()
    references public.profiles (id) on delete cascade,
  level smallint not null check (level between 1 and 4),
  status text not null default 'active' check (status in ('active', 'hidden')),
  moderation_note text
    check (moderation_note is null or char_length(moderation_note) <= 500),
  moderated_by uuid references public.profiles (id) on delete set null,
  moderated_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint crowd_reports_one_per_user_carriage
    unique (user_id, trip_id, carriage_number)
);

-- carriage_estimates: hasil estimasi per gerbong.
-- Hanya diisi oleh fungsi server (batch algoritma), tidak oleh klien.
-- Kolom dapat disesuaikan lewat migration berikutnya saat algoritma final.
create table if not exists public.carriage_estimates (
  trip_id uuid not null references public.trips (id) on delete cascade,
  carriage_number smallint not null check (carriage_number >= 1),
  estimated_score numeric(4, 2) not null check (estimated_score between 1 and 4),
  estimated_level smallint not null check (estimated_level between 1 and 4),
  confidence numeric(4, 3) not null check (confidence between 0 and 1),
  freshness numeric(4, 3) not null check (freshness between 0 and 1),
  report_count integer not null default 0 check (report_count >= 0),
  computed_at timestamptz not null default now(),
  primary key (trip_id, carriage_number)
);

-- feedback: masukan pengguna tentang aplikasi.
create table if not exists public.feedback (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid()
    references public.profiles (id) on delete cascade,
  rating smallint not null check (rating between 1 and 5),
  message text check (message is null or char_length(message) <= 1000),
  created_at timestamptz not null default now()
);

-- Index untuk foreign key dan query yang sering dipakai.
create index if not exists trips_origin_station_idx
  on public.trips (origin_station_id);
create index if not exists trips_destination_station_idx
  on public.trips (destination_station_id);
create index if not exists crowd_reports_trip_carriage_idx
  on public.crowd_reports (trip_id, carriage_number)
  where status = 'active';
create index if not exists feedback_user_idx on public.feedback (user_id);
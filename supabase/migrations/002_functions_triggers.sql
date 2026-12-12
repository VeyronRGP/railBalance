-- RailBalance - 002: fungsi dan trigger
-- Jalankan setelah 001. Aman dijalankan ulang.

-- Apakah pengguna yang sedang login adalah admin?
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = (select auth.uid())
      and p.role = 'admin'
  );
$$;

-- Mengisi kolom updated_at saat baris diubah.
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- Membuat profil otomatis saat akun baru dibuat.
-- Role SELALU 'passenger'. Nilai role dari metadata klien diabaikan.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name, role)
  values (
    new.id,
    coalesce(
      nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''),
      nullif(split_part(coalesce(new.email, ''), '@', 1), ''),
      'Pengguna'
    ),
    'passenger'
  );
  return new;
end;
$$;

-- Validasi laporan baru: perjalanan harus ada dan aktif, nomor gerbong
-- harus dalam rentang, dan status awal selalu 'active'.
create or replace function public.crowd_reports_before_insert()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_count smallint;
  v_active boolean;
begin
  select t.carriage_count, t.is_active
    into v_count, v_active
  from public.trips t
  where t.id = new.trip_id;

  if v_count is null then
    raise exception 'Perjalanan tidak ditemukan' using errcode = '23503';
  end if;
  if not v_active then
    raise exception 'Perjalanan tidak aktif' using errcode = '23514';
  end if;
  if new.carriage_number > v_count then
    raise exception 'Nomor gerbong melebihi jumlah gerbong perjalanan'
      using errcode = '23514';
  end if;

  new.status := 'active';
  return new;
end;
$$;

-- Aturan perubahan laporan:
-- 1. trip_id, carriage_number, dan user_id tidak boleh berubah.
-- 2. Hanya admin yang boleh mengubah status dan catatan moderasi.
--    (Koneksi tanpa JWT, seperti SQL Editor atau service role, tidak dibatasi.)
-- 3. Perubahan status oleh admin dicatat (moderated_by, moderated_at).
create or replace function public.crowd_reports_before_update()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.trip_id <> old.trip_id
     or new.carriage_number <> old.carriage_number
     or new.user_id <> old.user_id then
    raise exception 'Kolom trip_id, carriage_number, dan user_id tidak dapat diubah'
      using errcode = '42501';
  end if;

  if (select auth.uid()) is not null then
    if not public.is_admin() then
      if new.status <> old.status
         or new.moderation_note is distinct from old.moderation_note then
        raise exception 'Hanya admin yang dapat memoderasi laporan'
          using errcode = '42501';
      end if;
    elsif new.status <> old.status then
      new.moderated_by := (select auth.uid());
      new.moderated_at := now();
    end if;
  end if;

  new.updated_at := now();
  return new;
end;
$$;

-- Trigger.
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

drop trigger if exists trips_set_updated_at on public.trips;
create trigger trips_set_updated_at
  before update on public.trips
  for each row execute function public.set_updated_at();

drop trigger if exists crowd_reports_before_insert on public.crowd_reports;
create trigger crowd_reports_before_insert
  before insert on public.crowd_reports
  for each row execute function public.crowd_reports_before_insert();

drop trigger if exists crowd_reports_before_update on public.crowd_reports;
create trigger crowd_reports_before_update
  before update on public.crowd_reports
  for each row execute function public.crowd_reports_before_update();

-- RPC: kirim atau perbarui laporan milik pengguna yang login.
-- Berjalan sebagai pemanggil (security invoker), jadi RLS tetap berlaku.
-- Laporan kedua untuk gerbong yang sama memperbarui laporan lama,
-- tidak membuat baris ganda.
create or replace function public.submit_report(
  p_trip_id uuid,
  p_carriage_number smallint,
  p_level smallint
)
returns public.crowd_reports
language plpgsql
set search_path = ''
as $$
declare
  v_report public.crowd_reports;
begin
  insert into public.crowd_reports (trip_id, carriage_number, level)
  values (p_trip_id, p_carriage_number, p_level)
  on conflict (user_id, trip_id, carriage_number)
  do update set level = excluded.level
  returning * into v_report;

  return v_report;
end;
$$;

-- RPC: ringkasan laporan aktif per gerbong untuk satu perjalanan.
-- Hanya mengembalikan agregat (tanpa user_id), sehingga penumpang bisa
-- melihat kondisi gerbong tanpa membaca laporan pengguna lain.
create or replace function public.carriage_report_summary(p_trip_id uuid)
returns table (
  carriage_number smallint,
  report_count bigint,
  latest_level smallint,
  latest_at timestamptz
)
language sql
stable
security definer
set search_path = ''
as $$
  select
    s.n::smallint,
    count(r.id),
    (array_agg(r.level order by r.updated_at desc)
       filter (where r.id is not null))[1],
    max(r.updated_at)
  from public.trips t
  cross join lateral generate_series(1, t.carriage_count::int) as s(n)
  left join public.crowd_reports r
    on r.trip_id = t.id
   and r.carriage_number = s.n
   and r.status = 'active'
  where t.id = p_trip_id
    and t.is_active
  group by s.n
  order by s.n;
$$;
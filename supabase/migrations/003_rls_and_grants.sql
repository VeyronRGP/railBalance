-- RailBalance - 003: Row Level Security dan hak akses
-- Jalankan setelah 002. Aman dijalankan ulang.

-- 1. Aktifkan RLS pada semua tabel.
alter table public.profiles enable row level security;
alter table public.stations enable row level security;
alter table public.trips enable row level security;
alter table public.crowd_reports enable row level security;
alter table public.carriage_estimates enable row level security;
alter table public.feedback enable row level security;

-- 2. Hak akses tabel: cabut semua, lalu beri seminimal mungkin.
--    anon (belum login) tidak mendapat akses apa pun.
revoke all on table
  public.profiles,
  public.stations,
  public.trips,
  public.crowd_reports,
  public.carriage_estimates,
  public.feedback
from anon, authenticated;

grant select on table
  public.profiles,
  public.stations,
  public.trips,
  public.crowd_reports,
  public.carriage_estimates,
  public.feedback
to authenticated;

-- Pengguna hanya boleh mengubah nama di profilnya (role tidak bisa).
grant update (full_name) on table public.profiles to authenticated;

-- Data master: RLS membatasi tulis hanya untuk admin.
grant insert, update, delete on table public.stations to authenticated;
grant insert, update, delete on table public.trips to authenticated;

-- Laporan: pengguna hanya boleh mengisi trip_id, carriage_number, level
-- (user_id diisi otomatis dari login, tidak bisa dipalsukan).
grant insert (trip_id, carriage_number, level)
  on table public.crowd_reports to authenticated;
grant update (level, status, moderation_note)
  on table public.crowd_reports to authenticated;
grant delete on table public.crowd_reports to authenticated;

-- Feedback: user_id diisi otomatis.
grant insert (rating, message) on table public.feedback to authenticated;

-- carriage_estimates: hanya baca. Penulisan hanya lewat fungsi server.

-- 3. Hak eksekusi fungsi.
revoke all on function public.is_admin() from public, anon, authenticated;
revoke all on function public.submit_report(uuid, smallint, smallint)
  from public, anon, authenticated;
revoke all on function public.carriage_report_summary(uuid)
  from public, anon, authenticated;
revoke all on function public.set_updated_at()
  from public, anon, authenticated;
revoke all on function public.handle_new_user()
  from public, anon, authenticated;
revoke all on function public.crowd_reports_before_insert()
  from public, anon, authenticated;
revoke all on function public.crowd_reports_before_update()
  from public, anon, authenticated;

grant execute on function public.is_admin() to authenticated;
grant execute on function public.submit_report(uuid, smallint, smallint)
  to authenticated;
grant execute on function public.carriage_report_summary(uuid)
  to authenticated;

-- 4. Kebijakan RLS.

-- profiles
drop policy if exists profiles_select_own_or_admin on public.profiles;
create policy profiles_select_own_or_admin on public.profiles
  for select to authenticated
  using (id = (select auth.uid()) or (select public.is_admin()));

drop policy if exists profiles_update_own on public.profiles;
create policy profiles_update_own on public.profiles
  for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

-- stations
drop policy if exists stations_select_all on public.stations;
create policy stations_select_all on public.stations
  for select to authenticated
  using (true);

drop policy if exists stations_insert_admin on public.stations;
create policy stations_insert_admin on public.stations
  for insert to authenticated
  with check ((select public.is_admin()));

drop policy if exists stations_update_admin on public.stations;
create policy stations_update_admin on public.stations
  for update to authenticated
  using ((select public.is_admin()))
  with check ((select public.is_admin()));

drop policy if exists stations_delete_admin on public.stations;
create policy stations_delete_admin on public.stations
  for delete to authenticated
  using ((select public.is_admin()));

-- trips
drop policy if exists trips_select_active_or_admin on public.trips;
create policy trips_select_active_or_admin on public.trips
  for select to authenticated
  using (is_active or (select public.is_admin()));

drop policy if exists trips_insert_admin on public.trips;
create policy trips_insert_admin on public.trips
  for insert to authenticated
  with check ((select public.is_admin()));

drop policy if exists trips_update_admin on public.trips;
create policy trips_update_admin on public.trips
  for update to authenticated
  using ((select public.is_admin()))
  with check ((select public.is_admin()));

drop policy if exists trips_delete_admin on public.trips;
create policy trips_delete_admin on public.trips
  for delete to authenticated
  using ((select public.is_admin()));

-- crowd_reports
drop policy if exists crowd_reports_select_own_or_admin on public.crowd_reports;
create policy crowd_reports_select_own_or_admin on public.crowd_reports
  for select to authenticated
  using (user_id = (select auth.uid()) or (select public.is_admin()));

drop policy if exists crowd_reports_insert_own on public.crowd_reports;
create policy crowd_reports_insert_own on public.crowd_reports
  for insert to authenticated
  with check (user_id = (select auth.uid()));

drop policy if exists crowd_reports_update_own on public.crowd_reports;
create policy crowd_reports_update_own on public.crowd_reports
  for update to authenticated
  using (user_id = (select auth.uid()) and status = 'active')
  with check (user_id = (select auth.uid()));

drop policy if exists crowd_reports_update_admin on public.crowd_reports;
create policy crowd_reports_update_admin on public.crowd_reports
  for update to authenticated
  using ((select public.is_admin()))
  with check ((select public.is_admin()));

drop policy if exists crowd_reports_delete_admin on public.crowd_reports;
create policy crowd_reports_delete_admin on public.crowd_reports
  for delete to authenticated
  using ((select public.is_admin()));

-- carriage_estimates: semua pengguna login boleh membaca.
-- Tidak ada kebijakan tulis, jadi klien tidak bisa menulis.
drop policy if exists carriage_estimates_select_all on public.carriage_estimates;
create policy carriage_estimates_select_all on public.carriage_estimates
  for select to authenticated
  using (true);

-- feedback
drop policy if exists feedback_select_own_or_admin on public.feedback;
create policy feedback_select_own_or_admin on public.feedback
  for select to authenticated
  using (user_id = (select auth.uid()) or (select public.is_admin()));

drop policy if exists feedback_insert_own on public.feedback;
create policy feedback_insert_own on public.feedback
  for insert to authenticated
  with check (user_id = (select auth.uid()));
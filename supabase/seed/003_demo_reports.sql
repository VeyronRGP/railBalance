-- Laporan simulasi untuk skenario demo pada KRL 1001 (Kota Baru -> Stasiun Pusat):
-- G1 Lengang, G2 Lengang, G3 Padat, G4 Sedang, G5 Sangat Padat,
-- G6 Sedang, G7 Lengang, G8 belum ada laporan.
-- Data ini SIMULASI, bukan data operasional real-time.
-- Waktu laporan dihitung relatif terhadap saat skrip dijalankan; jalankan
-- tepat sebelum demo agar laporan terlihat baru.

do $$
declare
  v_user uuid;
  v_trip uuid;
begin
  select u.id into v_user
  from auth.users u
  where u.email = 'penumpang.a@railbalance.test';

  if v_user is null then
    raise exception 'Akun penumpang.a@railbalance.test belum dibuat (Authentication > Users).';
  end if;

  select t.id into v_trip
  from public.trips t
  where t.train_code = 'KRL 1001';

  if v_trip is null then
    raise exception 'Perjalanan KRL 1001 belum ada. Jalankan seed/001_master_data.sql dulu.';
  end if;

  delete from public.crowd_reports
  where user_id = v_user and trip_id = v_trip;

  insert into public.crowd_reports
    (trip_id, carriage_number, user_id, level, created_at, updated_at)
  select
    v_trip,
    s.carriage_number,
    v_user,
    s.level,
    now() - make_interval(mins => s.minutes_ago),
    now() - make_interval(mins => s.minutes_ago)
  from (
    values
      (1, 1, 3),
      (2, 1, 7),
      (3, 3, 2),
      (4, 2, 12),
      (5, 4, 5),
      (6, 2, 20),
      (7, 1, 9)
  ) as s(carriage_number, level, minutes_ago);
end;
$$;
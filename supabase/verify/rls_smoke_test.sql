-- Uji keamanan RLS dengan meniru login passenger A, passenger B, admin,
-- dan anon. Seluruh perubahan di-ROLLBACK otomatis: skrip berakhir dengan
-- sengaja memunculkan "error" berisi laporan hasil uji. Itu BUKAN kegagalan.
--
-- Prasyarat: seed master, akun admin@, penumpang.a@, penumpang.b@
-- (@railbalance.test) sudah dibuat, admin sudah dipromosikan.
-- Perjalanan uji: KRL 1003 (tidak punya laporan simulasi).

do $$
declare
  v_a uuid;
  v_b uuid;
  v_admin uuid;
  v_trip uuid;
  v_report text := '';
  v_n bigint;
  v_rows bigint;
  v_level smallint;
begin
  select id into v_a from auth.users where email = 'penumpang.a@railbalance.test';
  select id into v_b from auth.users where email = 'penumpang.b@railbalance.test';
  select id into v_admin from auth.users where email = 'admin@railbalance.test';
  select id into v_trip from public.trips where train_code = 'KRL 1003';

  if v_a is null or v_b is null or v_admin is null or v_trip is null then
    raise exception 'Prasyarat belum lengkap: periksa akun demo dan seed master.';
  end if;

  execute 'set local role authenticated';

  -- Penumpang B mengirim satu laporan untuk gerbong 8.
  perform set_config('request.jwt.claims',
    json_build_object('sub', v_b::text, 'role', 'authenticated')::text, true);
  perform public.submit_report(v_trip, 8::smallint, 4::smallint);

  -- Beralih menjadi penumpang A.
  perform set_config('request.jwt.claims',
    json_build_object('sub', v_a::text, 'role', 'authenticated')::text, true);

  -- T1: penumpang hanya melihat profilnya sendiri (harus 1).
  select count(*) into v_n from public.profiles;
  v_report := v_report || format('T1 profil terlihat oleh penumpang (harus 1): %s', v_n) || E'\n';

  -- T2: penumpang tidak boleh mengubah role.
  begin
    update public.profiles set role = 'admin' where id = v_a;
    v_report := v_report || 'T2 ubah role: BERHASIL (SALAH)' || E'\n';
  exception when others then
    v_report := v_report || format('T2 ubah role ditolak (benar): %s', sqlerrm) || E'\n';
  end;

  -- T3: penumpang tidak boleh mengubah data master.
  begin
    insert into public.trips (train_code, origin_station_id, destination_station_id, departure_time)
    select 'KRL 9999', origin_station_id, destination_station_id, '09:00'
    from public.trips limit 1;
    v_report := v_report || 'T3 tambah perjalanan: BERHASIL (SALAH)' || E'\n';
  exception when others then
    v_report := v_report || format('T3 tambah perjalanan ditolak (benar): %s', sqlerrm) || E'\n';
  end;

  -- T4: penumpang tidak boleh menulis estimasi.
  begin
    insert into public.carriage_estimates
      (trip_id, carriage_number, estimated_score, estimated_level, confidence, freshness)
    values (v_trip, 1, 2, 2, 0.5, 0.5);
    v_report := v_report || 'T4 tulis estimasi: BERHASIL (SALAH)' || E'\n';
  exception when others then
    v_report := v_report || format('T4 tulis estimasi ditolak (benar): %s', sqlerrm) || E'\n';
  end;

  -- T5: penumpang tidak boleh memalsukan user_id.
  begin
    insert into public.crowd_reports (trip_id, carriage_number, user_id, level)
    values (v_trip, 1, v_b, 2);
    v_report := v_report || 'T5 palsukan user_id: BERHASIL (SALAH)' || E'\n';
  exception when others then
    v_report := v_report || format('T5 palsukan user_id ditolak (benar): %s', sqlerrm) || E'\n';
  end;

  -- T6: laporan ganda tidak membuat baris ganda (harus 1 baris, level 2).
  perform public.submit_report(v_trip, 8::smallint, 3::smallint);
  perform public.submit_report(v_trip, 8::smallint, 2::smallint);
  select count(*), max(level) into v_n, v_level
  from public.crowd_reports
  where trip_id = v_trip and carriage_number = 8 and user_id = v_a;
  v_report := v_report || format('T6 laporan A pada G8 (harus 1 baris, level 2): %s baris, level %s', v_n, v_level) || E'\n';

  -- T7: penumpang tidak boleh mengubah status (moderasi) laporannya.
  begin
    update public.crowd_reports set status = 'hidden'
    where trip_id = v_trip and carriage_number = 8 and user_id = v_a;
    v_report := v_report || 'T7 ubah status sendiri: BERHASIL (SALAH)' || E'\n';
  exception when others then
    v_report := v_report || format('T7 ubah status sendiri ditolak (benar): %s', sqlerrm) || E'\n';
  end;

  -- T8: penumpang tidak boleh melihat atau mengubah laporan pengguna lain.
  select count(*) into v_n from public.crowd_reports where user_id = v_b;
  v_report := v_report || format('T8a laporan B terlihat oleh A (harus 0): %s', v_n) || E'\n';
  update public.crowd_reports set level = 1 where user_id = v_b;
  get diagnostics v_rows = row_count;
  v_report := v_report || format('T8b laporan B yang berhasil diubah A (harus 0): %s', v_rows) || E'\n';

  -- T9: ringkasan per gerbong: 8 baris, G8 berisi 2 laporan (A dan B).
  select count(*) into v_n from public.carriage_report_summary(v_trip);
  select report_count into v_rows from public.carriage_report_summary(v_trip)
  where carriage_number = 8;
  v_report := v_report || format('T9 ringkasan: %s gerbong (harus 8), laporan G8: %s (harus 2)', v_n, v_rows) || E'\n';

  -- Beralih menjadi admin.
  perform set_config('request.jwt.claims',
    json_build_object('sub', v_admin::text, 'role', 'authenticated')::text, true);

  select count(*) into v_n from public.crowd_reports where trip_id = v_trip;
  v_report := v_report || format('T10 admin melihat laporan perjalanan (harus 2): %s', v_n) || E'\n';

  update public.crowd_reports set status = 'hidden'
  where user_id = v_b and trip_id = v_trip;
  get diagnostics v_rows = row_count;
  v_report := v_report || format('T11 admin menyembunyikan laporan B (harus 1): %s', v_rows) || E'\n';

  select report_count into v_rows from public.carriage_report_summary(v_trip)
  where carriage_number = 8;
  v_report := v_report || format('T12 laporan aktif G8 setelah moderasi (harus 1): %s', v_rows) || E'\n';

  -- Beralih menjadi anon (belum login).
  execute 'set local role anon';
  perform set_config('request.jwt.claims', '', true);
  begin
    select count(*) into v_n from public.trips;
    v_report := v_report || 'T13 anon membaca trips: BERHASIL (SALAH)' || E'\n';
  exception when others then
    v_report := v_report || format('T13 anon membaca trips ditolak (benar): %s', sqlerrm) || E'\n';
  end;

  execute 'reset role';
  raise exception E'HASIL UJI (semua perubahan di-rollback):\n%', v_report;
end;
$$;
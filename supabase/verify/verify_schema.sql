-- 1. RLS harus aktif (relrowsecurity = true) pada 6 tabel.
select c.relname as tabel, c.relrowsecurity as rls_aktif
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public' and c.relkind = 'r'
order by c.relname;

-- 2. Daftar kebijakan RLS.
select tablename, policyname, cmd, roles
from pg_policies
where schemaname = 'public'
order by tablename, policyname;

-- 3. Tabel yang dipublikasikan ke Realtime (harus ada carriage_estimates).
select pubname, schemaname, tablename
from pg_publication_tables
where pubname = 'supabase_realtime' and schemaname = 'public';

-- 4. Hak akses tabel untuk anon dan authenticated.
--    anon tidak boleh muncul sama sekali.
select grantee, table_name, privilege_type
from information_schema.role_table_grants
where table_schema = 'public' and grantee in ('anon', 'authenticated')
order by grantee, table_name, privilege_type;

-- 5. Hak akses per kolom (profiles.role tidak boleh bisa di-update,
--    crowd_reports.user_id tidak boleh bisa di-insert/update).
select grantee, table_name, column_name, privilege_type
from information_schema.column_privileges
where table_schema = 'public'
  and grantee in ('anon', 'authenticated')
  and privilege_type in ('INSERT', 'UPDATE')
order by table_name, column_name, privilege_type;

-- 6. Jumlah data master dan simulasi.
select
  (select count(*) from public.stations) as stasiun,
  (select count(*) from public.trips) as perjalanan,
  (select count(*) from public.profiles) as profil,
  (select count(*) from public.crowd_reports) as laporan;
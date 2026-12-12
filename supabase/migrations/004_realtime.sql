-- RailBalance - 004: Realtime
-- Hanya carriage_estimates yang dipublikasikan. Tabel laporan sengaja tidak,
-- agar data laporan per pengguna tidak tersiar ke pengguna lain.

do $$
begin
  if not exists (
    select 1 from pg_publication where pubname = 'supabase_realtime'
  ) then
    create publication supabase_realtime;
  end if;

  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'carriage_estimates'
  ) then
    alter publication supabase_realtime add table public.carriage_estimates;
  end if;
end;
$$;
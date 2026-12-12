-- RailBalance - seed data master (stasiun dan perjalanan simulasi).
-- Aman dijalankan ulang.

insert into public.stations (code, name)
values
  ('KBR', 'Kota Baru'),
  ('SPS', 'Stasiun Pusat')
on conflict (code) do nothing;

insert into public.trips
  (train_code, origin_station_id, destination_station_id, departure_time, carriage_count)
select
  v.train_code,
  o.id,
  d.id,
  v.departure_time::time,
  8
from (
  values
    ('KRL 1001', 'KBR', 'SPS', '06:30'),
    ('KRL 1003', 'KBR', 'SPS', '07:15'),
    ('KRL 1002', 'SPS', 'KBR', '17:45')
) as v(train_code, origin_code, destination_code, departure_time)
join public.stations o on o.code = v.origin_code
join public.stations d on d.code = v.destination_code
on conflict (train_code) do nothing;
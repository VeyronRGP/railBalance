-- Menjadikan akun admin@railbalance.test sebagai admin.
-- Hanya bisa dijalankan dari SQL Editor / service role.
-- Klien aplikasi tidak punya hak untuk mengubah kolom role.

update public.profiles
set role = 'admin'
where id = (
  select u.id from auth.users u where u.email = 'admin@railbalance.test'
);

select p.id, p.full_name, p.role
from public.profiles p
where p.role = 'admin';
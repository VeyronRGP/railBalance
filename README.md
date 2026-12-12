# RailBalance

Prototype aplikasi Android untuk **crowdsourcing kepadatan gerbong KRL**.
Penumpang melaporkan kondisi tiap gerbong, lalu sistem menghitung estimasi
kepadatan dan merekomendasikan gerbong yang lebih lega.

> **Catatan:** RailBalance adalah prototype. Seluruh data yang digunakan
> adalah data simulasi dan bukan data operasional real-time.

## Status

Project dikerjakan bertahap dalam 10 batch. Saat ini: **Batch 5 (Integrasi
Flutter-Supabase)**.

| Batch | Cakupan | Status |
| --- | --- | --- |
| 1 | Project foundation & Flutter setup | Selesai |
| 2 | UI/UX dan authentication interface | Selesai |
| 3 | Core features Flutter | Selesai |
| 4 | Supabase database & backend | Selesai |
| 5 | Integrasi Flutter-Supabase (auth, CRUD, RLS, realtime) | Dalam pengerjaan |
| 6 | Algoritma estimasi, freshness, confidence, weighted average | Belum |
| 7 | Recommendation engine, admin dashboard, history, feedback | Belum |
| 8 | Testing, debugging, security validation | Belum |
| 9 | Dokumentasi, ERD, flowchart, presentasi | Belum |
| 10 | Android release build & finalisasi | Belum |

## Teknologi

- Flutter dan Dart (target Android)
- State management: Riverpod (`flutter_riverpod`)
- Navigasi: GoRouter (`go_router`) dengan penjagaan sesi
- UI: Material Design 3 (`material_ui`), tema Modern Blue, font Inter
  (`google_fonts`)
- Backend: Supabase (PostgreSQL, Auth, Realtime) lewat `supabase_flutter`

## Konfigurasi Supabase

1. Siapkan database sesuai `supabase/` (migration dan seed dijalankan manual
   di SQL Editor, berurutan).
2. Salin `env.example.json` menjadi `env.json`, lalu isi:
   - `SUPABASE_URL`: Project URL.
   - `SUPABASE_PUBLISHABLE_KEY`: publishable atau anon key.
3. `env.json` sudah masuk `.gitignore`. **Jangan** pernah memakai secret key
   atau `service_role` di aplikasi. Aplikasi menolak berjalan jika
   mendeteksinya.

## Menjalankan project

Prasyarat: Flutter SDK, Android SDK, dan emulator atau perangkat Android.

```powershell
cd C:\PROJECT\Flutter\rail_balance
flutter pub get
flutter run --dart-define-from-file=env.json
```

Pemeriksaan kualitas kode (tes tidak membutuhkan Supabase karena memakai
layanan tiruan):

```powershell
flutter analyze
flutter test
```

## Halaman yang tersedia

| Route | Halaman | Perlu masuk |
| --- | --- | --- |
| `/` | Beranda (landing) | Tidak |
| `/login` | Masuk | Tidak |
| `/register` | Daftar akun penumpang | Tidak |
| `/forgot-password` | Lupa kata sandi | Tidak |
| `/dashboard` | Dashboard: memilih perjalanan | Ya |
| `/trips/:tripId` | Detail perjalanan: gerbong, laporan terakhir, status realtime | Ya |
| `/trips/:tripId/carriages/:carriageNumber/report` | Kirim atau perbarui laporan | Ya |

## Arsitektur data

- Layar hanya bergantung pada provider Riverpod dan kontrak repository
  (`AuthService`, `TripRepository`, `ReportRepository`, `ProfileRepository`,
  `TripLiveUpdates`). Implementasi Supabase ada di folder `data/` tiap fitur;
  tes memakai implementasi dalam memori di `test/support/`.
- Laporan dikirim lewat RPC `submit_report` (satu laporan per pengguna per
  gerbong; mengirim lagi memperbarui laporan).
- Kondisi gerbong dibaca lewat RPC `carriage_report_summary` (hanya agregat,
  tanpa data pengguna lain).
- Realtime berlangganan perubahan tabel `carriage_estimates` untuk
  perjalanan yang sedang dibuka.
- Penulisan estimasi hanya oleh server; klien tidak punya hak menulisnya.

## Struktur folder

```
lib/
  main.dart                 Entry point: konfigurasi, Supabase, ProviderScope
  app/                      Widget root, router (dengan penjagaan sesi), tema
  core/
    config/                 AppConfig (dart-define, penolakan secret key)
    constants/  errors/     Konstanta, AppException, pesan error
    supabase/               Provider klien dan guard error Supabase
    utils/                  Validator form, format waktu
  features/
    auth/                   domain, data (Supabase Auth), application, presentation
    profile/                Profil pengguna (tabel profiles)
    crowd/                  Level kepadatan dan chip level
    trip/                   Perjalanan, ringkasan gerbong, realtime, layar
    report/                 Laporan, RPC submit, layar kirim/perbarui
    home/  history/         (history belum diisi)
  shared/widgets/           AppTextField, AppPrimaryButton, NoticeBanner, ErrorState
supabase/                   Migration, seed, dan skrip verifikasi database
test/                       Unit test dan widget test (+ support/ untuk fake)
```

## Keterbatasan saat ini

- Estimasi gabungan (weighted average, freshness, confidence) belum ada;
  yang tampil adalah laporan terakhir tiap gerbong.
- Tautan "lupa kata sandi" terkirim, tetapi halaman untuk mengatur kata sandi
  baru dari tautan itu belum dibuat.
- Belum ada rekomendasi, riwayat, feedback, dan dashboard admin.
- Izin INTERNET untuk build release dikonfigurasi pada Batch 10.
# RailBalance

Prototype aplikasi Android untuk **crowdsourcing kepadatan gerbong KRL**.
Penumpang melaporkan kondisi tiap gerbong, lalu sistem menghitung estimasi
kepadatan dan merekomendasikan gerbong yang lebih lega.

> **Catatan:** RailBalance adalah prototype. Seluruh data yang digunakan
> adalah data simulasi dan bukan data operasional real-time.

## Status

Project dikerjakan bertahap dalam 10 batch. Saat ini: **Batch 3 (Core
Features Flutter)**.

| Batch | Cakupan | Status |
| --- | --- | --- |
| 1 | Project foundation & Flutter setup | Selesai |
| 2 | UI/UX dan authentication interface | Selesai |
| 3 | Core features Flutter | Dalam pengerjaan |
| 4 | Supabase database & backend | Belum |
| 5 | Integrasi Flutter-Supabase (auth, CRUD, RLS, realtime) | Belum |
| 6 | Algoritma estimasi, freshness, confidence, weighted average | Belum |
| 7 | Recommendation engine, admin dashboard, history, feedback | Belum |
| 8 | Testing, debugging, security validation | Belum |
| 9 | Dokumentasi, ERD, flowchart, presentasi | Belum |
| 10 | Android release build & finalisasi | Belum |

## Teknologi

- Flutter dan Dart (target Android)
- State management: Riverpod (`flutter_riverpod`)
- Navigasi: GoRouter (`go_router`)
- UI: Material Design 3 (`material_ui`), tema Modern Blue, font Inter
  (`google_fonts`)
- Backend (direncanakan, Batch 4-5): Supabase (PostgreSQL, Auth, Realtime)

## Halaman yang tersedia

| Route | Halaman |
| --- | --- |
| `/` | Beranda (landing) dengan tombol Masuk dan Daftar |
| `/login` | Masuk |
| `/register` | Daftar akun penumpang |
| `/forgot-password` | Lupa kata sandi |
| `/dashboard` | Dashboard: memilih perjalanan |
| `/trips/:tripId` | Detail perjalanan: daftar gerbong dan laporan terakhir |
| `/trips/:tripId/carriages/:carriageNumber/report` | Kirim atau perbarui laporan kepadatan |

## Data simulasi

- Autentikasi: `FakeAuthService` tidak menghubungi server dan selalu
  berhasil. Kontrak `AuthService` akan diimplementasikan dengan Supabase pada
  Batch 5.
- Perjalanan dan laporan: disimpan di memori (`SimulationData`,
  `ReportsNotifier`) dan hilang saat aplikasi ditutup.
- Skenario demo pada perjalanan `KRL 1001` (Kota Baru → Stasiun Pusat, 8
  gerbong): G1 Lengang, G2 Lengang, G3 Padat, G4 Sedang, G5 Sangat Padat,
  G6 Sedang, G7 Lengang, G8 belum ada laporan.
- Satu pengguna hanya memiliki satu laporan per gerbong per perjalanan.
  Mengirim lagi memperbarui laporan tersebut.
- Yang ditampilkan di daftar gerbong adalah **laporan terakhir**, bukan
  estimasi gabungan. Estimasi (weighted average, freshness, confidence)
  dikerjakan pada Batch 6.

## Struktur folder

```
lib/
  main.dart                 Entry point: ProviderScope + RailBalanceApp
  app/
    app.dart                Widget root (MaterialApp.router)
    router/                 Konfigurasi GoRouter dan daftar route
    theme/                  Warna dan tema Material 3 Modern Blue
  core/
    constants/              Konstanta aplikasi
    utils/                  Validator form, format waktu
  features/
    auth/                   domain, data (simulasi), application, presentation
    crowd/                  Level dan laporan kepadatan, chip level
    report/                 Provider laporan, halaman kirim/perbarui laporan
    trip/                   Data simulasi, provider, dashboard, detail
    home/                   Beranda (landing)
    history/  profile/      (belum diisi)
  shared/
    widgets/                AppTextField, AppPrimaryButton, NoticeBanner
test/                       Unit test dan widget test
```

## Menjalankan project

Prasyarat: Flutter SDK, Android SDK, dan emulator atau perangkat Android.

```powershell
cd C:\PROJECT\Flutter\rail_balance
flutter pub get
flutter run
```

Pemeriksaan kualitas kode:

```powershell
flutter analyze
flutter test
```

## Keterbatasan saat ini

- Belum ada backend; autentikasi, perjalanan, dan laporan masih simulasi.
- Belum ada estimasi gabungan, rekomendasi, riwayat, feedback, maupun
  dashboard admin.
- Belum ada penjagaan route: `/dashboard` dapat dibuka tanpa masuk.
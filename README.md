# RailBalance

Prototype aplikasi Android untuk **crowdsourcing kepadatan gerbong KRL**.
Penumpang melaporkan kondisi tiap gerbong, lalu sistem menghitung estimasi
kepadatan dan merekomendasikan gerbong yang lebih lega.

> **Catatan:** RailBalance adalah prototype. Seluruh data yang digunakan
> adalah data simulasi dan bukan data operasional real-time.

## Status

Project dikerjakan bertahap dalam 10 batch. Saat ini: **Batch 1 (Project
Foundation & Flutter Setup)**.

| Batch | Cakupan | Status |
| --- | --- | --- |
| 1 | Project foundation & Flutter setup | Dalam pengerjaan |
| 2 | UI/UX dan authentication interface | Belum |
| 3 | Core features Flutter | Belum |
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
- UI: Material Design 3, tema Modern Blue, font Inter (`google_fonts`)
- Backend (direncanakan, Batch 4-5): Supabase (PostgreSQL, Auth, Realtime)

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
    utils/                  Utilitas umum
    widgets/                Widget umum
  features/
    auth/  crowd/  history/  home/  profile/  report/  trip/
  shared/
    models/  widgets/
test/                       Widget test
```

Folder fitur selain `home` masih kosong dan akan diisi pada batch berikutnya.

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

- Belum ada backend, autentikasi, maupun data laporan.
- Halaman yang tersedia baru halaman awal (landing).

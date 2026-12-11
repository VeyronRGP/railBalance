# RailBalance

Prototype aplikasi Android untuk **crowdsourcing kepadatan gerbong KRL**.
Penumpang melaporkan kondisi tiap gerbong, lalu sistem menghitung estimasi
kepadatan dan merekomendasikan gerbong yang lebih lega.

> **Catatan:** RailBalance adalah prototype. Seluruh data yang digunakan
> adalah data simulasi dan bukan data operasional real-time.

## Status

Project dikerjakan bertahap dalam 10 batch. Saat ini: **Batch 2 (UI/UX dan
Authentication Interface)**.

| Batch | Cakupan | Status |
| --- | --- | --- |
| 1 | Project foundation & Flutter setup | Selesai |
| 2 | UI/UX dan authentication interface | Dalam pengerjaan |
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
| `/dashboard` | Placeholder setelah masuk (dashboard dibuat di Batch 3) |

Autentikasi saat ini **simulasi**: `FakeAuthService` tidak menghubungi server
dan selalu berhasil. Kontrak `AuthService` akan diimplementasikan dengan
Supabase pada Batch 5.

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
    utils/                  Validator form
    widgets/                Widget umum
  features/
    auth/
      domain/               Kontrak AuthService dan AuthException
      data/                 FakeAuthService (simulasi)
      application/          Provider Riverpod
      presentation/         Halaman masuk, daftar, lupa kata sandi
    crowd/  history/  profile/  report/  trip/
    home/                   Beranda dan placeholder dashboard
  shared/
    models/
    widgets/                AppTextField, AppPrimaryButton
test/                       Unit test dan widget test
```

Folder fitur yang belum berisi file akan diisi pada batch berikutnya.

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

- Belum ada backend; autentikasi masih simulasi.
- Belum ada data laporan, estimasi, maupun rekomendasi.
- Dashboard masih berupa placeholder.
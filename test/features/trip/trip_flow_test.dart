import 'package:flutter_test/flutter_test.dart';
import 'package:rail_balance/app/router/app_routes.dart';
import 'package:rail_balance/core/constants/app_constants.dart';
import 'package:rail_balance/core/errors/app_exception.dart';

import '../../support/fake_auth_service.dart';
import '../../support/fake_backend.dart';
import '../../support/test_app.dart';

FakeAuthService _signedIn() => FakeAuthService(initialUser: testUser);

void main() {
  testWidgets('dashboard menampilkan sapaan dan daftar perjalanan', (
    tester,
  ) async {
    await pumpApp(tester, location: AppRoutes.dashboard, auth: _signedIn());

    expect(find.text('Halo, Penumpang A'), findsOneWidget);
    expect(find.text('Pilih perjalanan'), findsOneWidget);
    expect(find.text('KRL 1001'), findsOneWidget);
    expect(find.text('KRL 1003'), findsOneWidget);
    expect(find.text('KRL 1002'), findsOneWidget);
  });

  testWidgets('dashboard: gagal memuat menampilkan error lalu bisa diulang', (
    tester,
  ) async {
    final trips = InMemoryTripRepository()
      ..error = const AppException(AppConstants.networkErrorMessage);

    await pumpApp(
      tester,
      location: AppRoutes.dashboard,
      auth: _signedIn(),
      trips: trips,
    );

    expect(find.text(AppConstants.networkErrorMessage), findsOneWidget);
    expect(find.text('KRL 1001'), findsNothing);

    trips.error = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(find.text('KRL 1001'), findsOneWidget);
  });

  testWidgets('dashboard: data kosong menampilkan pesan', (tester) async {
    await pumpApp(
      tester,
      location: AppRoutes.dashboard,
      auth: _signedIn(),
      trips: InMemoryTripRepository(trips: const []),
    );

    expect(find.text('Belum ada perjalanan tersedia.'), findsOneWidget);
  });

  testWidgets('detail perjalanan menampilkan skenario demo 8 gerbong', (
    tester,
  ) async {
    await pumpApp(tester, location: AppRoutes.dashboard, auth: _signedIn());

    await tester.tap(find.text('KRL 1001'));
    await tester.pumpAndSettle();

    for (var number = 1; number <= 8; number++) {
      expect(find.text('Gerbong $number'), findsOneWidget);
    }
    expect(find.text('Lengang'), findsNWidgets(3));
    expect(find.text('Sedang'), findsNWidgets(2));
    expect(find.text('Padat'), findsOneWidget);
    expect(find.text('Sangat Padat'), findsOneWidget);
    expect(find.text('Belum ada laporan'), findsOneWidget);
    expect(find.text('1 laporan · terakhir 3 menit lalu'), findsOneWidget);
    expect(find.text('Diperbarui 08:00:00'), findsOneWidget);
  });

  testWidgets('detail: gagal memuat gerbong menampilkan error', (
    tester,
  ) async {
    final reports = InMemoryReportRepository(now: () => testNow)
      ..error = const AppException(AppConstants.networkErrorMessage);

    await pumpApp(
      tester,
      location: AppRoutes.tripDetail('trip-001'),
      auth: _signedIn(),
      reports: reports,
    );

    expect(find.text(AppConstants.networkErrorMessage), findsOneWidget);
    expect(find.text('Gerbong 1'), findsNothing);

    reports.error = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(find.text('Gerbong 1'), findsOneWidget);
  });

  testWidgets('mengirim lalu memperbarui laporan tanpa menggandakan', (
    tester,
  ) async {
    final reports = InMemoryReportRepository(now: () => testNow);

    await pumpApp(
      tester,
      location: AppRoutes.dashboard,
      auth: _signedIn(),
      reports: reports,
    );

    await tester.tap(find.text('KRL 1003'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada laporan'), findsNWidgets(8));

    // Kirim laporan baru untuk gerbong 2.
    await tester.tap(find.text('Gerbong 2'));
    await tester.pumpAndSettle();
    expect(find.text('Laporan Gerbong 2'), findsOneWidget);

    await tester.tap(find.text('Kirim laporan'));
    await tester.pump();
    expect(find.text('Pilih salah satu tingkat kepadatan'), findsOneWidget);

    await tester.tap(find.text('Padat'));
    await tester.pump();
    await tester.tap(find.text('Kirim laporan'));
    await tester.pumpAndSettle();

    expect(find.text('Laporan Gerbong 2'), findsNothing);
    expect(find.text('Belum ada laporan'), findsNWidgets(7));
    expect(find.text('Padat'), findsOneWidget);
    expect(find.text('1 laporan · terakhir baru saja'), findsOneWidget);

    // Perbarui laporan yang sama.
    await tester.tap(find.text('Gerbong 2'));
    await tester.pumpAndSettle();
    expect(find.text('Perbarui laporan'), findsOneWidget);

    await tester.tap(find.text('Lengang'));
    await tester.pump();
    await tester.tap(find.text('Perbarui laporan'));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada laporan'), findsNWidgets(7));
    expect(find.text('Lengang'), findsOneWidget);
    expect(find.text('Padat'), findsNothing);
    expect(find.text('1 laporan · terakhir baru saja'), findsOneWidget);
    expect(reports.submitCount, 2);
  });

  testWidgets('kirim laporan gagal menampilkan pesan dan tetap di halaman', (
    tester,
  ) async {
    final reports = InMemoryReportRepository(now: () => testNow, seedDemo: false);

    await pumpApp(
      tester,
      location: AppRoutes.report('trip-001', 3),
      auth: _signedIn(),
      reports: reports,
    );

    await tester.tap(find.text('Padat'));
    await tester.pump();

    reports.error = const AppException(AppConstants.networkErrorMessage);
    await tester.tap(find.text('Kirim laporan'));
    await tester.pumpAndSettle();

    expect(find.text(AppConstants.networkErrorMessage), findsOneWidget);
    expect(find.text('Laporan Gerbong 3'), findsOneWidget);
  });

  testWidgets('perjalanan tidak dikenal menampilkan pesan', (tester) async {
    await pumpApp(tester, location: '/trips/tidak-ada', auth: _signedIn());

    expect(find.text('Perjalanan tidak ditemukan'), findsOneWidget);
  });

  testWidgets('gerbong di luar jumlah gerbong menampilkan pesan', (
    tester,
  ) async {
    await pumpApp(
      tester,
      location: AppRoutes.report('trip-001', 99),
      auth: _signedIn(),
    );

    expect(find.text('Gerbong tidak ditemukan'), findsOneWidget);
  });
}
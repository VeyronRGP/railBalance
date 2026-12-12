import 'package:flutter_test/flutter_test.dart';
import 'package:rail_balance/app/router/app_routes.dart';
import 'package:rail_balance/features/crowd/domain/crowd_level.dart';
import 'package:rail_balance/features/trip/domain/trip_live_updates.dart';

import '../../support/fake_auth_service.dart';
import '../../support/fake_backend.dart';
import '../../support/test_app.dart';

void main() {
  testWidgets('status koneksi realtime tampil dan berubah', (tester) async {
    final live = FakeTripLiveUpdates();

    await pumpApp(
      tester,
      location: AppRoutes.tripDetail('trip-001'),
      auth: FakeAuthService(initialUser: testUser),
      live: live,
    );

    expect(find.text('Menyambung...'), findsOneWidget);

    live.emit(const LiveUpdate(status: LiveStatus.live));
    await tester.pumpAndSettle();
    expect(find.text('Langsung'), findsOneWidget);

    live.emit(const LiveUpdate(status: LiveStatus.disconnected));
    await tester.pumpAndSettle();
    expect(find.text('Terputus'), findsOneWidget);
  });

  testWidgets('perubahan realtime memuat ulang data tanpa refresh manual', (
    tester,
  ) async {
    final live = FakeTripLiveUpdates();
    final reports = InMemoryReportRepository(now: () => testNow);

    await pumpApp(
      tester,
      location: AppRoutes.tripDetail('trip-001'),
      auth: FakeAuthService(initialUser: testUser),
      reports: reports,
      live: live,
    );

    expect(find.text('Belum ada laporan'), findsOneWidget);
    expect(find.text('Padat'), findsOneWidget);

    // Pengguna lain mengirim laporan untuk gerbong 8.
    reports.addReport(
      tripId: 'trip-001',
      carriageNumber: 8,
      userId: 'other-user',
      level: CrowdLevel.padat,
    );
    live.emit(const LiveUpdate(status: LiveStatus.live, dataChanged: true));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada laporan'), findsNothing);
    expect(find.text('Padat'), findsNWidgets(2));
  });

  testWidgets('koneksi pulih memuat ulang data yang terlewat', (tester) async {
    final live = FakeTripLiveUpdates();
    final reports = InMemoryReportRepository(now: () => testNow);

    await pumpApp(
      tester,
      location: AppRoutes.tripDetail('trip-001'),
      auth: FakeAuthService(initialUser: testUser),
      reports: reports,
      live: live,
    );

    live.emit(const LiveUpdate(status: LiveStatus.live));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada laporan'), findsOneWidget);

    // Koneksi terputus, data berubah di server, lalu koneksi tersambung lagi.
    live.emit(const LiveUpdate(status: LiveStatus.disconnected));
    await tester.pumpAndSettle();

    reports.addReport(
      tripId: 'trip-001',
      carriageNumber: 8,
      userId: 'other-user',
      level: CrowdLevel.sangatPadat,
    );

    live.emit(const LiveUpdate(status: LiveStatus.live));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada laporan'), findsNothing);
    expect(find.text('Sangat Padat'), findsNWidgets(2));
    expect(find.text('Langsung'), findsOneWidget);
  });
}
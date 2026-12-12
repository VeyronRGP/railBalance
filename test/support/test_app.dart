import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rail_balance/app/app.dart';
import 'package:rail_balance/app/router/app_router.dart';
import 'package:rail_balance/features/auth/application/auth_providers.dart';
import 'package:rail_balance/features/auth/domain/auth_service.dart';
import 'package:rail_balance/features/profile/application/profile_providers.dart';
import 'package:rail_balance/features/profile/domain/profile_repository.dart';
import 'package:rail_balance/features/report/application/report_providers.dart';
import 'package:rail_balance/features/report/domain/report_repository.dart';
import 'package:rail_balance/features/trip/application/trip_providers.dart';
import 'package:rail_balance/features/trip/domain/trip_live_updates.dart';
import 'package:rail_balance/features/trip/domain/trip_repository.dart';

import 'fake_auth_service.dart';
import 'fake_backend.dart';

/// Waktu tetap untuk test.
final testNow = DateTime(2026, 12, 11, 8, 0);

/// Menjalankan aplikasi dengan layanan tiruan, lalu membuka [location].
///
/// Tanpa parameter, pengguna belum masuk. Untuk pengguna yang sudah masuk,
/// berikan `FakeAuthService(initialUser: testUser)`.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  String location = '/',
  AuthService? auth,
  TripRepository? trips,
  ReportRepository? reports,
  ProfileRepository? profile,
  TripLiveUpdates? live,
}) async {
  tester.view.physicalSize = const Size(1080, 4800);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      retry: (retryCount, error) => null,
      overrides: [
        clockProvider.overrideWithValue(() => testNow),
        authServiceProvider.overrideWithValue(auth ?? FakeAuthService()),
        tripRepositoryProvider.overrideWithValue(
          trips ?? InMemoryTripRepository(),
        ),
        reportRepositoryProvider.overrideWithValue(
          reports ?? InMemoryReportRepository(now: () => testNow),
        ),
        profileRepositoryProvider.overrideWithValue(
          profile ?? FakeProfileRepository(),
        ),
        tripLiveUpdatesProvider.overrideWithValue(
          live ?? FakeTripLiveUpdates(),
        ),
      ],
      child: RailBalanceApp(theme: ThemeData(useMaterial3: true)),
    ),
  );
  await tester.pumpAndSettle();

  final container = ProviderScope.containerOf(
    tester.element(find.byType(RailBalanceApp)),
  );
  container.read(routerProvider).go(location);
  await tester.pumpAndSettle();
  return container;
}
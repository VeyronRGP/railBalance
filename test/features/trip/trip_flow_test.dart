import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rail_balance/app/app.dart';
import 'package:rail_balance/app/router/app_router.dart';
import 'package:rail_balance/app/router/app_routes.dart';
import 'package:rail_balance/features/report/application/report_providers.dart';

Future<ProviderContainer> _pumpAt(WidgetTester tester, String location) async {
  tester.view.physicalSize = const Size(1080, 4800);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);

  final fixedNow = DateTime(2026, 12, 11, 8, 0);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [clockProvider.overrideWithValue(() => fixedNow)],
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

void main() {
  testWidgets('dashboard menampilkan daftar perjalanan', (tester) async {
    await _pumpAt(tester, AppRoutes.dashboard);

    expect(find.text('Pilih perjalanan'), findsOneWidget);
    expect(find.text('KRL 1001'), findsOneWidget);
    expect(find.text('KRL 1003'), findsOneWidget);
    expect(find.text('KRL 1002'), findsOneWidget);
  });

  testWidgets('detail perjalanan menampilkan skenario demo 8 gerbong', (
    tester,
  ) async {
    await _pumpAt(tester, AppRoutes.dashboard);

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
  });

  testWidgets('mengirim lalu memperbarui laporan tanpa menggandakan', (
    tester,
  ) async {
    await _pumpAt(tester, AppRoutes.dashboard);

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
  });

  testWidgets('perjalanan tidak dikenal menampilkan pesan', (tester) async {
    await _pumpAt(tester, '/trips/tidak-ada');

    expect(find.text('Perjalanan tidak ditemukan'), findsOneWidget);
  });

  testWidgets('gerbong di luar jumlah gerbong menampilkan pesan', (
    tester,
  ) async {
    await _pumpAt(tester, AppRoutes.report('trip-001', 99));

    expect(find.text('Gerbong tidak ditemukan'), findsOneWidget);
  });
}
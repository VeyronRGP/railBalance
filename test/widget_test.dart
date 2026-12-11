import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rail_balance/app/app.dart';
import 'package:rail_balance/app/router/app_router.dart';

/// Tema polos agar test tidak mencoba mengunduh font Google Fonts.
ThemeData _testTheme() => ThemeData(useMaterial3: true);

void _usePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('menampilkan halaman awal RailBalance', (tester) async {
    _usePhoneViewport(tester);

    await tester.pumpWidget(
      ProviderScope(child: RailBalanceApp(theme: _testTheme())),
    );
    await tester.pumpAndSettle();

    expect(find.text('RailBalance'), findsOneWidget);
    expect(find.text('Pilih gerbong yang lebih lega.'), findsOneWidget);
    expect(find.text('Laporan penumpang'), findsOneWidget);
    expect(find.text('Estimasi kepadatan'), findsOneWidget);
    expect(find.text('Rekomendasi gerbong'), findsOneWidget);
    expect(find.text('Lengang'), findsOneWidget);
    expect(find.text('Sedang'), findsOneWidget);
    expect(find.text('Padat'), findsOneWidget);
    expect(find.text('Sangat Padat'), findsOneWidget);
  });

  testWidgets('route tidak dikenal menampilkan halaman error', (tester) async {
    _usePhoneViewport(tester);

    await tester.pumpWidget(
      ProviderScope(child: RailBalanceApp(theme: _testTheme())),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(RailBalanceApp)),
    );
    container.read(routerProvider).go('/tidak-ada');
    await tester.pumpAndSettle();

    expect(find.text('Halaman tidak ditemukan'), findsOneWidget);

    await tester.tap(find.text('Kembali ke beranda'));
    await tester.pumpAndSettle();

    expect(find.text('Pilih gerbong yang lebih lega.'), findsOneWidget);
  });
}
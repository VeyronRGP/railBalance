import 'package:flutter_test/flutter_test.dart';

import 'support/test_app.dart';

void main() {
  testWidgets('menampilkan halaman awal RailBalance', (tester) async {
    await pumpApp(tester);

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
    await pumpApp(tester, location: '/tidak-ada');

    expect(find.text('Halaman tidak ditemukan'), findsOneWidget);

    await tester.tap(find.text('Kembali ke beranda'));
    await tester.pumpAndSettle();

    expect(find.text('Pilih gerbong yang lebih lega.'), findsOneWidget);
  });
}
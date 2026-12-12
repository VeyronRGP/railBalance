import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_service.dart';
import '../../support/test_app.dart';

void main() {
  testWidgets('belum masuk: dashboard dialihkan ke halaman masuk', (
    tester,
  ) async {
    await pumpApp(tester, location: '/dashboard');

    expect(find.text('Selamat datang kembali'), findsOneWidget);
    expect(find.text('Dashboard'), findsNothing);
  });

  testWidgets('belum masuk: halaman perjalanan dialihkan ke halaman masuk', (
    tester,
  ) async {
    await pumpApp(tester, location: '/trips/trip-001');

    expect(find.text('Selamat datang kembali'), findsOneWidget);
  });

  testWidgets('sudah masuk: halaman masuk dialihkan ke dashboard', (
    tester,
  ) async {
    await pumpApp(
      tester,
      location: '/login',
      auth: FakeAuthService(initialUser: testUser),
    );

    expect(find.text('Dashboard'), findsOneWidget);
  });

  testWidgets('sudah masuk: beranda dialihkan ke dashboard', (tester) async {
    await pumpApp(
      tester,
      location: '/',
      auth: FakeAuthService(initialUser: testUser),
    );

    expect(find.text('Dashboard'), findsOneWidget);
  });

  testWidgets('keluar mengembalikan ke beranda', (tester) async {
    await pumpApp(
      tester,
      location: '/dashboard',
      auth: FakeAuthService(initialUser: testUser),
    );

    await tester.tap(find.byTooltip('Keluar'));
    await tester.pumpAndSettle();

    expect(find.text('Pilih gerbong yang lebih lega.'), findsOneWidget);
  });

  testWidgets('sesi berakhir saat di dashboard: dialihkan ke halaman masuk', (
    tester,
  ) async {
    final auth = FakeAuthService(initialUser: testUser);
    await pumpApp(tester, location: '/dashboard', auth: auth);
    expect(find.text('Dashboard'), findsOneWidget);

    // Sesi dihentikan dari luar layar (misalnya token kedaluwarsa).
    // Jangan di-await sebelum pump: jam test palsu baru maju saat pump.
    final signOut = auth.signOut();
    await tester.pumpAndSettle();
    await signOut;

    expect(find.text('Selamat datang kembali'), findsOneWidget);
  });
}
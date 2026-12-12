import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rail_balance/features/auth/domain/auth_service.dart';

import '../../support/fake_auth_service.dart';
import '../../support/test_app.dart';

/// Layanan yang selalu gagal, untuk menguji tampilan pesan error.
class _FailingAuthService implements AuthService {
  const _FailingAuthService();

  @override
  AuthUser? get currentUser => null;

  @override
  Stream<AuthUser?> get authStateChanges => const Stream<AuthUser?>.empty();

  @override
  Future<void> signIn({required String email, required String password}) async {
    throw const AuthException('Email atau kata sandi salah.');
  }

  @override
  Future<SignUpOutcome> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    throw const AuthException('Pendaftaran gagal.');
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    throw const AuthException('Gagal mengirim tautan.');
  }

  @override
  Future<void> signOut() async {}
}

void main() {
  testWidgets('beranda: tombol Masuk membuka halaman masuk', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang kembali'), findsOneWidget);
  });

  testWidgets('beranda: tombol Daftar membuka halaman daftar', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Buat akun baru'), findsOneWidget);
  });

  testWidgets('login: form kosong menampilkan pesan validasi', (tester) async {
    await pumpApp(tester, location: '/login');

    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pump();

    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi'), findsOneWidget);
  });

  testWidgets('login: berhasil menuju dashboard', (tester) async {
    await pumpApp(tester, location: '/login');

    await tester.enterText(find.byType(TextFormField).at(0), 'budi@mail.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'abcd1234');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Halo, Penumpang A'), findsOneWidget);
  });

  testWidgets('login: kegagalan layanan menampilkan pesan error', (
    tester,
  ) async {
    await pumpApp(
      tester,
      location: '/login',
      auth: const _FailingAuthService(),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'budi@mail.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'abcd1234');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Email atau kata sandi salah.'), findsOneWidget);
    expect(find.text('Dashboard'), findsNothing);
  });

  testWidgets('daftar: konfirmasi kata sandi tidak cocok ditolak', (
    tester,
  ) async {
    await pumpApp(tester, location: '/register');

    await tester.enterText(find.byType(TextFormField).at(0), 'Budi Santoso');
    await tester.enterText(find.byType(TextFormField).at(1), 'budi@mail.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'abcd1234');
    await tester.enterText(find.byType(TextFormField).at(3), 'abcd9999');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Daftar'));
    await tester.pump();

    expect(find.text('Konfirmasi kata sandi tidak cocok'), findsOneWidget);
  });

  testWidgets('daftar: perlu konfirmasi email, kembali ke halaman masuk', (
    tester,
  ) async {
    await pumpApp(tester, location: '/register');

    await tester.enterText(find.byType(TextFormField).at(0), 'Budi Santoso');
    await tester.enterText(find.byType(TextFormField).at(1), 'budi@mail.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'abcd1234');
    await tester.enterText(find.byType(TextFormField).at(3), 'abcd1234');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang kembali'), findsOneWidget);
  });

  testWidgets('daftar: langsung aktif, menuju dashboard', (tester) async {
    await pumpApp(
      tester,
      location: '/register',
      auth: FakeAuthService(signUpOutcome: SignUpOutcome.signedIn),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'Budi Santoso');
    await tester.enterText(find.byType(TextFormField).at(1), 'budi@mail.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'abcd1234');
    await tester.enterText(find.byType(TextFormField).at(3), 'abcd1234');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsOneWidget);
  });

  testWidgets('lupa kata sandi: menampilkan konfirmasi terkirim', (
    tester,
  ) async {
    await pumpApp(tester, location: '/forgot-password');

    await tester.enterText(find.byType(TextFormField).at(0), 'budi@mail.com');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Kirim tautan'));
    await tester.pumpAndSettle();

    expect(find.text('Tautan reset terkirim'), findsOneWidget);
  });
}
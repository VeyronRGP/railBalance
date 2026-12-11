import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rail_balance/app/app.dart';
import 'package:rail_balance/app/router/app_router.dart';
import 'package:rail_balance/features/auth/application/auth_providers.dart';
import 'package:rail_balance/features/auth/data/fake_auth_service.dart';
import 'package:rail_balance/features/auth/domain/auth_service.dart';

/// Layanan yang selalu gagal, untuk menguji tampilan pesan error.
class _FailingAuthService implements AuthService {
  const _FailingAuthService();

  @override
  Future<void> signIn({required String email, required String password}) async {
    throw const AuthException('Email atau kata sandi salah.');
  }

  @override
  Future<void> signUp({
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
}

Future<void> _pumpAt(
  WidgetTester tester,
  String location, {
  AuthService? service,
}) async {
  tester.view.physicalSize = const Size(1080, 3600);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authServiceProvider.overrideWithValue(
          service ?? const FakeAuthService(delay: Duration.zero),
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
}

void main() {
  testWidgets('beranda: tombol Masuk membuka halaman masuk', (tester) async {
    await _pumpAt(tester, '/');

    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang kembali'), findsOneWidget);
  });

  testWidgets('beranda: tombol Daftar membuka halaman daftar', (tester) async {
    await _pumpAt(tester, '/');

    await tester.tap(find.widgetWithText(OutlinedButton, 'Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Buat akun baru'), findsOneWidget);
  });

  testWidgets('login: form kosong menampilkan pesan validasi', (tester) async {
    await _pumpAt(tester, '/login');

    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pump();

    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi'), findsOneWidget);
  });

  testWidgets('login: berhasil menuju dashboard', (tester) async {
    await _pumpAt(tester, '/login');

    await tester.enterText(find.byType(TextFormField).at(0), 'budi@mail.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'abcd1234');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsOneWidget);
  });

  testWidgets('login: kegagalan layanan menampilkan pesan error', (
    tester,
  ) async {
    await _pumpAt(tester, '/login', service: const _FailingAuthService());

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
    await _pumpAt(tester, '/register');

    await tester.enterText(find.byType(TextFormField).at(0), 'Budi Santoso');
    await tester.enterText(find.byType(TextFormField).at(1), 'budi@mail.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'abcd1234');
    await tester.enterText(find.byType(TextFormField).at(3), 'abcd9999');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Daftar'));
    await tester.pump();

    expect(find.text('Konfirmasi kata sandi tidak cocok'), findsOneWidget);
  });

  testWidgets('daftar: berhasil kembali ke halaman masuk', (tester) async {
    await _pumpAt(tester, '/register');

    await tester.enterText(find.byType(TextFormField).at(0), 'Budi Santoso');
    await tester.enterText(find.byType(TextFormField).at(1), 'budi@mail.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'abcd1234');
    await tester.enterText(find.byType(TextFormField).at(3), 'abcd1234');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang kembali'), findsOneWidget);
  });

  testWidgets('lupa kata sandi: menampilkan konfirmasi terkirim', (
    tester,
  ) async {
    await _pumpAt(tester, '/forgot-password');

    await tester.enterText(find.byType(TextFormField).at(0), 'budi@mail.com');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Kirim tautan'));
    await tester.pumpAndSettle();

    expect(find.text('Tautan reset terkirim'), findsOneWidget);
  });
}
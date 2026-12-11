/// Error yang ditampilkan ke pengguna saat proses autentikasi gagal.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => 'AuthException: $message';
}

/// Kontrak layanan autentikasi.
///
/// Saat ini diimplementasikan oleh `FakeAuthService` (simulasi). Pada tahap
/// integrasi backend, implementasi Supabase menggantikannya tanpa mengubah
/// layar.
abstract class AuthService {
  Future<void> signIn({required String email, required String password});

  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> sendPasswordReset({required String email});
}
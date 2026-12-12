/// Error yang ditampilkan ke pengguna saat proses autentikasi gagal.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => 'AuthException: $message';
}

/// Pengguna yang sedang masuk.
class AuthUser {
  const AuthUser({required this.id, required this.email});

  final String id;
  final String? email;
}

/// Hasil pendaftaran akun.
enum SignUpOutcome {
  /// Akun langsung aktif dan pengguna sudah masuk.
  signedIn,

  /// Pengguna harus mengonfirmasi email sebelum bisa masuk.
  confirmationRequired,
}

/// Kontrak layanan autentikasi.
abstract class AuthService {
  /// Pengguna saat ini, atau `null` jika belum masuk.
  AuthUser? get currentUser;

  /// Aliran perubahan status masuk/keluar.
  Stream<AuthUser?> get authStateChanges;

  Future<void> signIn({required String email, required String password});

  Future<SignUpOutcome> signUp({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> sendPasswordReset({required String email});

  Future<void> signOut();
}
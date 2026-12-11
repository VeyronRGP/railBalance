import '../domain/auth_service.dart';

/// Implementasi simulasi: tidak menghubungi server dan selalu berhasil
/// setelah jeda singkat.
class FakeAuthService implements AuthService {
  const FakeAuthService({this.delay = const Duration(milliseconds: 700)});

  final Duration delay;

  @override
  Future<void> signIn({required String email, required String password}) {
    return Future<void>.delayed(delay);
  }

  @override
  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
  }) {
    return Future<void>.delayed(delay);
  }

  @override
  Future<void> sendPasswordReset({required String email}) {
    return Future<void>.delayed(delay);
  }
}
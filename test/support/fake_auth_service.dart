import 'dart:async';

import 'package:rail_balance/features/auth/domain/auth_service.dart';

/// Pengguna siap pakai untuk test yang membutuhkan sesi aktif.
const testUser = AuthUser(
  id: 'fake-user',
  email: 'penumpang.a@railbalance.test',
);

/// Implementasi [AuthService] untuk test: tidak menghubungi server.
class FakeAuthService implements AuthService {
  FakeAuthService({
    AuthUser? initialUser,
    this.delay = Duration.zero,
    this.signUpOutcome = SignUpOutcome.confirmationRequired,
  }) : _user = initialUser;

  final Duration delay;
  final SignUpOutcome signUpOutcome;

  AuthUser? _user;
  final _controller = StreamController<AuthUser?>.broadcast();

  void _setUser(AuthUser? user) {
    _user = user;
    _controller.add(user);
  }

  @override
  AuthUser? get currentUser => _user;

  @override
  Stream<AuthUser?> get authStateChanges => _controller.stream;

  @override
  Future<void> signIn({required String email, required String password}) async {
    await Future<void>.delayed(delay);
    _setUser(AuthUser(id: testUser.id, email: email));
  }

  @override
  Future<SignUpOutcome> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    if (signUpOutcome == SignUpOutcome.signedIn) {
      _setUser(AuthUser(id: testUser.id, email: email));
    }
    return signUpOutcome;
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    await Future<void>.delayed(delay);
  }

  @override
  Future<void> signOut() async {
    await Future<void>.delayed(delay);
    _setUser(null);
  }
}
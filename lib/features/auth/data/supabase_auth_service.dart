import 'package:supabase_flutter/supabase_flutter.dart' as supa;

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/auth_service.dart';

/// Implementasi [AuthService] memakai Supabase Auth.
class SupabaseAuthService implements AuthService {
  SupabaseAuthService(this._client);

  final supa.SupabaseClient _client;

  AuthUser? _map(supa.User? user) {
    if (user == null) return null;
    return AuthUser(id: user.id, email: user.email);
  }

  @override
  AuthUser? get currentUser => _map(_client.auth.currentUser);

  @override
  Stream<AuthUser?> get authStateChanges {
    return _client.auth.onAuthStateChange
        .map((state) => _map(state.session?.user))
        .distinct((a, b) => a?.id == b?.id);
  }

  @override
  Future<void> signIn({required String email, required String password}) {
    return _run(() async {
      await _client.auth.signInWithPassword(email: email, password: password);
    });
  }

  @override
  Future<SignUpOutcome> signUp({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _run(() async {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName},
      );
      return response.session == null
          ? SignUpOutcome.confirmationRequired
          : SignUpOutcome.signedIn;
    });
  }

  @override
  Future<void> sendPasswordReset({required String email}) {
    return _run(() async {
      await _client.auth.resetPasswordForEmail(email);
    });
  }

  @override
  Future<void> signOut() {
    return _run(() async {
      await _client.auth.signOut();
    });
  }

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on supa.AuthRetryableFetchException {
      throw const AuthException(AppConstants.networkErrorMessage);
    } on supa.AuthException catch (e) {
      throw AuthException(_messageFor(e));
    } catch (e) {
      if (isNetworkError(e)) {
        throw const AuthException(AppConstants.networkErrorMessage);
      }
      rethrow;
    }
  }

  String _messageFor(supa.AuthException e) {
    switch (e.code) {
      case 'invalid_credentials':
        return 'Email atau kata sandi salah.';
      case 'email_not_confirmed':
        return 'Email belum dikonfirmasi. Periksa kotak masuk emailmu.';
      case 'user_already_exists':
      case 'email_exists':
        return 'Email sudah terdaftar. Silakan masuk.';
      case 'weak_password':
        return 'Kata sandi terlalu lemah.';
      case 'over_request_rate_limit':
      case 'over_email_send_rate_limit':
        return 'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.';
    }

    final message = e.message.toLowerCase();
    if (message.contains('invalid login credentials')) {
      return 'Email atau kata sandi salah.';
    }
    if (message.contains('already registered')) {
      return 'Email sudah terdaftar. Silakan masuk.';
    }
    return 'Autentikasi gagal. Silakan coba lagi.';
  }
}
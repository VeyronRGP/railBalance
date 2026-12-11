import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/fake_auth_service.dart';
import '../domain/auth_service.dart';

/// Layanan autentikasi yang dipakai aplikasi.
///
/// Sementara memakai simulasi. Ganti dengan implementasi Supabase pada
/// tahap integrasi backend.
final authServiceProvider = Provider<AuthService>((ref) {
  return const FakeAuthService();
});
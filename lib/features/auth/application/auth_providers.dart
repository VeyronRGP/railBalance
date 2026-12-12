import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../data/supabase_auth_service.dart';
import '../domain/auth_service.dart';

/// Layanan autentikasi yang dipakai aplikasi (Supabase Auth).
final authServiceProvider = Provider<AuthService>((ref) {
  return SupabaseAuthService(ref.watch(supabaseClientProvider));
});

/// Aliran pengguna yang sedang masuk (`null` jika belum masuk).
final authUserProvider = StreamProvider<AuthUser?>((ref) async* {
  final service = ref.watch(authServiceProvider);
  yield service.currentUser;
  yield* service.authStateChanges;
});

/// Pengguna saat ini, atau `null` jika belum masuk.
final currentUserProvider = Provider<AuthUser?>((ref) {
  final service = ref.watch(authServiceProvider);
  return ref.watch(authUserProvider).when(
        data: (user) => user,
        loading: () => service.currentUser,
        error: (_, _) => service.currentUser,
      );
});
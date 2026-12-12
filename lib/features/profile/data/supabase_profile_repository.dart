import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/supabase/supabase_guard.dart';
import '../domain/profile.dart';
import '../domain/profile_repository.dart';

class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Profile> fetchMyProfile() {
    return guardSupabase(() async {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        throw const AppException(AppConstants.sessionExpiredMessage);
      }

      final row = await _client
          .from('profiles')
          .select('id, full_name, role')
          .eq('id', userId)
          .single();

      return Profile(
        id: row['id'] as String,
        fullName: row['full_name'] as String,
        role: UserRole.fromName(row['role'] as String?),
      );
    });
  }
}
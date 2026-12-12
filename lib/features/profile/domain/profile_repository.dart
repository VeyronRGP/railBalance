import 'profile.dart';

abstract class ProfileRepository {
  /// Profil pengguna yang sedang masuk.
  Future<Profile> fetchMyProfile();
}
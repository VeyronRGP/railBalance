enum UserRole {
  passenger,
  admin;

  static UserRole fromName(String? name) {
    return name == 'admin' ? UserRole.admin : UserRole.passenger;
  }
}

/// Profil pengguna dari tabel `profiles`.
class Profile {
  const Profile({
    required this.id,
    required this.fullName,
    required this.role,
  });

  final String id;
  final String fullName;
  final UserRole role;
}
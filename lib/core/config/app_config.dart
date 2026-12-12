import 'dart:convert';

/// Konfigurasi koneksi Supabase yang dibaca dari `--dart-define`.
///
/// Aplikasi hanya boleh memakai publishable/anon key. Kunci rahasia
/// (secret/service_role) ditolak.
class AppConfig {
  const AppConfig({
    required this.supabaseUrl,
    required this.supabasePublishableKey,
  });

  factory AppConfig.fromEnvironment() {
    return const AppConfig(
      supabaseUrl: String.fromEnvironment('SUPABASE_URL'),
      supabasePublishableKey: String.fromEnvironment(
        'SUPABASE_PUBLISHABLE_KEY',
      ),
    );
  }

  final String supabaseUrl;
  final String supabasePublishableKey;

  /// Mengembalikan pesan masalah, atau `null` jika konfigurasi valid.
  String? validate() {
    if (supabaseUrl.isEmpty || supabasePublishableKey.isEmpty) {
      return 'SUPABASE_URL dan SUPABASE_PUBLISHABLE_KEY belum diisi.';
    }

    final uri = Uri.tryParse(supabaseUrl);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return 'SUPABASE_URL harus berupa alamat https yang valid.';
    }

    if (_isSecretKey(supabasePublishableKey)) {
      return 'Kunci rahasia (secret/service_role) terdeteksi. Aplikasi hanya '
          'boleh memakai publishable atau anon key.';
    }

    return null;
  }

  static bool _isSecretKey(String key) {
    if (key.startsWith('sb_secret_')) return true;

    final parts = key.split('.');
    if (parts.length != 3) return false;

    try {
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final data = jsonDecode(payload);
      return data is Map && data['role'] == 'service_role';
    } catch (_) {
      return false;
    }
  }
}
/// Fungsi validasi untuk form. Setiap fungsi mengembalikan pesan error
/// (String) jika tidak valid, atau `null` jika valid.
class Validators {
  Validators._();

  static final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9\-]+(\.[A-Za-z0-9\-]+)*\.[A-Za-z]{2,}$',
  );
  static final RegExp _letterPattern = RegExp(r'[A-Za-z]');
  static final RegExp _digitPattern = RegExp(r'\d');

  static String? fullName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Nama lengkap wajib diisi';
    if (text.length < 3) return 'Nama minimal 3 karakter';
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Email wajib diisi';
    if (!_emailPattern.hasMatch(text)) return 'Format email tidak valid';
    return null;
  }

  /// Untuk login: kata sandi hanya perlu terisi.
  static String? passwordRequired(String? value) {
    if (value == null || value.isEmpty) return 'Kata sandi wajib diisi';
    return null;
  }

  /// Untuk pendaftaran: minimal 8 karakter, mengandung huruf dan angka.
  static String? newPassword(String? value) {
    if (value == null || value.isEmpty) return 'Kata sandi wajib diisi';
    if (value.length < 8) return 'Kata sandi minimal 8 karakter';
    if (!_letterPattern.hasMatch(value) || !_digitPattern.hasMatch(value)) {
      return 'Kata sandi harus mengandung huruf dan angka';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi kata sandi wajib diisi';
    }
    if (value != original) return 'Konfirmasi kata sandi tidak cocok';
    return null;
  }
}
/// Konstanta teks umum aplikasi RailBalance.
class AppConstants {
  AppConstants._();

  static const String appName = 'RailBalance';
  static const String tagline = 'Pilih gerbong yang lebih lega.';
  static const String description =
      'Prototype crowdsourcing kepadatan gerbong KRL. Penumpang melaporkan '
      'kondisi gerbong, lalu sistem menghitung estimasi dan merekomendasikan '
      'gerbong yang lebih nyaman.';
  static const String prototypeNotice =
      'Versi prototype. Seluruh data adalah simulasi dan bukan data '
      'operasional real-time.';

  static const String genericErrorMessage =
      'Terjadi kesalahan. Silakan coba lagi.';
  static const String networkErrorMessage =
      'Tidak dapat terhubung ke server. Periksa koneksi internet lalu coba '
      'lagi.';
  static const String sessionExpiredMessage =
      'Sesi berakhir. Silakan masuk lagi.';
}
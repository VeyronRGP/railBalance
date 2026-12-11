/// Format waktu untuk tampilan.
class TimeFormatter {
  TimeFormatter._();

  /// Waktu relatif dalam bahasa Indonesia, misalnya "5 menit lalu".
  static String relative(DateTime time, DateTime now) {
    final diff = now.difference(time);
    if (diff.isNegative || diff.inSeconds < 60) return 'baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    return '${diff.inDays} hari lalu';
  }
}
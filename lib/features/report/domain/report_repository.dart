import '../../crowd/domain/crowd_level.dart';
import '../../trip/domain/carriage_summary.dart';

/// Laporan milik pengguna aktif untuk satu gerbong.
class MyReport {
  const MyReport({required this.level, required this.updatedAt});

  final CrowdLevel level;
  final DateTime updatedAt;
}

abstract class ReportRepository {
  /// Ringkasan laporan aktif per gerbong (agregat, tanpa data pengguna).
  Future<List<CarriageSummary>> fetchCarriageSummaries(String tripId);

  /// Laporan milik pengguna aktif untuk satu gerbong, atau `null`.
  Future<MyReport?> fetchMyReport({
    required String tripId,
    required int carriageNumber,
  });

  /// Mengirim laporan. Jika pengguna sudah melapor untuk gerbong yang sama,
  /// laporan itu diperbarui (server menjamin tidak ada baris ganda).
  Future<void> submitReport({
    required String tripId,
    required int carriageNumber,
    required CrowdLevel level,
  });
}
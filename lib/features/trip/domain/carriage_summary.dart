import '../../crowd/domain/crowd_level.dart';

/// Ringkasan laporan aktif untuk satu gerbong pada satu perjalanan.
///
/// Berasal dari agregat server, tanpa data pengguna.
class CarriageSummary {
  const CarriageSummary({
    required this.carriageNumber,
    required this.reportCount,
    this.latestLevel,
    this.latestAt,
  });

  final int carriageNumber;
  final int reportCount;

  /// Level laporan terbaru, atau `null` jika belum ada laporan.
  final CrowdLevel? latestLevel;

  /// Waktu laporan terbaru, atau `null` jika belum ada laporan.
  final DateTime? latestAt;
}
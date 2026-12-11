import '../../crowd/domain/crowd_report.dart';

/// Ringkasan laporan untuk satu gerbong pada satu perjalanan.
class CarriageSummary {
  const CarriageSummary({
    required this.carriageNumber,
    required this.reportCount,
    required this.latest,
  });

  final int carriageNumber;
  final int reportCount;

  /// Laporan terbaru, atau `null` jika belum ada laporan.
  final CrowdReport? latest;
}
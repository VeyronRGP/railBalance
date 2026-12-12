import 'carriage_summary.dart';

/// Hasil pengambilan data gerbong beserta waktu pengambilannya, agar layar
/// dapat menunjukkan kapan data terakhir diperbarui.
class TripSnapshot {
  const TripSnapshot({required this.carriages, required this.fetchedAt});

  final List<CarriageSummary> carriages;
  final DateTime fetchedAt;
}
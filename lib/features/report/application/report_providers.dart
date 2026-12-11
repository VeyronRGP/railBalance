import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../crowd/domain/crowd_level.dart';
import '../../crowd/domain/crowd_report.dart';
import '../../trip/application/trip_providers.dart';
import '../../trip/data/simulation_data.dart';
import '../../trip/domain/carriage_summary.dart';

/// Sumber waktu "sekarang". Bisa di-override pada test agar deterministik.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Id pengguna aktif. Sementara tetap, sampai autentikasi sungguhan
/// terhubung.
final currentUserIdProvider = Provider<String>((ref) => 'demo-user');

/// Daftar semua laporan (simulasi, disimpan di memori).
class ReportsNotifier extends Notifier<List<CrowdReport>> {
  @override
  List<CrowdReport> build() {
    return SimulationData.seedReports(ref.read(clockProvider)());
  }

  /// Mengirim laporan. Jika pengguna aktif sudah melaporkan gerbong yang
  /// sama pada perjalanan yang sama, laporan itu diperbarui (tidak dibuat
  /// ganda).
  ///
  /// Mengembalikan `true` jika memperbarui laporan yang ada, `false` jika
  /// membuat laporan baru.
  bool submit({
    required String tripId,
    required int carriageNumber,
    required CrowdLevel level,
  }) {
    final now = ref.read(clockProvider)();
    final userId = ref.read(currentUserIdProvider);

    final index = state.indexWhere(
      (report) =>
          report.tripId == tripId &&
          report.carriageNumber == carriageNumber &&
          report.userId == userId,
    );

    if (index >= 0) {
      final updated = [...state];
      updated[index] = state[index].copyWith(level: level, reportedAt: now);
      state = updated;
      return true;
    }

    state = [
      ...state,
      CrowdReport(
        id: 'local-${now.microsecondsSinceEpoch}-${state.length}',
        tripId: tripId,
        carriageNumber: carriageNumber,
        userId: userId,
        level: level,
        reportedAt: now,
      ),
    ];
    return false;
  }
}

final reportsProvider = NotifierProvider<ReportsNotifier, List<CrowdReport>>(
  ReportsNotifier.new,
);

/// Ringkasan per gerbong untuk satu perjalanan, berurutan dari gerbong 1.
final carriageSummariesProvider =
    Provider.family<List<CarriageSummary>, String>((ref, tripId) {
  final trip = ref.watch(tripByIdProvider(tripId));
  if (trip == null) return const [];

  final reports = ref
      .watch(reportsProvider)
      .where((report) => report.tripId == tripId)
      .toList();

  return [
    for (var number = 1; number <= trip.carriageCount; number++)
      _summarize(number, reports),
  ];
});

CarriageSummary _summarize(int carriageNumber, List<CrowdReport> reports) {
  final forCarriage = reports
      .where((report) => report.carriageNumber == carriageNumber)
      .toList()
    ..sort((a, b) => b.reportedAt.compareTo(a.reportedAt));

  return CarriageSummary(
    carriageNumber: carriageNumber,
    reportCount: forCarriage.length,
    latest: forCarriage.isEmpty ? null : forCarriage.first,
  );
}

/// Laporan milik pengguna aktif untuk satu gerbong, atau `null`.
final myReportProvider = Provider.family<CrowdReport?,
    ({String tripId, int carriageNumber})>((ref, key) {
  final userId = ref.watch(currentUserIdProvider);

  for (final report in ref.watch(reportsProvider)) {
    if (report.tripId == key.tripId &&
        report.carriageNumber == key.carriageNumber &&
        report.userId == userId) {
      return report;
    }
  }
  return null;
});
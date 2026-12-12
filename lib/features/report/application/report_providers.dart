import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../../trip/domain/trip_snapshot.dart';
import '../data/supabase_report_repository.dart';
import '../domain/report_repository.dart';

/// Sumber waktu "sekarang". Bisa di-override pada test agar deterministik.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return SupabaseReportRepository(ref.watch(supabaseClientProvider));
});

/// Ringkasan gerbong untuk satu perjalanan beserta waktu pengambilannya.
final carriageSummariesProvider =
    FutureProvider.autoDispose.family<TripSnapshot, String>((
  ref,
  tripId,
) async {
  final carriages =
      await ref.watch(reportRepositoryProvider).fetchCarriageSummaries(tripId);
  return TripSnapshot(carriages: carriages, fetchedAt: ref.read(clockProvider)());
});

/// Kunci untuk satu gerbong pada satu perjalanan.
typedef ReportKey = ({String tripId, int carriageNumber});

/// Laporan milik pengguna aktif untuk satu gerbong (`null` jika belum ada).
final myReportProvider =
    FutureProvider.autoDispose.family<MyReport?, ReportKey>((ref, key) {
  return ref.watch(reportRepositoryProvider).fetchMyReport(
        tripId: key.tripId,
        carriageNumber: key.carriageNumber,
      );
});
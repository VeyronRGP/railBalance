import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/supabase/supabase_guard.dart';
import '../../crowd/domain/crowd_level.dart';
import '../../trip/domain/carriage_summary.dart';
import '../domain/report_repository.dart';

class SupabaseReportRepository implements ReportRepository {
  SupabaseReportRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<CarriageSummary>> fetchCarriageSummaries(String tripId) {
    return guardSupabase(() async {
      final rows = await _client.rpc(
        'carriage_report_summary',
        params: {'p_trip_id': tripId},
      );

      return (rows as List)
          .map((row) => _toSummary(row as Map<String, dynamic>))
          .toList();
    });
  }

  @override
  Future<MyReport?> fetchMyReport({
    required String tripId,
    required int carriageNumber,
  }) {
    return guardSupabase(() async {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        throw const AppException(AppConstants.sessionExpiredMessage);
      }

      final row = await _client
          .from('crowd_reports')
          .select('level, updated_at')
          .eq('trip_id', tripId)
          .eq('carriage_number', carriageNumber)
          .eq('user_id', userId)
          .maybeSingle();

      if (row == null) return null;

      final level = CrowdLevel.fromScore((row['level'] as num).toInt());
      if (level == null) return null;

      return MyReport(
        level: level,
        updatedAt: DateTime.parse(row['updated_at'] as String).toLocal(),
      );
    });
  }

  @override
  Future<void> submitReport({
    required String tripId,
    required int carriageNumber,
    required CrowdLevel level,
  }) {
    return guardSupabase(() async {
      await _client.rpc(
        'submit_report',
        params: {
          'p_trip_id': tripId,
          'p_carriage_number': carriageNumber,
          'p_level': level.score,
        },
      );
    });
  }

  CarriageSummary _toSummary(Map<String, dynamic> row) {
    final latestAt = row['latest_at'] as String?;

    return CarriageSummary(
      carriageNumber: (row['carriage_number'] as num).toInt(),
      reportCount: (row['report_count'] as num).toInt(),
      latestLevel: CrowdLevel.fromScore((row['latest_level'] as num?)?.toInt()),
      latestAt: latestAt == null ? null : DateTime.parse(latestAt).toLocal(),
    );
  }
}
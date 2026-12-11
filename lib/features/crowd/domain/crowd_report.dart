import 'crowd_level.dart';

/// Satu laporan kepadatan untuk satu gerbong pada satu perjalanan.
class CrowdReport {
  const CrowdReport({
    required this.id,
    required this.tripId,
    required this.carriageNumber,
    required this.userId,
    required this.level,
    required this.reportedAt,
  });

  final String id;
  final String tripId;
  final int carriageNumber;
  final String userId;
  final CrowdLevel level;
  final DateTime reportedAt;

  CrowdReport copyWith({CrowdLevel? level, DateTime? reportedAt}) {
    return CrowdReport(
      id: id,
      tripId: tripId,
      carriageNumber: carriageNumber,
      userId: userId,
      level: level ?? this.level,
      reportedAt: reportedAt ?? this.reportedAt,
    );
  }
}
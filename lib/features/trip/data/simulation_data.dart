import '../../crowd/domain/crowd_level.dart';
import '../../crowd/domain/crowd_report.dart';
import '../domain/trip.dart';

/// Data simulasi untuk demo. Bukan data operasional real-time.
class SimulationData {
  SimulationData._();

  /// Perjalanan yang berisi skenario demo.
  static const String demoTripId = 'trip-001';

  static const List<Trip> trips = [
    Trip(
      id: 'trip-001',
      trainCode: 'KRL 1001',
      origin: 'Kota Baru',
      destination: 'Stasiun Pusat',
      departureTime: '06:30',
      carriageCount: 8,
    ),
    Trip(
      id: 'trip-002',
      trainCode: 'KRL 1003',
      origin: 'Kota Baru',
      destination: 'Stasiun Pusat',
      departureTime: '07:15',
      carriageCount: 8,
    ),
    Trip(
      id: 'trip-003',
      trainCode: 'KRL 1002',
      origin: 'Stasiun Pusat',
      destination: 'Kota Baru',
      departureTime: '17:45',
      carriageCount: 8,
    ),
  ];

  /// Laporan awal untuk skenario demo pada [demoTripId]:
  /// G1 Lengang, G2 Lengang, G3 Padat, G4 Sedang, G5 Sangat Padat,
  /// G6 Sedang, G7 Lengang, G8 belum ada laporan.
  static List<CrowdReport> seedReports(DateTime now) {
    const entries = <_SeedEntry>[
      _SeedEntry(1, CrowdLevel.lengang, 3),
      _SeedEntry(2, CrowdLevel.lengang, 7),
      _SeedEntry(3, CrowdLevel.padat, 2),
      _SeedEntry(4, CrowdLevel.sedang, 12),
      _SeedEntry(5, CrowdLevel.sangatPadat, 5),
      _SeedEntry(6, CrowdLevel.sedang, 20),
      _SeedEntry(7, CrowdLevel.lengang, 9),
    ];

    return [
      for (var i = 0; i < entries.length; i++)
        CrowdReport(
          id: 'seed-${i + 1}',
          tripId: demoTripId,
          carriageNumber: entries[i].carriageNumber,
          userId: 'sim-user-${i + 1}',
          level: entries[i].level,
          reportedAt: now.subtract(Duration(minutes: entries[i].minutesAgo)),
        ),
    ];
  }
}

class _SeedEntry {
  const _SeedEntry(this.carriageNumber, this.level, this.minutesAgo);

  final int carriageNumber;
  final CrowdLevel level;
  final int minutesAgo;
}
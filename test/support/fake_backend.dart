import 'dart:async';

import 'package:rail_balance/core/errors/app_exception.dart';
import 'package:rail_balance/features/crowd/domain/crowd_level.dart';
import 'package:rail_balance/features/profile/domain/profile.dart';
import 'package:rail_balance/features/profile/domain/profile_repository.dart';
import 'package:rail_balance/features/report/domain/report_repository.dart';
import 'package:rail_balance/features/trip/domain/carriage_summary.dart';
import 'package:rail_balance/features/trip/domain/trip.dart';
import 'package:rail_balance/features/trip/domain/trip_live_updates.dart';
import 'package:rail_balance/features/trip/domain/trip_repository.dart';

/// Perjalanan tiruan untuk test. Jika [error] diisi, pengambilan data gagal.
class InMemoryTripRepository implements TripRepository {
  InMemoryTripRepository({List<Trip>? trips}) : trips = trips ?? defaultTrips;

  static const List<Trip> defaultTrips = [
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

  final List<Trip> trips;
  Object? error;

  @override
  Future<List<Trip>> fetchTrips() async {
    final current = error;
    if (current != null) throw current;
    return trips;
  }
}

class _ReportRow {
  _ReportRow({
    required this.tripId,
    required this.carriageNumber,
    required this.userId,
    required this.level,
    required this.updatedAt,
  });

  final String tripId;
  final int carriageNumber;
  final String userId;
  CrowdLevel level;
  DateTime updatedAt;
}

/// Laporan tiruan yang meniru perilaku server: satu laporan per pengguna per
/// gerbong per perjalanan. Jika [error] diisi, semua operasi gagal.
class InMemoryReportRepository implements ReportRepository {
  InMemoryReportRepository({
    required this.now,
    this.currentUserId = 'fake-user',
    this.carriageCount = 8,
    bool seedDemo = true,
  }) {
    if (seedDemo) _seedDemoScenario();
  }

  final DateTime Function() now;
  final String currentUserId;
  final int carriageCount;

  Object? error;
  int submitCount = 0;

  final List<_ReportRow> _rows = [];

  /// Skenario demo pada trip-001: G1 Lengang, G2 Lengang, G3 Padat,
  /// G4 Sedang, G5 Sangat Padat, G6 Sedang, G7 Lengang, G8 kosong.
  void _seedDemoScenario() {
    const entries = <(int, CrowdLevel, int)>[
      (1, CrowdLevel.lengang, 3),
      (2, CrowdLevel.lengang, 7),
      (3, CrowdLevel.padat, 2),
      (4, CrowdLevel.sedang, 12),
      (5, CrowdLevel.sangatPadat, 5),
      (6, CrowdLevel.sedang, 20),
      (7, CrowdLevel.lengang, 9),
    ];

    for (var i = 0; i < entries.length; i++) {
      addReport(
        tripId: 'trip-001',
        carriageNumber: entries[i].$1,
        userId: 'sim-user-${i + 1}',
        level: entries[i].$2,
        updatedAt: now().subtract(Duration(minutes: entries[i].$3)),
      );
    }
  }

  /// Menambah laporan pengguna lain (meniru laporan yang masuk ke server).
  void addReport({
    required String tripId,
    required int carriageNumber,
    required String userId,
    required CrowdLevel level,
    DateTime? updatedAt,
  }) {
    _rows.add(
      _ReportRow(
        tripId: tripId,
        carriageNumber: carriageNumber,
        userId: userId,
        level: level,
        updatedAt: updatedAt ?? now(),
      ),
    );
  }

  void _throwIfNeeded() {
    final current = error;
    if (current != null) throw current;
  }

  @override
  Future<List<CarriageSummary>> fetchCarriageSummaries(String tripId) async {
    _throwIfNeeded();

    return [
      for (var number = 1; number <= carriageCount; number++)
        _summarize(tripId, number),
    ];
  }

  CarriageSummary _summarize(String tripId, int carriageNumber) {
    final rows = _rows
        .where((r) => r.tripId == tripId && r.carriageNumber == carriageNumber)
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return CarriageSummary(
      carriageNumber: carriageNumber,
      reportCount: rows.length,
      latestLevel: rows.isEmpty ? null : rows.first.level,
      latestAt: rows.isEmpty ? null : rows.first.updatedAt,
    );
  }

  @override
  Future<MyReport?> fetchMyReport({
    required String tripId,
    required int carriageNumber,
  }) async {
    _throwIfNeeded();

    for (final row in _rows) {
      if (row.tripId == tripId &&
          row.carriageNumber == carriageNumber &&
          row.userId == currentUserId) {
        return MyReport(level: row.level, updatedAt: row.updatedAt);
      }
    }
    return null;
  }

  @override
  Future<void> submitReport({
    required String tripId,
    required int carriageNumber,
    required CrowdLevel level,
  }) async {
    _throwIfNeeded();

    if (carriageNumber < 1 || carriageNumber > carriageCount) {
      throw const AppException(
        'Nomor gerbong melebihi jumlah gerbong perjalanan',
      );
    }

    submitCount++;

    for (final row in _rows) {
      if (row.tripId == tripId &&
          row.carriageNumber == carriageNumber &&
          row.userId == currentUserId) {
        row
          ..level = level
          ..updatedAt = now();
        return;
      }
    }

    addReport(
      tripId: tripId,
      carriageNumber: carriageNumber,
      userId: currentUserId,
      level: level,
    );
  }
}

class FakeProfileRepository implements ProfileRepository {
  Object? error;

  @override
  Future<Profile> fetchMyProfile() async {
    final current = error;
    if (current != null) throw current;

    return const Profile(
      id: 'fake-user',
      fullName: 'Penumpang A',
      role: UserRole.passenger,
    );
  }
}

/// Kanal realtime tiruan: test mengirim pembaruan lewat [emit].
class FakeTripLiveUpdates implements TripLiveUpdates {
  final _controller = StreamController<LiveUpdate>.broadcast();

  void emit(LiveUpdate update) => _controller.add(update);

  @override
  Stream<LiveUpdate> watchTrip(String tripId) => _controller.stream;
}
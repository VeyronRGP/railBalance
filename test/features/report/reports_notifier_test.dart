import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rail_balance/features/crowd/domain/crowd_level.dart';
import 'package:rail_balance/features/report/application/report_providers.dart';
import 'package:rail_balance/features/trip/data/simulation_data.dart';

void main() {
  late DateTime now;
  late ProviderContainer container;

  setUp(() {
    now = DateTime(2026, 12, 11, 8, 0);
    container = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(() => now)],
    );
    addTearDown(container.dispose);
  });

  test('data simulasi sesuai skenario demo (8 gerbong)', () {
    final summaries = container.read(
      carriageSummariesProvider(SimulationData.demoTripId),
    );

    expect(summaries.length, 8);
    expect(summaries.map((s) => s.latest?.level).toList(), [
      CrowdLevel.lengang,
      CrowdLevel.lengang,
      CrowdLevel.padat,
      CrowdLevel.sedang,
      CrowdLevel.sangatPadat,
      CrowdLevel.sedang,
      CrowdLevel.lengang,
      null,
    ]);
    expect(summaries.last.reportCount, 0);
  });

  test('perjalanan lain belum memiliki laporan', () {
    final summaries = container.read(carriageSummariesProvider('trip-002'));

    expect(summaries.length, 8);
    expect(summaries.every((s) => s.reportCount == 0), isTrue);
  });

  test('perjalanan tidak dikenal menghasilkan daftar kosong', () {
    expect(container.read(carriageSummariesProvider('tidak-ada')), isEmpty);
  });

  test('laporan baru pada gerbong kosong menambah satu laporan', () {
    final created = container.read(reportsProvider.notifier).submit(
          tripId: SimulationData.demoTripId,
          carriageNumber: 8,
          level: CrowdLevel.padat,
        );

    final g8 = container
        .read(carriageSummariesProvider(SimulationData.demoTripId))
        .last;

    expect(created, isFalse);
    expect(g8.reportCount, 1);
    expect(g8.latest?.level, CrowdLevel.padat);
  });

  test('laporan kedua dari pengguna yang sama memperbarui, bukan menggandakan',
      () {
    final notifier = container.read(reportsProvider.notifier);

    final first = notifier.submit(
      tripId: SimulationData.demoTripId,
      carriageNumber: 1,
      level: CrowdLevel.padat,
    );
    now = now.add(const Duration(minutes: 1));
    final second = notifier.submit(
      tripId: SimulationData.demoTripId,
      carriageNumber: 1,
      level: CrowdLevel.sedang,
    );

    final g1 = container
        .read(carriageSummariesProvider(SimulationData.demoTripId))
        .first;

    expect(first, isFalse);
    expect(second, isTrue);
    // 1 laporan simulasi + 1 laporan pengguna (diperbarui, tidak ganda).
    expect(g1.reportCount, 2);
    expect(g1.latest?.level, CrowdLevel.sedang);
  });

  test('laporan pengguna aktif dapat dibaca kembali', () {
    const key = (tripId: 'trip-002', carriageNumber: 4);
    expect(container.read(myReportProvider(key)), isNull);

    container.read(reportsProvider.notifier).submit(
          tripId: 'trip-002',
          carriageNumber: 4,
          level: CrowdLevel.lengang,
        );

    expect(container.read(myReportProvider(key))?.level, CrowdLevel.lengang);
  });
}
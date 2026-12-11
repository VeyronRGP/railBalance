import 'package:flutter_test/flutter_test.dart';
import 'package:rail_balance/core/utils/time_formatter.dart';

void main() {
  final now = DateTime(2026, 12, 11, 8, 0);

  group('TimeFormatter.relative', () {
    test('kurang dari semenit atau waktu di masa depan: baru saja', () {
      expect(TimeFormatter.relative(now, now), 'baru saja');
      expect(
        TimeFormatter.relative(now.subtract(const Duration(seconds: 59)), now),
        'baru saja',
      );
      expect(
        TimeFormatter.relative(now.add(const Duration(minutes: 5)), now),
        'baru saja',
      );
    });

    test('menit', () {
      expect(
        TimeFormatter.relative(now.subtract(const Duration(minutes: 3)), now),
        '3 menit lalu',
      );
      expect(
        TimeFormatter.relative(now.subtract(const Duration(minutes: 59)), now),
        '59 menit lalu',
      );
    });

    test('jam', () {
      expect(
        TimeFormatter.relative(now.subtract(const Duration(hours: 2)), now),
        '2 jam lalu',
      );
    });

    test('hari', () {
      expect(
        TimeFormatter.relative(now.subtract(const Duration(days: 3)), now),
        '3 hari lalu',
      );
    });
  });
}
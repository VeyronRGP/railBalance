/// Tingkat kepadatan gerbong yang dilaporkan penumpang.
///
/// [score] sama dengan nilai kolom `level` di database (1 sampai 4).
enum CrowdLevel {
  lengang(1, 'Lengang'),
  sedang(2, 'Sedang'),
  padat(3, 'Padat'),
  sangatPadat(4, 'Sangat Padat');

  const CrowdLevel(this.score, this.label);

  final int score;
  final String label;

  /// Level untuk [score], atau `null` jika tidak dikenal.
  static CrowdLevel? fromScore(int? score) {
    for (final level in CrowdLevel.values) {
      if (level.score == score) return level;
    }
    return null;
  }
}
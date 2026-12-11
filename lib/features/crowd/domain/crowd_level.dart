/// Tingkat kepadatan gerbong yang dilaporkan penumpang.
///
/// [score] bersifat sementara (1 sampai 4). Pemakaiannya dalam perhitungan
/// estimasi ditentukan pada batch algoritma.
enum CrowdLevel {
  lengang(1, 'Lengang'),
  sedang(2, 'Sedang'),
  padat(3, 'Padat'),
  sangatPadat(4, 'Sangat Padat');

  const CrowdLevel(this.score, this.label);

  final int score;
  final String label;
}
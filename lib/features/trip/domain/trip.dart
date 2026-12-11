/// Satu perjalanan KRL pada lintasan prototype.
class Trip {
  const Trip({
    required this.id,
    required this.trainCode,
    required this.origin,
    required this.destination,
    required this.departureTime,
    required this.carriageCount,
  });

  final String id;
  final String trainCode;
  final String origin;
  final String destination;

  /// Jam keberangkatan dalam format "HH:mm".
  final String departureTime;

  final int carriageCount;

  String get routeName => '$origin → $destination';
}
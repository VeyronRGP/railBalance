/// Status koneksi realtime.
enum LiveStatus { connecting, live, disconnected }

/// Satu pembaruan dari kanal realtime.
class LiveUpdate {
  const LiveUpdate({required this.status, this.dataChanged = false});

  final LiveStatus status;

  /// `true` jika ada perubahan data di server untuk perjalanan ini.
  final bool dataChanged;
}

abstract class TripLiveUpdates {
  /// Mengikuti perubahan estimasi untuk satu perjalanan. Langganan dibuka
  /// saat stream didengarkan dan ditutup saat dibatalkan.
  Stream<LiveUpdate> watchTrip(String tripId);
}
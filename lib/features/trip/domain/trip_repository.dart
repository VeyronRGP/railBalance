import 'trip.dart';

abstract class TripRepository {
  /// Perjalanan aktif, berurutan menurut jam keberangkatan.
  Future<List<Trip>> fetchTrips();
}
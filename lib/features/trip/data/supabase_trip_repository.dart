import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_guard.dart';
import '../domain/trip.dart';
import '../domain/trip_repository.dart';

class SupabaseTripRepository implements TripRepository {
  SupabaseTripRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Trip>> fetchTrips() {
    return guardSupabase(() async {
      final stationRows = await _client.from('stations').select('id, name');
      final tripRows = await _client
          .from('trips')
          .select(
            'id, train_code, origin_station_id, destination_station_id, '
            'departure_time, carriage_count',
          )
          .eq('is_active', true)
          .order('departure_time');

      final stationNames = {
        for (final row in stationRows)
          row['id'] as String: row['name'] as String,
      };

      return [
        for (final row in tripRows)
          Trip(
            id: row['id'] as String,
            trainCode: row['train_code'] as String,
            origin: stationNames[row['origin_station_id']] ?? '-',
            destination: stationNames[row['destination_station_id']] ?? '-',
            departureTime: _formatTime(row['departure_time'] as String),
            carriageCount: (row['carriage_count'] as num).toInt(),
          ),
      ];
    });
  }

  /// "06:30:00" menjadi "06:30".
  String _formatTime(String value) {
    return value.length >= 5 ? value.substring(0, 5) : value;
  }
}
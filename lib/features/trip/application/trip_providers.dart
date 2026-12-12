import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../data/supabase_trip_live_updates.dart';
import '../data/supabase_trip_repository.dart';
import '../domain/trip.dart';
import '../domain/trip_live_updates.dart';
import '../domain/trip_repository.dart';

final tripRepositoryProvider = Provider<TripRepository>((ref) {
  return SupabaseTripRepository(ref.watch(supabaseClientProvider));
});

/// Daftar perjalanan aktif.
final tripsProvider = FutureProvider.autoDispose<List<Trip>>((ref) {
  return ref.watch(tripRepositoryProvider).fetchTrips();
});

/// Perjalanan berdasarkan id (`null` jika tidak ditemukan).
final tripByIdProvider =
    Provider.autoDispose.family<AsyncValue<Trip?>, String>((ref, tripId) {
  return ref.watch(tripsProvider).whenData<Trip?>((trips) {
    for (final trip in trips) {
      if (trip.id == tripId) return trip;
    }
    return null;
  });
});

final tripLiveUpdatesProvider = Provider<TripLiveUpdates>((ref) {
  return SupabaseTripLiveUpdates(ref.watch(supabaseClientProvider));
});

/// Pembaruan realtime untuk satu perjalanan.
final tripLiveProvider =
    StreamProvider.autoDispose.family<LiveUpdate, String>((ref, tripId) {
  return ref.watch(tripLiveUpdatesProvider).watchTrip(tripId);
});
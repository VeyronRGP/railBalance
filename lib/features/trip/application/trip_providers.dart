import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/simulation_data.dart';
import '../domain/trip.dart';

/// Daftar perjalanan yang tersedia (simulasi).
final tripsProvider = Provider<List<Trip>>((ref) => SimulationData.trips);

/// Perjalanan berdasarkan id, atau `null` jika tidak ditemukan.
final tripByIdProvider = Provider.family<Trip?, String>((ref, tripId) {
  for (final trip in ref.watch(tripsProvider)) {
    if (trip.id == tripId) return trip;
  }
  return null;
});
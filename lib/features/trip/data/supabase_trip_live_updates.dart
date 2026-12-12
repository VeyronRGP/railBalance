import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/trip_live_updates.dart';

/// Langganan Supabase Realtime pada tabel `carriage_estimates`.
class SupabaseTripLiveUpdates implements TripLiveUpdates {
  SupabaseTripLiveUpdates(this._client);

  final SupabaseClient _client;

  @override
  Stream<LiveUpdate> watchTrip(String tripId) {
    late final StreamController<LiveUpdate> controller;
    RealtimeChannel? channel;

    void emit(LiveUpdate update) {
      if (!controller.isClosed) controller.add(update);
    }

    controller = StreamController<LiveUpdate>(
      onListen: () {
        emit(const LiveUpdate(status: LiveStatus.connecting));

        channel = _client
            .channel('trip-estimates-$tripId')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'carriage_estimates',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'trip_id',
                value: tripId,
              ),
              callback: (payload) {
                emit(
                  const LiveUpdate(
                    status: LiveStatus.live,
                    dataChanged: true,
                  ),
                );
              },
            )
            .subscribe((status, error) {
          switch (status) {
            case RealtimeSubscribeStatus.subscribed:
              emit(const LiveUpdate(status: LiveStatus.live));
            case RealtimeSubscribeStatus.channelError:
            case RealtimeSubscribeStatus.timedOut:
            case RealtimeSubscribeStatus.closed:
              emit(const LiveUpdate(status: LiveStatus.disconnected));
          }
        });
      },
      onCancel: () async {
        final current = channel;
        if (current != null) {
          await _client.removeChannel(current);
        }
      },
    );

    return controller.stream;
  }
}
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/time_formatter.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/notice_banner.dart';
import '../../crowd/presentation/widgets/crowd_level_chip.dart';
import '../../report/application/report_providers.dart';
import '../application/trip_providers.dart';
import '../domain/carriage_summary.dart';
import '../domain/trip.dart';
import '../domain/trip_live_updates.dart';
import '../domain/trip_snapshot.dart';

/// Detail perjalanan: daftar gerbong beserta laporan terakhir tiap gerbong.
class TripDetailScreen extends ConsumerWidget {
  const TripDetailScreen({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tripAsync = ref.watch(tripByIdProvider(tripId));

    // Muat ulang data saat ada perubahan realtime atau koneksi pulih.
    ref.listen<AsyncValue<LiveUpdate>>(tripLiveProvider(tripId), (
      previous,
      next,
    ) {
      final update = next.value;
      if (update == null) return;

      final wasLive = previous?.value?.status == LiveStatus.live;
      final reconnected = update.status == LiveStatus.live && !wasLive;
      if (update.dataChanged || reconnected) {
        ref.invalidate(carriageSummariesProvider(tripId));
      }
    });

    return tripAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorState(
          message: errorMessage(error),
          onRetry: () => ref.invalidate(tripsProvider),
        ),
      ),
      data: (trip) {
        if (trip == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Perjalanan tidak ditemukan')),
          );
        }
        return _TripDetailView(trip: trip);
      },
    );
  }
}

class _TripDetailView extends ConsumerWidget {
  const _TripDetailView({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(carriageSummariesProvider(trip.id));
    final liveStatus = ref.watch(tripLiveProvider(trip.id)).when(
          data: (update) => update.status,
          loading: () => LiveStatus.connecting,
          error: (_, _) => LiveStatus.disconnected,
        );
    final now = ref.watch(clockProvider)();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(trip.trainCode),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(carriageSummariesProvider(trip.id)),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TripHeader(trip: trip, liveStatus: liveStatus),
                  const SizedBox(height: 16),
                  const NoticeBanner(
                    message: 'Menampilkan laporan terakhir tiap gerbong. '
                        'Estimasi gabungan belum tersedia.',
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Daftar gerbong',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  snapshotAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (error, _) => ErrorState(
                      message: errorMessage(error),
                      onRetry: () =>
                          ref.invalidate(carriageSummariesProvider(trip.id)),
                    ),
                    data: (snapshot) => _CarriageList(
                      tripId: trip.id,
                      snapshot: snapshot,
                      now: now,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TripHeader extends StatelessWidget {
  const _TripHeader({required this.trip, required this.liveStatus});

  final Trip trip;
  final LiveStatus liveStatus;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              trip.routeName,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Berangkat ${trip.departureTime} · ${trip.carriageCount} gerbong',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            _LiveStatusChip(status: liveStatus),
          ],
        ),
      ),
    );
  }
}

class _LiveStatusChip extends StatelessWidget {
  const _LiveStatusChip({required this.status});

  final LiveStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      LiveStatus.live => ('Langsung', AppColors.success),
      LiveStatus.connecting => ('Menyambung...', AppColors.warning),
      LiveStatus.disconnected => ('Terputus', AppColors.danger),
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
        ),
      ],
    );
  }
}

class _CarriageList extends StatelessWidget {
  const _CarriageList({
    required this.tripId,
    required this.snapshot,
    required this.now,
  });

  final String tripId;
  final TripSnapshot snapshot;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (snapshot.carriages.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(
          'Data gerbong belum tersedia.',
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Diperbarui ${DateFormat('HH:mm:ss').format(snapshot.fetchedAt)}',
          style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        for (final summary in snapshot.carriages) ...[
          _CarriageTile(
            summary: summary,
            now: now,
            onTap: () =>
                context.push(AppRoutes.report(tripId, summary.carriageNumber)),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _CarriageTile extends StatelessWidget {
  const _CarriageTile({
    required this.summary,
    required this.now,
    required this.onTap,
  });

  final CarriageSummary summary;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final level = summary.latestLevel;
    final latestAt = summary.latestAt;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'G${summary.carriageNumber}',
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gerbong ${summary.carriageNumber}',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      level == null || latestAt == null
                          ? 'Belum ada laporan'
                          : '${summary.reportCount} laporan · terakhir '
                              '${TimeFormatter.relative(latestAt, now)}',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (level != null) ...[
                      const SizedBox(height: 8),
                      CrowdLevelChip(level: level),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
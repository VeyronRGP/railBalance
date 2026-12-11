import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/utils/time_formatter.dart';
import '../../../shared/widgets/app_primary_button.dart';
import '../../../shared/widgets/notice_banner.dart';
import '../../crowd/domain/crowd_level.dart';
import '../../crowd/presentation/crowd_level_style.dart';
import '../../trip/application/trip_providers.dart';
import '../application/report_providers.dart';

/// Halaman mengirim atau memperbarui laporan kepadatan satu gerbong.
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({
    super.key,
    required this.tripId,
    required this.carriageNumber,
  });

  final String tripId;
  final int carriageNumber;

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  CrowdLevel? _selected;
  bool _showSelectionError = false;

  @override
  void initState() {
    super.initState();
    final existing = ref.read(
      myReportProvider((
        tripId: widget.tripId,
        carriageNumber: widget.carriageNumber,
      )),
    );
    _selected = existing?.level;
  }

  void _select(CrowdLevel level) {
    setState(() {
      _selected = level;
      _showSelectionError = false;
    });
  }

  void _submit() {
    final level = _selected;
    if (level == null) {
      setState(() => _showSelectionError = true);
      return;
    }

    final updated = ref.read(reportsProvider.notifier).submit(
          tripId: widget.tripId,
          carriageNumber: widget.carriageNumber,
          level: level,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updated
              ? 'Laporan diperbarui (simulasi).'
              : 'Laporan terkirim (simulasi).',
        ),
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final trip = ref.watch(tripByIdProvider(widget.tripId));
    final isValidTarget = trip != null &&
        widget.carriageNumber >= 1 &&
        widget.carriageNumber <= trip.carriageCount;

    if (trip == null || !isValidTarget) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Gerbong tidak ditemukan')),
      );
    }

    final existing = ref.watch(
      myReportProvider((
        tripId: widget.tripId,
        carriageNumber: widget.carriageNumber,
      )),
    );
    final now = ref.watch(clockProvider)();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text('Laporan Gerbong ${widget.carriageNumber}')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${trip.trainCode} · ${trip.routeName}',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Bagaimana kondisi gerbong ini sekarang?',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (existing != null) ...[
                    NoticeBanner(
                      message: 'Kamu sudah melaporkan gerbong ini '
                          '${TimeFormatter.relative(existing.reportedAt, now)}. '
                          'Mengirim lagi akan memperbarui laporan tersebut.',
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 16),
                  ],
                  for (final level in CrowdLevel.values) ...[
                    _LevelOption(
                      level: level,
                      selected: _selected == level,
                      onTap: () => _select(level),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_showSelectionError) ...[
                    Text(
                      'Pilih salah satu tingkat kepadatan',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.danger,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 8),
                  AppPrimaryButton(
                    label: existing == null
                        ? 'Kirim laporan'
                        : 'Perbarui laporan',
                    onPressed: _submit,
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

class _LevelOption extends StatelessWidget {
  const _LevelOption({
    required this.level,
    required this.selected,
    required this.onTap,
  });

  final CrowdLevel level;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = level.color;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? color : AppColors.border,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(level.icon, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  level.label,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? color : AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
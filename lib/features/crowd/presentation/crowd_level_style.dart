import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../domain/crowd_level.dart';

/// Gaya tampilan (warna dan ikon) untuk tiap level kepadatan.
extension CrowdLevelStyle on CrowdLevel {
  Color get color => switch (this) {
        CrowdLevel.lengang => AppColors.crowdLow,
        CrowdLevel.sedang => AppColors.crowdMedium,
        CrowdLevel.padat => AppColors.crowdHigh,
        CrowdLevel.sangatPadat => AppColors.crowdVeryHigh,
      };

  IconData get icon => switch (this) {
        CrowdLevel.lengang => Icons.sentiment_satisfied_rounded,
        CrowdLevel.sedang => Icons.sentiment_neutral_rounded,
        CrowdLevel.padat => Icons.sentiment_dissatisfied_rounded,
        CrowdLevel.sangatPadat => Icons.sentiment_very_dissatisfied_rounded,
      };
}
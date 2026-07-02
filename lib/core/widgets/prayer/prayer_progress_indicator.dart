import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';

class PrayerProgressIndicator extends StatelessWidget {
  const PrayerProgressIndicator({
    super.key,
    required this.completed,
    required this.total,
    this.label,
  });

  final int completed;
  final int total;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final progress = total > 0 ? completed / total : 0.0;
    final sl = context.slTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label!, style: AppTextStyles.caption(isDark: sl.isDark)),
              Text(
                '$completed / $total',
                style: AppTextStyles.caption(
                  isDark: sl.isDark,
                  color: AppColors.primary,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        ClipRRect(
          borderRadius: AppRadius.circularRadius,
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: sl.borderColor,
            color: AppColors.prayerCompleted,
            borderRadius: AppRadius.circularRadius,
          ),
        ),
      ],
    );
  }
}

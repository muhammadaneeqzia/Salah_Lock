import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/extensions/theme_extensions.dart';

class ActivityChartCard extends StatelessWidget {
  const ActivityChartCard({
    super.key,
    required this.values,
    this.labels,
    this.title = 'Weekly consistency',
  });

  /// Values 0.0–1.0 for each day.
  final List<double> values;
  final List<String>? labels;
  final String title;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    final dayLabels = labels ?? ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: sl.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: sl.borderColor),
        boxShadow: sl.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.title(isDark: sl.isDark)),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(values.length, (i) {
                final v = values[i].clamp(0.0, 1.0);
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Flexible(
                          child: FractionallySizedBox(
                            heightFactor: v == 0 ? 0.08 : v,
                            child: Container(
                              decoration: BoxDecoration(
                                color: v >= 1
                                    ? AppColors.prayerCompleted
                                    : AppColors.primary.withValues(alpha: 0.35 + v * 0.5),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          i < dayLabels.length ? dayLabels[i] : '',
                          style: AppTextStyles.caption(isDark: sl.isDark),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

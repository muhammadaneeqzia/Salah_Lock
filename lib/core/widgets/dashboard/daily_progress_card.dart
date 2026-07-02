import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/extensions/theme_extensions.dart';
import 'package:nimazapp/core/widgets/prayer/prayer_progress_indicator.dart';

class DailyProgressCard extends StatelessWidget {
  const DailyProgressCard({
    super.key,
    required this.completedPrayers,
    required this.totalPrayers,
    this.title = "Today's prayers",
  });

  final int completedPrayers;
  final int totalPrayers;
  final String title;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    return Container(
      width: double.infinity,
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
          PrayerProgressIndicator(
            completed: completedPrayers,
            total: totalPrayers,
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}

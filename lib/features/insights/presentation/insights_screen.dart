import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/core/widgets/dashboard/activity_chart_card.dart';
import 'package:nimazapp/core/widgets/navigation/sub_page_scaffold.dart';
import 'package:nimazapp/core/widgets/primitives/themed_icon.dart';
import 'package:nimazapp/db/settings/providers/settings_providers.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sl = context.slTheme;
    final insights = ref.watch(prayerInsightsProvider);

    return SubPageScaffold(
      title: 'Salah insights',
      subtitle: 'Last 30 days from your prayer logs (Supabase).',
      child: insights.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('Could not load insights: $e'),
        data: (data) {
          final dailyRates = data.daily
              .map((d) => d.rate)
              .toList()
              .reversed
              .toList();
          final chartValues = dailyRates.isEmpty
              ? const [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
              : dailyRates.length >= 7
                  ? dailyRates.sublist(dailyRates.length - 7)
                  : [
                      ...List.filled(7 - dailyRates.length, 0.0),
                      ...dailyRates,
                    ];

          return Column(
            children: [
              PremiumCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: context.iconAccent.withValues(alpha: 0.12),
                            borderRadius: AppRadius.mediumRadius,
                          ),
                          child: const ThemedIcon(Icons.psychology_outlined),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Completion rate',
                                style: AppTextStyles.title(isDark: sl.isDark),
                              ),
                              Text(
                                '${data.completed} of ${data.totalSlots} slots',
                                style: AppTextStyles.caption(
                                  isDark: sl.isDark,
                                  color: sl.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${data.completionPercent}%',
                          style: AppTextStyles.displayMedium(isDark: sl.isDark)
                              .copyWith(fontSize: 36, color: context.iconAccent),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ClipRRect(
                      borderRadius: AppRadius.smallRadius,
                      child: LinearProgressIndicator(
                        value: data.completionRate.clamp(0, 1),
                        minHeight: 8,
                        backgroundColor: sl.borderColor,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              PremiumCard(
                child: Row(
                  children: [
                    Expanded(
                      child: _stat(
                        context,
                        'On-time',
                        '${data.onTimePercent}%',
                        Icons.schedule,
                      ),
                    ),
                    Expanded(
                      child: _stat(
                        context,
                        'Streak',
                        '${data.streakCount} days',
                        Icons.local_fire_department_outlined,
                      ),
                    ),
                    Expanded(
                      child: _stat(
                        context,
                        'Prayers done',
                        '${data.completed}',
                        Icons.check_circle_outline,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ActivityChartCard(
                title: 'Daily completion (last 7 days)',
                values: chartValues,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _stat(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    final sl = context.slTheme;
    return Column(
      children: [
        Icon(icon, color: context.iconAccent, size: 22),
        const SizedBox(height: AppSpacing.xs),
        Text(value, style: AppTextStyles.title(isDark: sl.isDark)),
        Text(
          label,
          style: AppTextStyles.caption(isDark: sl.isDark, color: sl.textSecondary),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/core/widgets/navigation/sub_page_scaffold.dart';
import 'package:nimazapp/db/history/models/prayer_history_model.dart';
import 'package:nimazapp/db/history/providers/prayer_history_providers.dart';

class PrayerHistoryScreen extends ConsumerWidget {
  const PrayerHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sl = context.slTheme;
    final days = ref.watch(prayerHistoryDaysProvider);
    final history = ref.watch(prayerHistoryProvider);

    return SubPageScaffold(
      title: 'Prayer history',
      subtitle: 'Your logged salah from Supabase — last $days days.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final d in [7, 30, 90])
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: FilterChip(
                      label: Text('$d days'),
                      selected: days == d,
                      onSelected: (_) =>
                          ref.read(prayerHistoryDaysProvider.notifier).state = d,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          history.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
            data: (model) {
              if (model.days.isEmpty) {
                return Text(
                  'No history yet. Complete prayers to see your log.',
                  style: AppTextStyles.body(
                    isDark: sl.isDark,
                    color: sl.textSecondary,
                  ),
                );
              }

              final rate = model.totalSlots > 0
                  ? (model.totalCompleted / model.totalSlots * 100).round()
                  : 0;

              return Column(
                children: [
                  PremiumCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: _stat(
                            context,
                            'Completed',
                            '${model.totalCompleted}',
                          ),
                        ),
                        Expanded(
                          child: _stat(context, 'Rate', '$rate%'),
                        ),
                        Expanded(
                          child: _stat(
                            context,
                            'Days',
                            '${model.days.length}',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ...model.days.map((day) => _DayCard(day: day, isDark: sl.isDark)),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _stat(BuildContext context, String label, String value) {
    final sl = context.slTheme;
    return Column(
      children: [
        Text(value, style: AppTextStyles.title(isDark: sl.isDark)),
        Text(
          label,
          style: AppTextStyles.caption(isDark: sl.isDark, color: sl.textSecondary),
        ),
      ],
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.day, required this.isDark});

  final PrayerHistoryDay day;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final parsed = DateTime.tryParse(day.date);
    final label = parsed != null
        ? DateFormat('EEE, d MMM').format(parsed)
        : day.date;
    final allDone = day.completed >= day.total;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(label, style: AppTextStyles.title(isDark: isDark)),
                const Spacer(),
                Icon(
                  allDone ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: allDone ? AppColors.prayerCompleted : Colors.grey,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  '${day.completed}/${day.total}',
                  style: AppTextStyles.caption(isDark: isDark),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: day.prayers.map((p) => _PrayerChip(entry: p)).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrayerChip extends StatelessWidget {
  const _PrayerChip({required this.entry});

  final PrayerHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    Color bg = sl.borderColor.withValues(alpha: 0.5);
    if (entry.isCompleted) {
      bg = AppColors.prayerCompleted.withValues(alpha: 0.2);
    } else if (entry.status == 'missed') {
      bg = Colors.orange.withValues(alpha: 0.15);
    }

    return Chip(
      label: Text(
        entry.name,
        style: AppTextStyles.caption(isDark: sl.isDark),
      ),
      backgroundColor: bg,
      visualDensity: VisualDensity.compact,
    );
  }
}

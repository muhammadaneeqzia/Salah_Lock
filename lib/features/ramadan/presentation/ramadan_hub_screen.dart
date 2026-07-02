import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/navigation/route_paths.dart';
import 'package:nimazapp/core/widgets/buttons/primary_button.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/core/widgets/feedback/app_snackbar.dart';
import 'package:nimazapp/core/widgets/navigation/sub_page_scaffold.dart';
import 'package:nimazapp/db/ramadan/providers/ramadan_providers.dart';

class RamadanHubScreen extends ConsumerWidget {
  const RamadanHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sl = context.slTheme;
    final hub = ref.watch(ramadanHubProvider);
    final notifier = ref.read(ramadanHubProvider.notifier);

    return SubPageScaffold(
      title: 'Ramadan hub',
      subtitle: 'Fasting tracker synced to your account.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PremiumCard(
            gradient: sl.primaryGradient,
            child: Column(
              children: [
                const Text('🌙', style: TextStyle(fontSize: 48)),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Ramadan Mubarak',
                  style: AppTextStyles.headline(color: Colors.white),
                ),
                Text(
                  'May your fasts and prayers be accepted.',
                  style: AppTextStyles.caption(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          PremiumCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Today's fast", style: AppTextStyles.title(isDark: sl.isDark)),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  hub.fastedToday
                      ? 'You logged fasting for today.'
                      : 'Mark when you are fasting today.',
                  style: AppTextStyles.caption(
                    isDark: sl.isDark,
                    color: sl.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  label: hub.fastedToday ? 'Unmark today' : 'I am fasting today',
                  onPressed: hub.isLoading
                      ? null
                      : () async {
                          final on = await notifier.toggleToday();
                          if (context.mounted) {
                            AppSnackBar.show(
                              context,
                              message: on
                                  ? 'Fast logged for today'
                                  : 'Fast removed for today',
                              type: AppSnackBarType.success,
                            );
                          }
                        },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          PremiumCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Last 30 days',
                        style: AppTextStyles.title(isDark: sl.isDark),
                      ),
                      Text(
                        '${hub.stats?.fastingDays ?? 0} days logged',
                        style: AppTextStyles.prayerTime(isDark: sl.isDark),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.calendar_today, color: context.iconAccent, size: 36),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          PremiumCard(
            onTap: () => context.push(RoutePaths.featureCalendar),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.event, color: context.iconAccent),
              title: Text('Islamic calendar', style: AppTextStyles.bodyMedium(isDark: sl.isDark)),
              subtitle: const Text('Hijri dates & occasions'),
              trailing: const Icon(Icons.chevron_right),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          PremiumCard(
            onTap: () => context.push(RoutePaths.featureAdhkar),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.wb_twilight, color: context.iconAccent),
              title: Text('Morning & evening adhkar', style: AppTextStyles.bodyMedium(isDark: sl.isDark)),
              trailing: const Icon(Icons.chevron_right),
            ),
          ),
        ],
      ),
    );
  }
}

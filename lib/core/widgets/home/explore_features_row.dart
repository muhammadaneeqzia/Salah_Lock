import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/navigation/route_paths.dart';
import 'package:nimazapp/core/widgets/dashboard/quick_action_chip.dart';

/// Horizontal shortcuts to app features from Home.
class ExploreFeaturesRow extends StatelessWidget {
  const ExploreFeaturesRow({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          QuickActionChip(
            label: 'Mosques',
            icon: Icons.mosque_outlined,
            onTap: () => context.push(RoutePaths.featureMosques),
          ),
          const SizedBox(width: AppSpacing.md),
          QuickActionChip(
            label: 'Qibla',
            icon: Icons.explore_outlined,
            onTap: () => context.push(RoutePaths.featureQibla),
          ),
          const SizedBox(width: AppSpacing.md),
          QuickActionChip(
            label: 'Duas',
            icon: Icons.menu_book_outlined,
            onTap: () => context.push(RoutePaths.featureDua),
          ),
          const SizedBox(width: AppSpacing.md),
          QuickActionChip(
            label: 'Saved',
            icon: Icons.bookmark_outline,
            onTap: () => context.push(RoutePaths.featureSavedDuas),
          ),
          const SizedBox(width: AppSpacing.md),
          QuickActionChip(
            label: 'Adhkar',
            icon: Icons.wb_twilight_outlined,
            onTap: () => context.push(RoutePaths.featureAdhkar),
          ),
          const SizedBox(width: AppSpacing.md),
          QuickActionChip(
            label: 'Ramadan',
            icon: Icons.nightlight_round,
            onTap: () => context.push(RoutePaths.featureRamadan),
          ),
          const SizedBox(width: AppSpacing.md),
          QuickActionChip(
            label: 'Calendar',
            icon: Icons.calendar_month_outlined,
            onTap: () => context.push(RoutePaths.featureCalendar),
          ),
          const SizedBox(width: AppSpacing.md),
          QuickActionChip(
            label: 'Zakat',
            icon: Icons.calculate_outlined,
            onTap: () => context.push(RoutePaths.featureZakat),
          ),
          const SizedBox(width: AppSpacing.md),
          QuickActionChip(
            label: 'Asma',
            icon: Icons.auto_awesome_outlined,
            onTap: () => context.push(RoutePaths.featureAsma),
          ),
          const SizedBox(width: AppSpacing.md),
          QuickActionChip(
            label: 'Monthly',
            icon: Icons.calendar_view_month_outlined,
            onTap: () => context.push(RoutePaths.featurePrayerMonthly),
          ),
          const SizedBox(width: AppSpacing.md),
          QuickActionChip(
            label: 'History',
            icon: Icons.history,
            onTap: () => context.push(RoutePaths.featurePrayerHistory),
          ),
          const SizedBox(width: AppSpacing.md),
          QuickActionChip(
            label: 'Insights',
            icon: Icons.insights_outlined,
            onTap: () => context.push(RoutePaths.featureInsights),
          ),
          const SizedBox(width: AppSpacing.md),
          QuickActionChip(
            label: 'Dhikr',
            icon: Icons.fingerprint_outlined,
            onTap: () => context.push(RoutePaths.featureDhikr),
          ),
          const SizedBox(width: AppSpacing.md),
          QuickActionChip(
            label: 'Lock',
            icon: Icons.lock_outline,
            onTap: () => context.go(RoutePaths.lockStatus),
          ),
        ],
      ),
    );
  }
}

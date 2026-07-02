import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/db/home/providers/home_providers.dart';
import 'package:nimazapp/db/prayer/providers/prayer_providers.dart';
import 'package:nimazapp/db/lock/providers/lock_providers.dart';
import 'package:nimazapp/db/tasbeeh/providers/tasbeeh_providers.dart';
import 'package:nimazapp/db/streaks/providers/streaks_providers.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/widgets/effects/islamic_geometric_pattern.dart';

class MainShellScreen extends ConsumerWidget {
  const MainShellScreen({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  static const _destinations = [
    (icon: Icons.home_outlined, selected: Icons.home_rounded, label: 'Home'),
    (icon: Icons.schedule_outlined, selected: Icons.schedule, label: 'Prayer'),
    (icon: Icons.lock_outline, selected: Icons.lock, label: 'Lock'),
    (icon: Icons.local_fire_department_outlined, selected: Icons.local_fire_department, label: 'Streaks'),
    (icon: Icons.person_outline, selected: Icons.person, label: 'Profile'),
  ];

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(prayerControllerProvider);
    ref.watch(homeDashboardProvider);
    ref.watch(appLockProvider);
    ref.watch(tasbeehListProvider);
    ref.watch(streaksProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: IslamicGeometricPattern(
        child: navigationShell,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onTap,
        indicatorColor: AppColors.primary.withValues(alpha: 0.14),
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
        destinations: _destinations
            .map(
              (d) => NavigationDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selected),
                label: d.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

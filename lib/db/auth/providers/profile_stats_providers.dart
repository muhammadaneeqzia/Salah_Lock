import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/db/auth/providers/user_profile_provider.dart';
import 'package:nimazapp/db/home/providers/home_providers.dart';

/// Live streak — dashboard realtime first, then profile row.
final profileStreakDaysProvider = Provider<int>((ref) {
  final dash = ref.watch(homeDashboardProvider);
  final profile = ref.watch(userProfileProvider);
  if (dash.streakCount > 0) return dash.streakCount;
  return profile.streakCount;
});

/// Prayers completed this week (from weekly activity scores × 5 slots).
final profileWeekPrayersProvider = Provider<int>((ref) {
  final scores = ref.watch(homeDashboardProvider).weeklyScores;
  var total = 0;
  for (final s in scores) {
    total += (s.clamp(0.0, 1.0) * 5).round();
  }
  return total;
});

/// Locked minutes today → short label for hero chip.
final profileFocusTimeLabelProvider = Provider<String>((ref) {
  final mins = ref.watch(homeDashboardProvider).lockedMinutes;
  if (mins <= 0) return '0m';
  if (mins < 60) return '${mins}m';
  final h = mins ~/ 60;
  final m = mins % 60;
  if (m == 0) return '${h}h';
  return '${h}h ${m}m';
});

final profileLockedAppsCountProvider = Provider<int>((ref) {
  return ref
      .watch(homeDashboardProvider)
      .lockedApps
      .where((a) => a.isActive)
      .length;
});

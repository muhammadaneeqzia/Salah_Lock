import 'package:nimazapp/db/home/models/user_locked_app_model.dart';
import 'package:nimazapp/db/home/models/user_prayer_log_model.dart';

class HomeDashboardModel {
  const HomeDashboardModel({
    this.prayerLogs = const [],
    this.lockedApps = const [],
    this.weeklyScores = const [0, 0, 0, 0, 0, 0, 0],
    this.lockedMinutes = 0,
    this.streakCount = 0,
    this.focusSessionEnabled = false,
    this.isLoading = true,
    this.error,
  });

  final List<UserPrayerLogModel> prayerLogs;
  final List<UserLockedAppModel> lockedApps;
  final List<double> weeklyScores;
  final int lockedMinutes;
  final int streakCount;
  final bool focusSessionEnabled;
  final bool isLoading;
  final Object? error;

  int get completedPrayers =>
      prayerLogs.where((l) => l.isCompleted).length;

  int get totalPrayers => prayerLogs.isNotEmpty ? prayerLogs.length : 5;

  UserPrayerLogModel? logFor(String prayerName) {
    for (final log in prayerLogs) {
      if (log.prayerName == prayerName) return log;
    }
    return null;
  }

  String get lockedAppsLabel {
    final names = lockedApps.where((a) => a.isActive).map((a) => a.appName).toList();
    if (names.isEmpty) return 'No apps locked';
    if (names.length <= 3) return names.join(', ');
    return '${names.take(3).join(', ')} +${names.length - 3}';
  }

  HomeDashboardModel copyWith({
    List<UserPrayerLogModel>? prayerLogs,
    List<UserLockedAppModel>? lockedApps,
    List<double>? weeklyScores,
    int? lockedMinutes,
    int? streakCount,
    bool? focusSessionEnabled,
    bool? isLoading,
    Object? error,
    bool clearError = false,
  }) {
    return HomeDashboardModel(
      prayerLogs: prayerLogs ?? this.prayerLogs,
      lockedApps: lockedApps ?? this.lockedApps,
      weeklyScores: weeklyScores ?? this.weeklyScores,
      lockedMinutes: lockedMinutes ?? this.lockedMinutes,
      streakCount: streakCount ?? this.streakCount,
      focusSessionEnabled: focusSessionEnabled ?? this.focusSessionEnabled,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

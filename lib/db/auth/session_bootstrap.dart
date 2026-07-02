import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/db/auth/providers/user_profile_provider.dart';
import 'package:nimazapp/db/dua/providers/saved_duas_providers.dart';
import 'package:nimazapp/db/home/providers/home_providers.dart';
import 'package:nimazapp/db/lock/providers/lock_providers.dart';
import 'package:nimazapp/db/prayer/providers/prayer_providers.dart';
import 'package:nimazapp/db/ramadan/providers/ramadan_providers.dart';
import 'package:nimazapp/db/streaks/providers/streaks_providers.dart';
import 'package:nimazapp/db/tasbeeh/providers/tasbeeh_providers.dart';

/// Loads user-specific data after a valid Supabase session exists.
Future<void> bootstrapAuthenticatedUser(Ref ref) async {
  await ref.read(userProfileProvider.notifier).syncFromSupabase();
  ref.read(homeDashboardProvider.notifier);
  await ref.read(prayerControllerProvider.notifier).refresh();
  ref.read(appLockProvider.notifier);
  ref.read(tasbeehListProvider.notifier);
  ref.read(streaksProvider.notifier);
  ref.read(ramadanHubProvider.notifier);
  ref.read(savedDuasProvider.notifier);
}

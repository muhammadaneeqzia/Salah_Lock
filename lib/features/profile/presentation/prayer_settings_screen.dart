import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/navigation/route_paths.dart';
import 'package:nimazapp/core/services/user_preferences_provider.dart';
import 'package:nimazapp/db/auth/providers/auth_providers.dart';
import 'package:nimazapp/db/auth/providers/user_profile_provider.dart';
import 'package:nimazapp/db/core/supabase_service.dart';
import 'package:nimazapp/db/prayer/providers/prayer_providers.dart';
import 'package:nimazapp/db/prayer/providers/prayer_ui_providers.dart';
import 'package:nimazapp/db/settings/repositories/settings_repository.dart';
import 'package:nimazapp/core/widgets/feedback/app_snackbar.dart';
import 'package:nimazapp/core/widgets/navigation/sub_page_scaffold.dart';
import 'package:nimazapp/core/widgets/settings/settings_tile.dart';

const _calcMethods = <(int, String)>[
  (0, 'Shia Ithna-Ashari'),
  (1, 'University of Islamic Sciences, Karachi'),
  (2, 'Islamic Society of North America'),
  (3, 'Muslim World League'),
  (4, 'Umm Al-Qura, Makkah'),
  (5, 'Egyptian General Authority'),
];

class PrayerSettingsScreen extends ConsumerWidget {
  const PrayerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefNotifier = ref.read(userPreferencesProvider.notifier);
    final profile = ref.watch(userProfileProvider);
    final locationLabel = ref.watch(prayerLocationLabelProvider);
    final method = profile.prayerCalcMethod;

    String methodLabel = 'Method $method';
    for (final m in _calcMethods) {
      if (m.$1 == method) {
        methodLabel = m.$2;
        break;
      }
    }

    final asrLabel = profile.asrJuristicMethod == 1
        ? 'Hanafi (later Asr)'
        : 'Standard (Shafi, Maliki, Hanbali)';

    return SubPageScaffold(
      title: 'Prayer settings',
      subtitle: 'Location, calculation, iqamah & monthly times.',
      child: Column(
        children: [
          SettingsGroup(
            title: 'Location',
            children: [
              SettingsTile(
                icon: Icons.location_on_outlined,
                title: 'City',
                subtitle: profile.city,
                trailing: const Icon(Icons.chevron_right, size: 20),
                onTap: () => AppSnackBar.show(
                  context,
                  message: 'Edit city from Profile → Edit profile',
                  type: AppSnackBarType.info,
                ),
              ),
              SettingsTile(
                icon: Icons.my_location_outlined,
                title: 'Live coordinates',
                subtitle: locationLabel.isNotEmpty ? locationLabel : 'Loading…',
                showDivider: false,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SettingsGroup(
            title: 'Calculation',
            children: [
              SettingsTile(
                icon: Icons.calculate_outlined,
                title: 'Method',
                subtitle: methodLabel,
                trailing: const Icon(Icons.chevron_right, size: 20),
                onTap: () => _pickMethod(context, ref, method),
              ),
              SettingsTile(
                icon: Icons.access_time_outlined,
                title: 'Asr juristic',
                subtitle: asrLabel,
                trailing: const Icon(Icons.chevron_right, size: 20),
                onTap: () => _pickAsr(context, ref, profile.asrJuristicMethod),
              ),
              SettingsTile(
                icon: Icons.more_time_outlined,
                title: 'Iqamah offset',
                subtitle: profile.iqamahOffsetMinutes == 0
                    ? 'Same as adhan time'
                    : '+${profile.iqamahOffsetMinutes} min after adhan',
                trailing: const Icon(Icons.chevron_right, size: 20),
                onTap: () => _pickIqamah(context, ref, profile.iqamahOffsetMinutes),
              ),
              SettingsToggleTile(
                icon: Icons.mosque_outlined,
                title: 'Mosque mode',
                subtitle: 'Extend lock during Jumu\'ah (synced to cloud)',
                value: profile.mosqueModeEnabled,
                onChanged: (v) async {
                  await prefNotifier.setMosqueMode(v);
                  await _updatePrayerPrefs(ref, mosqueMode: v);
                },
              ),
              SettingsTile(
                icon: Icons.calendar_month_outlined,
                title: 'Monthly prayer calendar',
                subtitle: 'Full month at your GPS location',
                trailing: const Icon(Icons.chevron_right, size: 20),
                onTap: () => context.push(RoutePaths.featurePrayerMonthly),
                showDivider: false,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _updatePrayerPrefs(
    WidgetRef ref, {
    int? asrJuristic,
    int? iqamahOffset,
    bool? mosqueMode,
  }) async {
    await const SettingsRepository().updatePrayerPreferences(
      asrJuristic: asrJuristic,
      iqamahOffset: iqamahOffset,
      mosqueMode: mosqueMode,
    );
    final user = SupabaseService.currentUser;
    if (user != null) {
      await ref.read(usersRepositoryProvider).updatePrayerPreferences(
            id: user.id,
            asrJuristic: asrJuristic,
            iqamahOffset: iqamahOffset,
            mosqueMode: mosqueMode,
          );
    }
    await ref.read(userProfileProvider.notifier).syncFromSupabase();
    await ref.read(prayerControllerProvider.notifier).refresh(forceRefresh: true);
  }

  Future<void> _pickMethod(
    BuildContext context,
    WidgetRef ref,
    int current,
  ) async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: _calcMethods
              .map(
                (m) => ListTile(
                  title: Text(m.$2),
                  trailing: m.$1 == current
                      ? const Icon(Icons.check, color: Colors.teal)
                      : null,
                  onTap: () => Navigator.pop(ctx, m.$1),
                ),
              )
              .toList(),
        ),
      ),
    );

    if (picked == null || picked == current) return;

    final user = SupabaseService.currentUser;
    if (user != null) {
      await ref.read(usersRepositoryProvider).updatePrayerCalcMethod(
            id: user.id,
            method: picked,
          );
    }

    ref.read(prayerCalculationMethodProvider.notifier).state = picked;
    await ref.read(userProfileProvider.notifier).syncFromSupabase();
    await ref.read(prayerControllerProvider.notifier).refresh(forceRefresh: true);

    if (context.mounted) {
      AppSnackBar.show(
        context,
        message: 'Calculation method updated',
        type: AppSnackBarType.success,
      );
    }
  }

  Future<void> _pickAsr(
    BuildContext context,
    WidgetRef ref,
    int current,
  ) async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Standard (Shafi, Maliki, Hanbali)'),
              trailing: current == 0 ? const Icon(Icons.check, color: Colors.teal) : null,
              onTap: () => Navigator.pop(ctx, 0),
            ),
            ListTile(
              title: const Text('Hanafi (later Asr)'),
              trailing: current == 1 ? const Icon(Icons.check, color: Colors.teal) : null,
              onTap: () => Navigator.pop(ctx, 1),
            ),
          ],
        ),
      ),
    );
    if (picked == null || picked == current) return;
    await _updatePrayerPrefs(ref, asrJuristic: picked);
    if (context.mounted) {
      AppSnackBar.show(context, message: 'Asr method updated', type: AppSnackBarType.success);
    }
  }

  Future<void> _pickIqamah(
    BuildContext context,
    WidgetRef ref,
    int current,
  ) async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [0, 5, 10, 15, 20]
              .map(
                (m) => ListTile(
                  title: Text(m == 0 ? 'No offset' : '+$m minutes'),
                  trailing: m == current ? const Icon(Icons.check, color: Colors.teal) : null,
                  onTap: () => Navigator.pop(ctx, m),
                ),
              )
              .toList(),
        ),
      ),
    );
    if (picked == null || picked == current) return;
    await _updatePrayerPrefs(ref, iqamahOffset: picked);
    if (context.mounted) {
      AppSnackBar.show(context, message: 'Iqamah offset updated', type: AppSnackBarType.success);
    }
  }
}

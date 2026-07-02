import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/navigation/route_paths.dart';
import 'package:nimazapp/core/widgets/buttons/primary_button.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/core/widgets/cards/stats_card.dart';
import 'package:nimazapp/core/widgets/navigation/app_scaffold.dart';
import 'package:nimazapp/core/widgets/navigation/page_header.dart';
import 'package:nimazapp/core/widgets/navigation/section_header.dart';
import 'package:nimazapp/core/widgets/primitives/themed_icon.dart';
import 'package:nimazapp/db/lock/data/lock_permission_steps.dart';
import 'package:nimazapp/db/lock/providers/lock_providers.dart';
import 'package:nimazapp/db/prayer/providers/prayer_providers.dart';

class LockStatusScreen extends ConsumerWidget {
  const LockStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sl = context.slTheme;
    final lock = ref.watch(appLockProvider);
    final window = ref.watch(prayerLockWindowProvider);
    final currentPrayer = ref.watch(currentPrayerProvider);

    ref.watch(appLockProvider.notifier);

    final subtitle = lock.isLockEngaged && window.isInWindow
        ? 'Locked during ${lock.activePrayerName ?? currentPrayer?.apiKey}'
        : lock.blockedApps.isEmpty
            ? 'Select apps — they lock at prayer time only'
            : 'Waiting for ${currentPrayer?.apiKey ?? 'next'} prayer time';

    return AppScaffold(
      useGradientBackground: false,
      body: AppScrollBody(
        children: [
          PageHeader(
            title: 'Lock',
            subtitle: subtitle,
          ),
          if (lock.isLockEngaged && window.isInWindow)
            PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Prayer time — apps locked',
                    style: AppTextStyles.title(isDark: sl.isDark),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    window.prayerStart != null && window.prayerEnd != null
                        ? '${DateFormat.jm().format(window.prayerStart!)} – ${DateFormat.jm().format(window.prayerEnd!)}'
                        : 'Until you verify your salah',
                    style: AppTextStyles.caption(
                      isDark: sl.isDark,
                      color: sl.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    label: 'Verify prayer & unlock',
                    onPressed: () => context.push(RoutePaths.lockVerifyPrayer),
                  ),
                ],
              ),
            ),
          if (lock.blockedApps.isEmpty)
            PremiumCard(
              child: Column(
                children: [
                  Text(
                    'No apps selected',
                    style: AppTextStyles.bodyMedium(isDark: sl.isDark),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    label: 'Choose apps to lock',
                    onPressed: () => context.push(RoutePaths.lockManageApps),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: StatsCard(
                  label: 'Blocked today',
                  value: '${lock.lockedMinutesToday}m',
                  icon: Icons.timer_outlined,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: StatsCard(
                  label: 'Apps selected',
                  value: '${lock.blockedApps.length}',
                  icon: Icons.phonelink_lock,
                ),
              ),
            ],
          ),
          PrimaryButton(
            label: 'Manage locked apps',
            onPressed: () => context.push(RoutePaths.lockManageApps),
          ),
          const SizedBox(height: AppSpacing.md),
          const _PermissionsCard(),
          if (!lock.nativeLockSupported)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(
                'Real app blocking works on Android only (not Chrome).',
                style: AppTextStyles.caption(isDark: sl.isDark, color: sl.textSecondary),
              ),
            ),
          PremiumCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Selected apps', style: AppTextStyles.title(isDark: sl.isDark)),
                const SizedBox(height: AppSpacing.md),
                if (lock.blockedApps.isEmpty)
                  Text(
                    'None yet',
                    style: AppTextStyles.caption(isDark: sl.isDark, color: sl.textSecondary),
                  )
                else
                  ...lock.blockedApps.map(
                    (app) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: context.iconAccent.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const ThemedIcon(Icons.apps, size: 20),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  app.appName,
                                  style: AppTextStyles.bodyMedium(isDark: sl.isDark),
                                ),
                                if (app.packageName.isNotEmpty)
                                  Text(
                                    app.packageName,
                                    style: AppTextStyles.caption(
                                      isDark: sl.isDark,
                                      color: sl.textSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (lock.isLockEngaged && window.isInWindow)
                            const ThemedIcon(Icons.lock, size: 18),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SectionHeader(title: 'Unlock history'),
          PremiumCard(
            child: lock.verifications.isEmpty
                ? Text(
                    'Verify a prayer to see history',
                    style: AppTextStyles.caption(isDark: sl.isDark, color: sl.textSecondary),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < lock.verifications.length; i++) ...[
                        if (i > 0) const Divider(height: 20),
                        _unlockRow(
                          context,
                          '${lock.verifications[i].prayerName} ${lock.verifications[i].approved ? 'verified' : 'rejected'}',
                          DateFormat.jm().format(lock.verifications[i].createdAt),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _unlockRow(BuildContext context, String title, String time) {
    final sl = context.slTheme;
    return Row(
      children: [
        const ThemedIcon(Icons.lock_open_rounded, size: 20),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Text(title, style: AppTextStyles.bodyMedium(isDark: sl.isDark))),
        Text(time, style: AppTextStyles.caption(isDark: sl.isDark, color: sl.textSecondary)),
      ],
    );
  }
}

class _PermissionsCard extends ConsumerWidget {
  const _PermissionsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sl = context.slTheme;
    final perms = ref.watch(lockPermissionsProvider);

    return PremiumCard(
      child: perms.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('$e'),
        data: (p) {
          final ready = lockPermissionsComplete(p);
          final doneCount = lockPermissionSteps
              .where((s) => p[s.permissionKey] == true)
              .length;
          final nextStep = ready
              ? null
              : lockPermissionSteps[firstIncompleteLockStepIndex(p)];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Required for real lock (WhatsApp, etc.)',
                style: AppTextStyles.title(isDark: sl.isDark),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                ready
                    ? 'All 3 permissions enabled'
                    : '$doneCount of 3 done — complete setup step by step',
                style: AppTextStyles.caption(
                  isDark: sl.isDark,
                  color: sl.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final step in lockPermissionSteps)
                _permRow(step.title.split(':').last.trim(), p[step.permissionKey] == true),
              const SizedBox(height: AppSpacing.md),
              if (!ready) ...[
                if (nextStep != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Text(
                      'Next: ${nextStep.title}',
                      style: AppTextStyles.caption(isDark: sl.isDark),
                    ),
                  ),
                PrimaryButton(
                  label: doneCount == 0
                      ? 'Start step-by-step setup'
                      : 'Continue setup (step ${doneCount + 1})',
                  onPressed: () async {
                    await context.push(RoutePaths.lockSetupPermissions);
                    ref.invalidate(lockPermissionsProvider);
                  },
                ),
              ] else
                Text(
                  'All set — blocked apps will close at prayer time.',
                  style: AppTextStyles.caption(
                    isDark: sl.isDark,
                    color: AppColors.prayerCompleted,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _permRow(String label, bool ok) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle : Icons.error_outline,
            size: 18,
            color: ok ? AppColors.prayerCompleted : Colors.orange,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}

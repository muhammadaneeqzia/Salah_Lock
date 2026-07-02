import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/buttons/ghost_button.dart';
import 'package:nimazapp/core/widgets/buttons/primary_button.dart';
import 'package:nimazapp/core/widgets/cards/glass_card.dart';
import 'package:nimazapp/core/widgets/feedback/app_snackbar.dart';
import 'package:nimazapp/core/widgets/navigation/sub_page_scaffold.dart';
import 'package:nimazapp/core/widgets/onboarding/onboarding_page_indicator.dart';
import 'package:nimazapp/core/widgets/permissions/permission_step_card.dart';
import 'package:nimazapp/db/lock/data/lock_permission_steps.dart';
import 'package:nimazapp/db/lock/providers/lock_providers.dart';

/// Guides the user through each lock permission one at a time.
class LockPermissionsSetupScreen extends ConsumerStatefulWidget {
  const LockPermissionsSetupScreen({super.key});

  @override
  ConsumerState<LockPermissionsSetupScreen> createState() =>
      _LockPermissionsSetupScreenState();
}

class _LockPermissionsSetupScreenState
    extends ConsumerState<LockPermissionsSetupScreen>
    with WidgetsBindingObserver {
  int _stepIndex = 0;
  Map<String, bool> _perms = {};
  bool _loading = true;
  bool _waitingForReturn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _waitingForReturn) {
      _waitingForReturn = false;
      _onReturnedFromSettings();
    }
  }

  Future<void> _loadPermissions() async {
    final service = ref.read(lockPermissionsServiceProvider);
    final p = await service.checkLockPermissions();
    if (!mounted) return;
    setState(() {
      _perms = p;
      _loading = false;
      _stepIndex = firstIncompleteLockStepIndex(p).clamp(
        0,
        lockPermissionSteps.length - 1,
      );
    });
  }

  Future<void> _onReturnedFromSettings() async {
    final service = ref.read(lockPermissionsServiceProvider);
    final p = await service.checkLockPermissions();
    ref.invalidate(lockPermissionsProvider);
    if (!mounted) return;

    final step = lockPermissionSteps[_stepIndex];
    final granted = p[step.permissionKey] == true;

    setState(() => _perms = p);

    if (granted) {
      AppSnackBar.show(
        context,
        message: '${step.title.split(':').last.trim()} enabled',
        type: AppSnackBarType.success,
      );
      _advanceAfterGrant(p);
    } else {
      AppSnackBar.show(
        context,
        message: 'Permission not detected yet — try again or check settings',
        type: AppSnackBarType.warning,
      );
    }
  }

  void _advanceAfterGrant(Map<String, bool> p) {
    if (lockPermissionsComplete(p)) {
      setState(() => _stepIndex = lockPermissionSteps.length);
      return;
    }
    final next = firstIncompleteLockStepIndex(p);
    setState(() => _stepIndex = next.clamp(0, lockPermissionSteps.length - 1));
  }

  Future<void> _askAndOpenSettings(LockPermissionStepData step) async {
    final service = ref.read(lockPermissionsServiceProvider);
    if (service.isStepGranted(_perms, step.kind)) {
      _advanceAfterGrant(_perms);
      return;
    }

    final allow = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(step.askTitle),
        content: Text(step.askMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes, open settings'),
          ),
        ],
      ),
    );

    if (allow != true || !mounted) return;

    _waitingForReturn = true;
    await service.openPermissionStep(step.kind);
  }

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;

    if (_loading) {
      return const SubPageScaffold(
        title: 'Lock setup',
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_stepIndex >= lockPermissionSteps.length ||
        lockPermissionsComplete(_perms)) {
      return SubPageScaffold(
        title: 'All set',
        subtitle: 'WhatsApp and other apps will lock at prayer time.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.xl),
            Icon(
              Icons.check_circle,
              size: 72,
              color: AppColors.prayerCompleted,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'All 3 permissions are on. Add apps in Lock → Manage locked apps.',
              style: AppTextStyles.body(isDark: sl.isDark, color: sl.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: 'Back to Lock',
              onPressed: () => context.pop(),
            ),
          ],
        ),
      );
    }

    final step = lockPermissionSteps[_stepIndex];
    final granted = _perms[step.permissionKey] == true;
    final progress = (_stepIndex + 1) / lockPermissionSteps.length;

    return SubPageScaffold(
      title: 'Lock setup',
      subtitle: 'Step ${_stepIndex + 1} of ${lockPermissionSteps.length}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: sl.borderColor,
              color: context.iconAccent,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          OnboardingPageIndicator(
            count: lockPermissionSteps.length,
            currentIndex: _stepIndex,
          ),
          const SizedBox(height: AppSpacing.lg),
          PermissionStepCard(
            title: step.title,
            description: step.description,
            privacyNote: step.privacyNote,
            icon: step.icon,
          ),
          const SizedBox(height: AppSpacing.lg),
          GlassCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'In settings, do this:',
                  style: AppTextStyles.title(isDark: sl.isDark),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (var i = 0; i < step.instructions.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: context.iconAccent.withValues(alpha: 0.2),
                          child: Text(
                            '${i + 1}',
                            style: AppTextStyles.caption(isDark: sl.isDark),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            step.instructions[i],
                            style: AppTextStyles.bodyMedium(isDark: sl.isDark),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (granted) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Icon(Icons.check_circle, color: AppColors.prayerCompleted, size: 20),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'This step is done',
                  style: AppTextStyles.caption(
                    isDark: sl.isDark,
                    color: AppColors.prayerCompleted,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: granted ? 'Continue to next step' : 'Allow & open settings',
            onPressed: granted
                ? () => _advanceAfterGrant(_perms)
                : () => _askAndOpenSettings(step),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (!granted)
            GhostButton(
              label: 'I enabled it — check again',
              onPressed: _onReturnedFromSettings,
            ),
          if (_stepIndex > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            GhostButton(
              label: 'Previous step',
              onPressed: () => setState(() => _stepIndex--),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          GhostButton(
            label: 'Skip for now',
            onPressed: () => context.pop(),
          ),
        ],
      ),
    );
  }
}

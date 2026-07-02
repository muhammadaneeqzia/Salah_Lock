import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/navigation/route_paths.dart';
import 'package:nimazapp/core/services/app_flow_provider.dart';
import 'package:nimazapp/core/widgets/buttons/ghost_button.dart';
import 'package:nimazapp/core/widgets/buttons/primary_button.dart';
import 'package:nimazapp/core/widgets/onboarding/onboarding_page_indicator.dart';
import 'package:nimazapp/core/widgets/permissions/permission_step_card.dart';
import 'package:nimazapp/features/permissions/data/permission_steps.dart';
import 'package:nimazapp/db/lock/providers/lock_providers.dart';

class PermissionsFlowScreen extends ConsumerStatefulWidget {
  const PermissionsFlowScreen({super.key});

  @override
  ConsumerState<PermissionsFlowScreen> createState() =>
      _PermissionsFlowScreenState();
}

class _PermissionsFlowScreenState extends ConsumerState<PermissionsFlowScreen> {
  final _pageController = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _grantAndNext() async {
    await ref.read(appLockProvider.notifier).requestPermissions();
    if (_index < permissionSteps.length - 1) {
      await _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    } else {
      await ref.read(appFlowProvider.notifier).completePermissions();
      if (mounted) context.go(RoutePaths.home);
    }
  }

  Future<void> _skipAll() async {
    await ref.read(appFlowProvider.notifier).completePermissions();
    if (mounted) context.go(RoutePaths.home);
  }

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    final progress = (_index + 1) / permissionSteps.length;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: sl.backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          'Setup ${_index + 1} of ${permissionSteps.length}',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const Spacer(),
                        GhostButton(label: 'Skip setup', onPressed: _skipAll),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: sl.borderColor,
                        color: context.iconAccent,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: permissionSteps.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) {
                    final step = permissionSteps[i];
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenPadding,
                      ),
                      child: PermissionStepCard(
                        title: step.title,
                        description: step.description,
                        privacyNote: step.privacyNote,
                        icon: step.icon,
                        tone: step.tone,
                      ),
                    );
                  },
                ),
              ),
              OnboardingPageIndicator(
                count: permissionSteps.length,
                currentIndex: _index,
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                child: PrimaryButton(
                  label: _index == permissionSteps.length - 1
                      ? 'Enter SalahLock'
                      : 'Allow & continue',
                  onPressed: _grantAndNext,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

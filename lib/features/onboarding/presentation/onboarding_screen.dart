import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/navigation/route_paths.dart';
import 'package:nimazapp/core/services/app_flow_provider.dart';
import 'package:nimazapp/core/widgets/buttons/ghost_button.dart';
import 'package:nimazapp/core/widgets/buttons/primary_button.dart';
import 'package:nimazapp/core/widgets/effects/islamic_geometric_pattern.dart';
import 'package:nimazapp/core/widgets/onboarding/onboarding_page_indicator.dart';
import 'package:nimazapp/core/widgets/splash/salahlock_logo.dart';
import 'package:nimazapp/features/onboarding/data/onboarding_pages.dart';
import 'package:nimazapp/features/onboarding/presentation/widgets/onboarding_slide.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(appFlowProvider.notifier).completeOnboarding();
    if (mounted) context.go(RoutePaths.authWelcome);
  }

  void _next() {
    if (_index < onboardingPages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        body: IslamicGeometricPattern(
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    AppSpacing.sm,
                    AppSpacing.screenPadding,
                    0,
                  ),
                  child: Row(
                    children: [
                      const SalahLockLogo(size: 40, animate: false),
                      const Spacer(),
                      GhostButton(
                        label: 'Skip',
                        onPressed: _finish,
                        color: context.slTheme.textSecondary,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: onboardingPages.length,
                    onPageChanged: (i) => setState(() => _index = i),
                    itemBuilder: (context, i) {
                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 350),
                        switchInCurve: Curves.easeOutCubic,
                        child: OnboardingSlide(
                          key: ValueKey(i),
                          data: onboardingPages[i],
                        ),
                      );
                    },
                  ),
                ),
                OnboardingPageIndicator(
                  count: onboardingPages.length,
                  currentIndex: _index,
                ),
                const SizedBox(height: AppSpacing.lg),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    0,
                    AppSpacing.screenPadding,
                    AppSpacing.lg,
                  ),
                  child: Row(
                    children: [
                      if (_index > 0)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _pageController.previousPage(
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeOutCubic,
                            ),
                            child: const Text('Back'),
                          ),
                        ),
                      if (_index > 0) const SizedBox(width: AppSpacing.md),
                      Expanded(
                        flex: _index > 0 ? 2 : 1,
                        child: PrimaryButton(
                          label: _index == onboardingPages.length - 1
                              ? 'Get Started'
                              : 'Continue',
                          onPressed: _next,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

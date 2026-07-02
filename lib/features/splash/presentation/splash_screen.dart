import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/services/app_flow_provider.dart';
import 'package:nimazapp/core/widgets/animations/fade_animation.dart';
import 'package:nimazapp/core/widgets/effects/animated_gradient_background.dart';
import 'package:nimazapp/core/widgets/effects/particle_glow_background.dart';
import 'package:nimazapp/core/widgets/splash/salahlock_logo.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1800), _navigateNext);
  }

  void _navigateNext() {
    if (!mounted || _navigated) return;
    final flow = ref.read(appFlowProvider);
    if (!flow.isHydrated) {
      Future<void>.delayed(const Duration(milliseconds: 200), _navigateNext);
      return;
    }
    _navigated = true;
    context.go(flow.initialRoute);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AppFlowState>(appFlowProvider, (prev, next) {
      if (next.isHydrated && !_navigated) {
        Future<void>.delayed(const Duration(milliseconds: 400), _navigateNext);
      }
    });

    return Scaffold(
      body: AnimatedGradientBackground(
        colors: const [
          Color(0xFF004D61),
          Color(0xFF006075),
          Color(0xFF003848),
          Color(0xFF0A1A1E),
        ],
        child: ParticleGlowBackground(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  const SalahLockLogo(size: 96),
                  const SizedBox(height: AppSpacing.xl),
                  FadeAnimation(
                    delay: const Duration(milliseconds: 400),
                    child: Text(
                      'SalahLock',
                      style: AppTextStyles.displayLarge(color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FadeAnimation(
                    delay: const Duration(milliseconds: 700),
                    child: Text(
                      'Disconnect from distractions.\nConnect to Allah.',
                      style: AppTextStyles.body(color: Colors.white.withValues(alpha: 0.72)),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const Spacer(flex: 3),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

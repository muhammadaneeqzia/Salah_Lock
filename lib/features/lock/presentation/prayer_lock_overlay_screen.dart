import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/navigation/route_paths.dart';
import 'package:nimazapp/core/widgets/buttons/primary_button.dart';
import 'package:nimazapp/db/lock/providers/lock_providers.dart';

class PrayerLockOverlayScreen extends ConsumerWidget {
  const PrayerLockOverlayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lock = ref.watch(appLockProvider);
    final prayer = lock.activePrayerName ?? 'Prayer';

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppColors.headerGradient,
        ),
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.mosque_outlined, size: 72, color: Colors.white),
              const SizedBox(height: AppSpacing.lg),
              Text(
                '$prayer time',
                style: AppTextStyles.title(color: Colors.white).copyWith(fontSize: 32),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Selected apps are locked until you verify your salah with a photo.',
                style: AppTextStyles.bodyMedium(color: Colors.white70),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: 'Verify prayer & unlock',
                onPressed: () => context.push(RoutePaths.lockVerifyPrayer),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                '${lock.blockedApps.length} apps locked',
                style: AppTextStyles.caption(color: Colors.white60),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_shadows.dart';
import 'package:nimazapp/core/constants/app_durations.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/widgets/animations/scale_animation.dart';

class UnlockSuccessWidget extends StatelessWidget {
  const UnlockSuccessWidget({
    super.key,
    this.title = 'Alhamdulillah',
    this.subtitle = 'Your apps are unlocked. Stay mindful.',
    this.onContinue,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleAnimation(
              duration: AppDurations.successCelebration,
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.prayerCompletedGradient,
                  boxShadow: AppShadows.glow(color: AppColors.prayerCompleted),
                ),
                child: const Icon(Icons.lock_open_rounded, color: Colors.white, size: 40),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(title, style: AppTextStyles.displayMedium()),
            const SizedBox(height: AppSpacing.sm),
            Text(
              subtitle,
              style: AppTextStyles.body(color: Theme.of(context).colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            if (onContinue != null) ...[
              const SizedBox(height: AppSpacing.xl),
              TextButton(onPressed: onContinue, child: const Text('Continue')),
            ],
          ],
        ),
      ),
    );
  }
}

// Import shadow in unlock_success - need to add import
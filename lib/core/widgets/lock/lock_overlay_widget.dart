import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/buttons/primary_button.dart';
import 'package:nimazapp/core/widgets/lock/motivational_message_card.dart';

class LockOverlayWidget extends StatelessWidget {
  const LockOverlayWidget({
    super.key,
    required this.prayerName,
    required this.message,
    required this.onVerifyPrayer,
    this.timeRemaining,
  });

  final String prayerName;
  final String message;
  final VoidCallback onVerifyPrayer;
  final String? timeRemaining;

  @override
  Widget build(BuildContext context) {
    final gradient = context.slTheme.lockScreenGradient;

    return Material(
      color: AppColors.transparent,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(gradient: gradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: Column(
              children: [
                const Spacer(flex: 2),
                Icon(
                  Icons.mosque_outlined,
                  size: 56,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  prayerName,
                  style: AppTextStyles.headline(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                if (timeRemaining != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    timeRemaining!,
                    style: AppTextStyles.caption(color: Colors.white70),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                MotivationalMessageCard(message: message),
                const Spacer(flex: 3),
                Text(
                  'Complete your prayer to unlock',
                  style: AppTextStyles.body(color: Colors.white.withValues(alpha: 0.85)),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: 'Verify Prayer',
                  icon: Icons.check_circle_outline,
                  onPressed: onVerifyPrayer,
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

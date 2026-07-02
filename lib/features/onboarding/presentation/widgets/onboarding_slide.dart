import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/features/onboarding/data/onboarding_pages.dart';

class OnboardingSlide extends StatelessWidget {
  const OnboardingSlide({
    super.key,
    required this.data,
  });

  final OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
      child: Column(
        children: [
          Expanded(
            flex: 5,
            child: Center(
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxHeight: 280),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary.withValues(alpha: sl.isDark ? 0.25 : 0.12),
                      sl.cardBackground,
                    ],
                  ),
                  borderRadius: AppRadius.cardRadius,
                  border: Border.all(
                    color: sl.borderColor.withValues(alpha: 0.5),
                  ),
                ),
                child: Icon(
                  data.icon,
                  size: 88,
                  color: context.iconAccent,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Column(
              children: [
                Text(
                  data.title,
                  style: AppTextStyles.headline(isDark: sl.isDark),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  data.description,
                  style: AppTextStyles.body(
                    isDark: sl.isDark,
                    color: sl.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

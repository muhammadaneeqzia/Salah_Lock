import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';

class ProfileStatChip extends StatelessWidget {
  const ProfileStatChip({
    super.key,
    required this.value,
    required this.label,
    this.icon,
  });

  final String value;
  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.md,
          horizontal: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: sl.isDark ? 0.08 : 0.12),
          borderRadius: AppRadius.mediumRadius,
        ),
        child: Column(
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white.withValues(alpha: 0.9), size: 18),
              const SizedBox(height: AppSpacing.xs),
            ],
            Text(
              value,
              style: AppTextStyles.title(color: Colors.white).copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              label,
              style: AppTextStyles.caption(
                color: Colors.white.withValues(alpha: 0.75),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

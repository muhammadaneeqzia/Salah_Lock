import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';

class DangerButton extends StatelessWidget {
  const DangerButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isExpanded = true,
    this.outlined = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isExpanded;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    if (outlined) {
      return OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.error,
          side: const BorderSide(color: AppColors.error),
          minimumSize: Size(isExpanded ? double.infinity : 0, AppSpacing.minTouchTarget),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.mediumRadius),
        ),
        child: Text(label, style: AppTextStyles.button(color: AppColors.error)),
      );
    }
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.error,
        foregroundColor: Colors.white,
        minimumSize: Size(isExpanded ? double.infinity : 0, AppSpacing.minTouchTarget),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.mediumRadius),
      ),
      child: Text(label, style: AppTextStyles.button()),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/primitives/app_pressable.dart';

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isExpanded = true,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isExpanded;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    final enabled = onPressed != null && !isLoading;
    final fg = context.iconAccent;

    return AppPressable(
      onPressed: enabled ? onPressed : null,
      enabled: enabled,
      borderRadius: AppRadius.mediumRadius,
      child: Container(
        constraints: BoxConstraints(
          minHeight: AppSpacing.minTouchTarget,
          minWidth: isExpanded ? double.infinity : 0,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: sl.cardBackground,
          borderRadius: AppRadius.mediumRadius,
          border: Border.all(
            color: enabled ? fg.withValues(alpha: 0.5) : sl.borderColor,
            width: 1.5,
          ),
        ),
        alignment: Alignment.center,
        child: isLoading
            ? SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2, color: fg),
              )
            : icon != null
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 20, color: fg),
                      const SizedBox(width: AppSpacing.iconLabelGap),
                      Text(label, style: AppTextStyles.button(color: fg)),
                    ],
                  )
                : Text(label, style: AppTextStyles.button(color: fg)),
      ),
    );
  }
}

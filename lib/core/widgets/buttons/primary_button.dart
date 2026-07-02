import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_shadows.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/primitives/app_pressable.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isExpanded = true,
    this.semanticLabel,
    this.showGlow = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool isExpanded;
  final String? semanticLabel;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final isDark = context.isDarkMode;

    final content = Container(
      constraints: BoxConstraints(
        minHeight: AppSpacing.minTouchTarget,
        minWidth: isExpanded ? double.infinity : 0,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        gradient: enabled ? AppColors.primaryGradient : null,
        color: enabled ? null : AppColors.primary.withValues(alpha: 0.35),
        borderRadius: AppRadius.mediumRadius,
        boxShadow: enabled && showGlow
            ? AppShadows.glow(isDark: isDark)
            : null,
      ),
      alignment: Alignment.center,
      child: _buildChild(),
    );

    return AppPressable(
      onPressed: enabled ? onPressed : null,
      enabled: enabled,
      semanticLabel: semanticLabel ?? label,
      borderRadius: AppRadius.mediumRadius,
      child: isExpanded ? content : IntrinsicWidth(child: content),
    );
  }

  Widget _buildChild() {
    if (isLoading) {
      return const SizedBox(
        height: 22,
        width: 22,
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
      );
    }
    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: AppSpacing.iconLabelGap),
          Text(label, style: AppTextStyles.button()),
        ],
      );
    }
    return Text(label, style: AppTextStyles.button());
  }
}

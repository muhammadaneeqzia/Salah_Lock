import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.semanticLabel,
    this.backgroundColor,
    this.iconColor,
    this.size = AppSpacing.minTouchTarget,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final String? semanticLabel;
  final Color? backgroundColor;
  final Color? iconColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: backgroundColor ?? context.slTheme.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.mediumRadius,
        side: BorderSide(color: context.slTheme.borderColor.withValues(alpha: 0.5)),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: AppRadius.mediumRadius,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, color: iconColor ?? context.colors.onSurface, size: 22),
        ),
      ),
    );

    final wrapped = Semantics(
      button: true,
      label: semanticLabel ?? tooltip,
      child: button,
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: wrapped);
    }
    return wrapped;
  }
}

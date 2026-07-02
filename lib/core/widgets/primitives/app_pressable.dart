import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_durations.dart';
import 'package:nimazapp/core/constants/app_radius.dart';

/// Premium press feedback — scale + opacity with accessible tap target.
class AppPressable extends StatefulWidget {
  const AppPressable({
    super.key,
    required this.child,
    required this.onPressed,
    this.borderRadius,
    this.enabled = true,
    this.scaleDown = 0.97,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final BorderRadius? borderRadius;
  final bool enabled;
  final double scaleDown;
  final String? semanticLabel;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled && widget.onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        onTap: enabled ? widget.onPressed : null,
        child: AnimatedScale(
          scale: _pressed ? widget.scaleDown : 1,
          duration: AppDurations.fast,
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: enabled ? 1 : 0.5,
            duration: AppDurations.fast,
            child: Material(
              color: Colors.transparent,
              borderRadius: widget.borderRadius ?? AppRadius.mediumRadius,
              child: InkWell(
                onTap: enabled ? widget.onPressed : null,
                borderRadius: widget.borderRadius ?? AppRadius.mediumRadius,
                splashColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
                highlightColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.04),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

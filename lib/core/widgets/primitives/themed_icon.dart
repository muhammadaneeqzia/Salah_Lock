import 'package:flutter/material.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';

/// Icon that follows light/dark accent colors automatically.
class ThemedIcon extends StatelessWidget {
  const ThemedIcon(
    this.icon, {
    super.key,
    this.size = 24,
    this.muted = false,
    this.color,
  });

  final IconData icon;
  final double size;
  final bool muted;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      size: size,
      color: color ?? (muted ? context.iconMuted : context.iconAccent),
    );
  }
}

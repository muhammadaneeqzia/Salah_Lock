import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';

class PaddedSection extends StatelessWidget {
  const PaddedSection({
    super.key,
    required this.child,
    this.padding,
    this.spacingAfter,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? spacingAfter;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: padding ?? EdgeInsets.zero,
          child: child,
        ),
        SizedBox(height: spacingAfter ?? AppSpacing.section),
      ],
    );
  }
}

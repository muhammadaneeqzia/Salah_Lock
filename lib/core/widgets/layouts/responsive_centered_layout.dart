import 'package:flutter/material.dart';
import 'package:nimazapp/core/utils/responsive_utils.dart';

class ResponsiveCenteredLayout extends StatelessWidget {
  const ResponsiveCenteredLayout({
    super.key,
    required this.child,
    this.maxWidth = 480,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: ResponsiveUtils.value(
            context: context,
            mobile: double.infinity,
            tablet: maxWidth,
            desktop: maxWidth + 80,
          ),
        ),
        child: child,
      ),
    );
  }
}

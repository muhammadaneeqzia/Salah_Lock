import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';

/// Breakpoints for responsive SalahLock layouts.
abstract final class Breakpoints {
  static const double mobile = 600;
  static const double tablet = 900;
  static const double desktop = 1200;
}

enum DeviceType { mobile, tablet, desktop }

abstract final class ResponsiveUtils {
  static DeviceType deviceType(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= Breakpoints.desktop) return DeviceType.desktop;
    if (width >= Breakpoints.tablet) return DeviceType.tablet;
    return DeviceType.mobile;
  }

  static bool isMobile(BuildContext context) =>
      deviceType(context) == DeviceType.mobile;

  static bool isTabletOrLarger(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= Breakpoints.tablet;

  static double screenPadding(BuildContext context) =>
      isTabletOrLarger(context)
          ? AppSpacing.screenPaddingTablet
          : AppSpacing.screenPadding;

  static T value<T>({
    required BuildContext context,
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    switch (deviceType(context)) {
      case DeviceType.desktop:
        return desktop ?? tablet ?? mobile;
      case DeviceType.tablet:
        return tablet ?? mobile;
      case DeviceType.mobile:
        return mobile;
    }
  }

  static double scale(BuildContext context, double base) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= Breakpoints.desktop) return base * 1.15;
    if (width >= Breakpoints.tablet) return base * 1.08;
    return base;
  }
}

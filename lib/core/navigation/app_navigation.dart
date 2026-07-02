import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:nimazapp/core/navigation/root_navigator_key.dart';
import 'package:nimazapp/core/navigation/route_names.dart';

/// Navigates to the main Home tab after prayer unlock (clears /lock/* routes).
void navigateToHomeAfterUnlock() {
  void go() {
    final context = rootNavigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    context.goNamed(RouteNames.home);
  }

  final context = rootNavigatorKey.currentContext;
  if (context == null) return;

  if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) {
    go();
  } else {
    SchedulerBinding.instance.addPostFrameCallback((_) => go());
  }
}

/// Same destination using a widget [BuildContext] when available.
void navigateToHomeFrom(BuildContext context) {
  if (!context.mounted) return;
  context.goNamed(RouteNames.home);
}

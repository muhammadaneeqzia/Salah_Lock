import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/widgets/loading/app_loader.dart';

class FullScreenLoader extends StatelessWidget {
  const FullScreenLoader({
    super.key,
    this.message,
    this.barrierDismissible = false,
  });

  final String? message;
  final bool barrierDismissible;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.overlayDark,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: AppLoader(message: message),
        ),
      ),
    );
  }

  static void show(BuildContext context, {String? message}) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => FullScreenLoader(message: message),
    );
  }

  static void hide(BuildContext context) {
    Navigator.of(context, rootNavigator: true).pop();
  }
}

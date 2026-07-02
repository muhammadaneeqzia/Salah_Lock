import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/navigation/app_scaffold.dart';
import 'package:nimazapp/core/widgets/primitives/themed_icon.dart';

/// Full-screen detail / settings page with back navigation.
class SubPageScaffold extends StatelessWidget {
  const SubPageScaffold({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.actions,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;

    return AppScaffold(
      useGradientBackground: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const ThemedIcon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(title, style: AppTextStyles.title(isDark: sl.isDark)),
        actions: actions,
      ),
      body: AppScrollBody(
        children: [
          if (subtitle != null) ...[
            Text(
              subtitle!,
              style: AppTextStyles.body(
                isDark: sl.isDark,
                color: sl.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          child,
        ],
      ),
    );
  }
}

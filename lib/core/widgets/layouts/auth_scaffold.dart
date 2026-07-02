import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/effects/islamic_geometric_pattern.dart';
import 'package:nimazapp/core/widgets/splash/salahlock_logo.dart';

/// Auth / onboarding layout with safe status-bar padding.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.showLogo = false,
    this.showBack = true,
    this.scrollable = true,
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final bool showLogo;
  final bool showBack;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    final isDark = context.isDarkMode;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showLogo) ...[
          const Center(child: SalahLockLogo(size: 56, animate: false)),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (title != null) ...[
          Text(
            title!,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              subtitle!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: sl.textSecondary,
                  ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
        ],
        child,
      ],
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        body: IslamicGeometricPattern(
          child: SafeArea(
            child: Column(
              children: [
                if (showBack)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: context.iconAccent,
                        size: 20,
                      ),
                      onPressed: () => Navigator.maybePop(context),
                    ),
                  ),
                Expanded(
                  child: scrollable
                      ? SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.screenPadding,
                          ),
                          child: content,
                        )
                      : Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.screenPadding,
                          ),
                          child: content,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

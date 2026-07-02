import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/navigation/route_paths.dart';
import 'package:nimazapp/core/widgets/buttons/primary_button.dart';
import 'package:nimazapp/core/widgets/buttons/secondary_button.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/core/widgets/layouts/auth_scaffold.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;

    return AuthScaffold(
      showLogo: true,
      showBack: false,
      scrollable: true,
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Welcome to SalahLock',
            style: AppTextStyles.headline(isDark: sl.isDark),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'A calmer way to protect your salah.',
            style: AppTextStyles.body(
              isDark: sl.isDark,
              color: sl.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          PremiumCard(
            child: Text(
              '“Every prayer is a meeting with your Lord.”',
              style: AppTextStyles.body(isDark: sl.isDark).copyWith(
                fontStyle: FontStyle.italic,
                fontSize: 18,
                height: 1.45,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          PrimaryButton(
            label: 'Log in',
            icon: Icons.login_rounded,
            onPressed: () => context.push(RoutePaths.authLogin),
          ),
          const SizedBox(height: AppSpacing.md),
          SecondaryButton(
            label: 'Create account',
            onPressed: () => context.push(RoutePaths.authSignup),
          ),
        ],
      ),
    );
  }
}

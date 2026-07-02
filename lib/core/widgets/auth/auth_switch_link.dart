import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';

/// "Already have an account? Log in" style footer.
class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({
    super.key,
    required this.prompt,
    required this.actionLabel,
    required this.onTap,
  });

  final String prompt;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    final baseStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: sl.textSecondary,
        );
    final linkStyle = baseStyle?.copyWith(
      color: context.iconAccent,
      fontWeight: FontWeight.w700,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Center(
        child: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: baseStyle,
            children: [
              TextSpan(text: '$prompt '),
              TextSpan(
                text: actionLabel,
                style: linkStyle,
                recognizer: TapGestureRecognizer()..onTap = onTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

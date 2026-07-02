import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/primitives/themed_icon.dart';
import 'package:nimazapp/core/widgets/cards/glass_card.dart';
import 'package:nimazapp/core/widgets/illustrations/illustration_placeholder.dart';

class PermissionStepCard extends StatelessWidget {
  const PermissionStepCard({
    super.key,
    required this.title,
    required this.description,
    required this.privacyNote,
    required this.icon,
    this.tone = IllustrationTone.trust,
  });

  final String title;
  final String description;
  final String privacyNote;
  final IconData icon;
  final IllustrationTone tone;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IllustrationPlaceholder(icon: icon, tone: tone, height: 200),
        const SizedBox(height: AppSpacing.xl),
        Text(title, style: AppTextStyles.headline(isDark: sl.isDark)),
        const SizedBox(height: AppSpacing.md),
        Text(
          description,
          style: AppTextStyles.body(
            isDark: sl.isDark,
            color: sl.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        GlassCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ThemedIcon(Icons.verified_user_outlined, size: 22),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  privacyNote,
                  style: AppTextStyles.caption(isDark: sl.isDark),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

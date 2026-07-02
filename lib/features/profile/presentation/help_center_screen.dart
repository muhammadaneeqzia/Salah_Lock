import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/core/widgets/feedback/app_snackbar.dart';
import 'package:nimazapp/core/widgets/navigation/sub_page_scaffold.dart';
import 'package:nimazapp/features/mosques/utils/map_launcher.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  static const _faqs = [
    (
      'How does SalahLock work?',
      'During prayer windows, selected apps stay locked until you verify your salah. This helps reduce distractions and build consistency.',
    ),
    (
      'Is my data uploaded to a server?',
      'In this build, profile and preferences are stored on your device. Prayer logs and lock settings stay local.',
    ),
    (
      'Qibla compass is inaccurate',
      'Hold the phone flat, move it in a figure-8 to calibrate, and stay away from metal. Enable GPS for accurate Qibla bearing.',
    ),
    (
      'Mosques near me shows nothing',
      'Turn on location and internet. Results come from OpenStreetMap — some areas may have fewer mapped mosques.',
    ),
    (
      'How do I reset onboarding?',
      'Profile → Reset onboarding (demo) replays the welcome flow for testing.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;

    return SubPageScaffold(
      title: 'Help center',
      subtitle: 'FAQs, tips, and support for SalahLock.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PremiumCard(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: AppRadius.mediumRadius,
                  ),
                  child: Icon(Icons.support_agent, color: context.iconAccent, size: 32),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Need help?', style: AppTextStyles.title(isDark: sl.isDark)),
                      Text(
                        'We typically reply within 24 hours.',
                        style: AppTextStyles.caption(
                          isDark: sl.isDark,
                          color: sl.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _ContactTile(
            icon: Icons.email_outlined,
            title: 'Email support',
            subtitle: 'support@salahlock.app',
            onTap: () async {
              await openEmail(
                'support@salahlock.app',
                subject: 'SalahLock support',
                body: 'Describe your issue:\n\n',
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          _ContactTile(
            icon: Icons.chat_outlined,
            title: 'In-app feedback',
            subtitle: 'Send a quick message',
            onTap: () => AppSnackBar.show(
              context,
              message: 'Thanks! Feedback noted (demo).',
              type: AppSnackBarType.success,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'FREQUENTLY ASKED',
            style: AppTextStyles.caption(isDark: sl.isDark).copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ..._faqs.map(
            (f) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _FaqTile(question: f.$1, answer: f.$2),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;

    return Material(
      color: sl.cardBackground,
      borderRadius: AppRadius.mediumRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mediumRadius,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Icon(icon, color: context.iconAccent),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.bodyMedium(isDark: sl.isDark)),
                    Text(
                      subtitle,
                      style: AppTextStyles.caption(
                        isDark: sl.isDark,
                        color: sl.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: context.iconMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _FaqTile extends StatefulWidget {
  const _FaqTile({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;

    return Material(
      color: sl.cardBackground,
      borderRadius: AppRadius.mediumRadius,
      child: InkWell(
        onTap: () => setState(() => _expanded = !_expanded),
        borderRadius: AppRadius.mediumRadius,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.question,
                      style: AppTextStyles.bodyMedium(isDark: sl.isDark),
                    ),
                  ),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: context.iconMuted,
                  ),
                ],
              ),
              if (_expanded) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  widget.answer,
                  style: AppTextStyles.body(
                    isDark: sl.isDark,
                    color: sl.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

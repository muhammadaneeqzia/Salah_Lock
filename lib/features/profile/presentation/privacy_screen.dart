import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/core/widgets/feedback/app_snackbar.dart';
import 'package:nimazapp/core/widgets/navigation/sub_page_scaffold.dart';
import 'package:nimazapp/core/widgets/settings/settings_tile.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;

    return SubPageScaffold(
      title: 'Privacy & data',
      subtitle: 'Your salah data stays on this device.',
      child: Column(
        children: [
          PremiumCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield_outlined, color: context.iconAccent, size: 28),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'SalahLock does not upload your prayer history or lock logs to a server in this demo build. Preferences are stored locally.',
                    style: AppTextStyles.body(
                      isDark: sl.isDark,
                      color: sl.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SettingsGroup(
            children: [
              SettingsTile(
                icon: Icons.download_outlined,
                title: 'Export my data',
                subtitle: 'Download JSON backup',
                onTap: () => AppSnackBar.show(context, message: 'Export started (demo)'),
              ),
              SettingsTile(
                icon: Icons.delete_outline,
                title: 'Clear local cache',
                subtitle: 'Remove temporary files',
                onTap: () => AppSnackBar.show(
                  context,
                  message: 'Cache cleared',
                  type: AppSnackBarType.success,
                ),
              ),
              SettingsTile(
                icon: Icons.policy_outlined,
                title: 'Privacy policy',
                onTap: () {},
                showDivider: false,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

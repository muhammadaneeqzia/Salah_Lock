import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/prayer/prayer_status_badge.dart';

class PrayerTimeTile extends StatelessWidget {
  const PrayerTimeTile({
    super.key,
    required this.name,
    required this.time,
    required this.status,
    this.onTap,
    this.showDivider = true,
  });

  final String name;
  final String time;
  final PrayerBadgeStatus status;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Text(name, style: AppTextStyles.bodyMedium(isDark: sl.isDark)),
                  ),
                  Text(time, style: AppTextStyles.title(isDark: sl.isDark)),
                  const SizedBox(width: AppSpacing.md),
                  PrayerStatusBadge(status: status, compact: true),
                ],
              ),
            ),
          ),
        ),
        if (showDivider) Divider(height: 1, color: sl.borderColor),
      ],
    );
  }
}

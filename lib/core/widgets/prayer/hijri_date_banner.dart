import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/primitives/themed_icon.dart';

class HijriDateBanner extends StatelessWidget {
  const HijriDateBanner({
    super.key,
    required this.hijriLabel,
    this.weekday,
    this.gregorianLabel,
  });

  final String hijriLabel;
  final String? weekday;
  final String? gregorianLabel;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    if (hijriLabel.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: context.iconAccent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: sl.borderColor),
      ),
      child: Row(
        children: [
          const ThemedIcon(Icons.calendar_month_outlined, size: 22),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (weekday != null && weekday!.isNotEmpty)
                  Text(
                    weekday!,
                    style: AppTextStyles.caption(
                      isDark: sl.isDark,
                      color: sl.textSecondary,
                    ),
                  ),
                Text(
                  hijriLabel,
                  style: AppTextStyles.bodyMedium(isDark: sl.isDark),
                ),
                if (gregorianLabel != null && gregorianLabel!.isNotEmpty)
                  Text(
                    gregorianLabel!,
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
    );
  }
}

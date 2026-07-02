import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/data/daily_inspirations.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/core/widgets/primitives/themed_icon.dart';

class DailyInspirationCard extends StatelessWidget {
  const DailyInspirationCard({super.key});

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    final item = DailyInspiration.forDay(DateTime.now());
    final isQuran = item.type == 'quran';

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ThemedIcon(
                isQuran ? Icons.menu_book_outlined : Icons.format_quote,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                isQuran ? 'Daily ayah' : 'Daily hadith',
                style: AppTextStyles.caption(
                  isDark: sl.isDark,
                  color: sl.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '"${item.text}"',
            style: AppTextStyles.bodyMedium(isDark: sl.isDark).copyWith(
              fontStyle: FontStyle.italic,
              height: 1.45,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            item.source,
            style: AppTextStyles.caption(
              isDark: sl.isDark,
              color: context.iconAccent,
            ),
          ),
        ],
      ),
    );
  }
}

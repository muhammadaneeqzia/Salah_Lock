import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/data/asma_ul_husna.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/feedback/app_snackbar.dart';
import 'package:nimazapp/core/widgets/navigation/sub_page_scaffold.dart';

class AsmaUlHusnaScreen extends StatelessWidget {
  const AsmaUlHusnaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;

    return SubPageScaffold(
      title: 'Names of Allah',
      subtitle: 'Asma ul-Husna — learn, reflect, and copy.',
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: AsmaUlHusna.names.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) {
          final n = AsmaUlHusna.names[index];
          return Material(
            color: sl.cardBackground,
            borderRadius: AppRadius.largeRadius,
            child: InkWell(
              onTap: () {
                Clipboard.setData(
                  ClipboardData(text: '${n.arabic}\n${n.transliteration} — ${n.meaning}'),
                );
                AppSnackBar.show(
                  context,
                  message: 'Copied ${n.transliteration}',
                  type: AppSnackBarType.success,
                );
              },
              borderRadius: AppRadius.largeRadius,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: context.iconAccent.withValues(alpha: 0.15),
                      child: Text(
                        '${index + 1}',
                        style: AppTextStyles.caption(isDark: sl.isDark),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            n.arabic,
                            style: AppTextStyles.title(isDark: sl.isDark),
                            textDirection: TextDirection.rtl,
                          ),
                          Text(
                            n.transliteration,
                            style: AppTextStyles.bodyMedium(isDark: sl.isDark),
                          ),
                          Text(
                            n.meaning,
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
            ),
          );
        },
      ),
    );
  }
}

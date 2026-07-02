import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/data/adhkar_content.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';

class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key});

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final Map<String, int> _counts = {};

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  String _key(AdhkarSection section, int index) => '${section.title}_$index';

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Adhkar')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.md,
              AppSpacing.screenPadding,
              0,
            ),
            child: Text(
              'Morning & evening remembrance with counter.',
              style: AppTextStyles.caption(isDark: sl.isDark, color: sl.textSecondary),
            ),
          ),
          TabBar(
            controller: _tabs,
            tabs: const [
              Tab(text: 'Morning'),
              Tab(text: 'Evening'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _sectionList(AdhkarContent.morning, sl.isDark),
                _sectionList(AdhkarContent.evening, sl.isDark),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionList(AdhkarSection section, bool isDark) {
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: AppSpacing.section),
      itemCount: section.items.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final item = section.items[index];
        final key = _key(section, index);
        final count = _counts[key] ?? 0;
        final done = count >= item.repeat;

        return PremiumCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                item.text,
                style: AppTextStyles.title(isDark: isDark),
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                item.translation,
                style: AppTextStyles.body(
                  isDark: isDark,
                  color: context.slTheme.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Text(
                    '$count / ${item.repeat}',
                    style: AppTextStyles.caption(isDark: isDark).copyWith(
                      color: done ? AppColors.prayerCompleted : null,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton.filledTonal(
                    onPressed: done
                        ? null
                        : () {
                            HapticFeedback.lightImpact();
                            setState(() => _counts[key] = count + 1);
                          },
                    icon: const Icon(Icons.add),
                  ),
                  if (count > 0)
                    TextButton(
                      onPressed: () => setState(() => _counts[key] = 0),
                      child: const Text('Reset'),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

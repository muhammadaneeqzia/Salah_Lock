import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/primitives/themed_icon.dart';

class StreakCounter extends StatelessWidget {
  const StreakCounter({
    super.key,
    required this.count,
    this.label = 'Day streak',
    this.icon = Icons.local_fire_department_rounded,
    this.compact = false,
  });

  final int count;
  final String label;
  final IconData icon;

  /// Smaller count text and wrapped label (for tight layouts).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    final countStyle = AppTextStyles.streakCount().copyWith(
      fontSize: compact ? 28 : 36,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ThemedIcon(icon, size: compact ? 24 : 28),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text('$count', style: countStyle),
              ),
              Text(
                label,
                style: AppTextStyles.caption(
                  isDark: sl.isDark,
                  color: sl.textSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/core/widgets/dashboard/streak_counter.dart';
import 'package:nimazapp/core/widgets/streaks/progress_ring.dart';

/// Streak count + weekly ring — adapts to narrow screens (no horizontal overflow).
class StreakSummaryCard extends StatelessWidget {
  const StreakSummaryCard({
    super.key,
    required this.streakCount,
    required this.weekProgress,
    this.counterLabel = 'Day streak',
  });

  final int streakCount;
  final double weekProgress;
  final String counterLabel;

  @override
  Widget build(BuildContext context) {
    final weekPct = (weekProgress.clamp(0.0, 1.0) * 100).round();

    return PremiumCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxW = constraints.maxWidth;
          final ringSize = (maxW * 0.34).clamp(80.0, 112.0);
          final stackVertically = maxW < 360;

          final counter = StreakCounter(
            count: streakCount,
            label: counterLabel,
            compact: stackVertically,
          );

          final ring = ProgressRing(
            progress: weekProgress,
            size: ringSize,
            strokeWidth: ringSize < 96 ? 8 : 10,
            centerLabel: '$weekPct%',
            centerSubLabel: 'This week',
          );

          if (stackVertically) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                counter,
                const SizedBox(height: AppSpacing.lg),
                Center(child: ring),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: counter),
              const SizedBox(width: AppSpacing.sm),
              ring,
            ],
          );
        },
      ),
    );
  }
}

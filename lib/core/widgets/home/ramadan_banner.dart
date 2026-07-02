import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/navigation/route_paths.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/db/ramadan/providers/ramadan_providers.dart';

class RamadanBanner extends ConsumerWidget {
  const RamadanBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isRamadan = ref.watch(isRamadanProvider);
    if (!isRamadan) return const SizedBox.shrink();

    final sl = context.slTheme;
    final hub = ref.watch(ramadanHubProvider);

    return PremiumCard(
      gradient: sl.primaryGradient,
      onTap: () => context.push(RoutePaths.featureRamadan),
      child: Row(
        children: [
          const Text('🌙', style: TextStyle(fontSize: 32)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ramadan Mubarak',
                  style: AppTextStyles.title(color: Colors.white),
                ),
                Text(
                  hub.isLoading
                      ? 'Track fasting & spiritual goals'
                      : hub.fastedToday
                          ? 'Today\'s fast logged ✓ · ${hub.stats?.fastingDays ?? 0} days'
                          : 'Tap to log today\'s fast · ${hub.stats?.fastingDays ?? 0} days',
                  style: AppTextStyles.caption(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: Colors.white.withValues(alpha: 0.9)),
        ],
      ),
    );
  }
}

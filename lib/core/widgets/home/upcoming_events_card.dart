import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/navigation/route_paths.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/core/widgets/primitives/themed_icon.dart';
import 'package:nimazapp/db/calendar/providers/islamic_calendar_providers.dart';

/// Home widget — next Islamic occasions from Supabase + API.
class UpcomingEventsCard extends ConsumerWidget {
  const UpcomingEventsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sl = context.slTheme;
    final events = ref.watch(upcomingIslamicEventsProvider);

    return events.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (list) {
        if (list.isEmpty) return const SizedBox.shrink();
        final top = list.take(3).toList();

        return PremiumCard(
          onTap: () => context.push(RoutePaths.featureCalendar),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const ThemedIcon(Icons.event, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Upcoming occasions',
                    style: AppTextStyles.title(isDark: sl.isDark),
                  ),
                  const Spacer(),
                  const ThemedIcon(Icons.chevron_right, size: 20, muted: true),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final e in top) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Row(
                    children: [
                      if (e.isMajor)
                        Icon(Icons.star, size: 14, color: context.iconAccent),
                      if (e.isMajor) const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          e.title,
                          style: AppTextStyles.bodyMedium(isDark: sl.isDark),
                        ),
                      ),
                      Text(
                        e.hijriLabel,
                        style: AppTextStyles.caption(
                          isDark: sl.isDark,
                          color: sl.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

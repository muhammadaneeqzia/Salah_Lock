import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/extensions/theme_extensions.dart';
import 'package:nimazapp/core/widgets/profile/profile_stat_chip.dart';

class ProfileHeroCard extends StatelessWidget {
  const ProfileHeroCard({
    super.key,
    required this.name,
    required this.email,
    required this.streakDays,
    required this.prayersThisWeek,
    required this.focusTimeLabel,
    this.onEdit,
    this.phone,
    this.city,
    this.isLoading = false,
  });

  final String name;
  final String email;
  final VoidCallback? onEdit;
  final String streakDays;
  final String prayersThisWeek;
  final String focusTimeLabel;
  final String? phone;
  final String? city;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Container(
      decoration: BoxDecoration(
        gradient: sl.primaryGradient,
        borderRadius: AppRadius.largeRadius,
        boxShadow: sl.cardShadow,
      ),
      child: Stack(
        children: [
          Positioned(
            right: -24,
            top: -24,
            child: Icon(
              Icons.mosque_outlined,
              size: 120,
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      child: Text(
                        initial,
                        style: AppTextStyles.headline(color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: AppTextStyles.title(color: Colors.white),
                          ),
                          Text(
                            email,
                            style: AppTextStyles.caption(
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (phone != null && phone!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              phone!,
                              style: AppTextStyles.caption(
                                color: Colors.white.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                          if (city != null && city!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              city!,
                              style: AppTextStyles.caption(
                                color: Colors.white.withValues(alpha: 0.7),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          const SizedBox(height: AppSpacing.xs),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondary.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'SalahLock Member',
                              style: AppTextStyles.caption(
                                color: Colors.white,
                              ).copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (onEdit != null)
                      IconButton(
                        onPressed: onEdit,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.15),
                        ),
                        icon: const Icon(Icons.edit_outlined, color: Colors.white, size: 20),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                if (isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  )
                else
                  Row(
                    children: [
                      ProfileStatChip(
                        value: streakDays,
                        label: 'Day streak',
                        icon: Icons.local_fire_department_outlined,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      ProfileStatChip(
                        value: prayersThisWeek,
                        label: 'This week',
                        icon: Icons.check_circle_outline,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      ProfileStatChip(
                        value: focusTimeLabel,
                        label: 'Locked today',
                        icon: Icons.hourglass_bottom_outlined,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

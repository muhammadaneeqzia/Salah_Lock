import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/buttons/ghost_button.dart';
import 'package:nimazapp/core/widgets/buttons/primary_button.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/core/widgets/feedback/app_snackbar.dart';
import 'package:nimazapp/core/widgets/navigation/sub_page_scaffold.dart';
import 'package:nimazapp/core/widgets/primitives/themed_icon.dart';
import 'package:nimazapp/core/widgets/qibla/kaaba_illustration.dart';
import 'package:nimazapp/core/widgets/qibla/qibla_compass_dial.dart';
import 'package:nimazapp/core/widgets/qibla/qibla_static_hint.dart';
import 'package:nimazapp/features/qibla/providers/qibla_provider.dart'
    show QiblaBearingSource, QiblaCompassMode, QiblaState, qiblaProvider;
import 'package:nimazapp/features/qibla/utils/qibla_calculator.dart';
import 'package:nimazapp/features/qibla/utils/qibla_platform.dart';

class QiblaCompassScreen extends ConsumerWidget {
  const QiblaCompassScreen({super.key});

  Future<void> _onLocationAction(
    BuildContext context,
    WidgetRef ref,
    QiblaState state,
  ) async {
    final notifier = ref.read(qiblaProvider.notifier);

    if (state.isWeb || !qiblaCanOpenLocationSettings) {
      await notifier.refreshLocation();
      if (!context.mounted) return;
      AppSnackBar.show(
        context,
        message: 'Click the lock icon in the browser bar and allow Location, then refresh.',
        type: AppSnackBarType.info,
      );
      return;
    }

    final opened = await notifier.openLocationSettings();
    if (!context.mounted) return;
    if (!opened) {
      await notifier.refreshLocation();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(qiblaProvider);
    final notifier = ref.read(qiblaProvider.notifier);
    final sl = context.slTheme;
    final bearing = state.qiblaBearing ?? 0;
    final compassSize = MediaQuery.sizeOf(context).width * 0.85;

    final showDial = state.showLiveCompass ||
        state.compassMode == QiblaCompassMode.staticBearing;

    return SubPageScaffold(
      title: 'Qibla compass',
      subtitle: state.isWeb
          ? 'Allow browser location. Qibla from Aladhan API.'
          : 'Hold phone flat. Qibla via Aladhan · rotate until Kaaba points to PHONE ↑',
      child: Column(
        children: [
          _LocationCard(
            state: state,
            bearing: bearing,
            onRefresh: notifier.refreshLocation,
          ),
          if (state.errorMessage != null) ...[
            const SizedBox(height: AppSpacing.md),
            _InfoBanner(
              message: state.errorMessage!,
              isWarning: true,
              onAction: state.usingDefaultLocation
                  ? () => _onLocationAction(context, ref, state)
                  : notifier.refreshLocation,
              actionLabel: state.isWeb || !qiblaCanOpenLocationSettings
                  ? 'Allow & refresh'
                  : (state.usingDefaultLocation ? 'Open GPS' : 'Retry'),
            ),
          ],
          if (state.compassMode == QiblaCompassMode.staticBearing) ...[
            const SizedBox(height: AppSpacing.md),
            QiblaStaticHint(
              bearing: bearing,
              cardinal: bearingToCardinal(bearing),
              isWeb: state.isWeb,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          if (state.showLiveCompass)
            _StatusChip(
              aligned: state.isAligned,
              label: state.isAligned
                  ? 'Facing Qibla — Allahu Akbar'
                  : 'Rotate until Kaaba aligns with PHONE ↑',
            ),
          if (state.showLiveCompass) const SizedBox(height: AppSpacing.md),
          Container(
            width: compassSize,
            height: compassSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  blurRadius: 32,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: showDial
                ? QiblaCompassDial(
                    size: compassSize,
                    qiblaRotationDegrees: state.qiblaRotationDegrees,
                    heading: state.compassMode == QiblaCompassMode.staticBearing
                        ? 0
                        : state.heading,
                    qiblaBearing: bearing,
                    isAligned: state.isAligned,
                    isStaticMode:
                        state.compassMode == QiblaCompassMode.staticBearing,
                  )
                : _CompassLoading(
                    isWeb: state.isWeb,
                    compassAvailable: state.compassAvailable,
                  ),
          ),
          const SizedBox(height: AppSpacing.lg),
          PremiumCard(
            gradient: sl.primaryGradient,
            child: Row(
              children: [
                const KaabaIllustration(size: 88, glow: true, showLabel: true),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Masjid al-Haram',
                        style: AppTextStyles.title(color: Colors.white),
                      ),
                      Text(
                        KaabaCoordinates.cityCountry,
                        style: AppTextStyles.caption(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${KaabaCoordinates.formatLat(KaabaCoordinates.latitude)} · '
                        '${KaabaCoordinates.formatLon(KaabaCoordinates.longitude)}',
                        style: AppTextStyles.caption(
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        state.distanceToKaabaKm != null
                            ? '${state.distanceToKaabaKm!.toStringAsFixed(0)} km to the Kaaba'
                            : 'The Qibla for all Muslims worldwide',
                        style: AppTextStyles.caption(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (state.showLiveCompass)
            Text(
              'Heading ${state.heading!.toStringAsFixed(0)}° · Offset ${state.qiblaRotationDegrees!.toStringAsFixed(0)}°',
              style: AppTextStyles.caption(
                isDark: sl.isDark,
                color: sl.textSecondary,
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          _InfoBanner(
            message: state.isWeb
                ? 'On Chrome: allow Location when prompted. Live compass works best on the mobile app.'
                : 'Hold phone flat. Move in a figure-8 away from metal to calibrate.',
            isWarning: false,
          ),
          if (state.usingDefaultLocation) ...[
            const SizedBox(height: AppSpacing.md),
            if (qiblaCanOpenLocationSettings)
              PrimaryButton(
                label: 'Open GPS settings',
                onPressed: () => _onLocationAction(context, ref, state),
              )
            else
              GhostButton(
                label: 'Refresh location',
                onPressed: notifier.refreshLocation,
              ),
          ],
        ],
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.state,
    required this.bearing,
    required this.onRefresh,
  });

  final QiblaState state;
  final double bearing;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;

    return PremiumCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: context.iconAccent.withValues(alpha: 0.15),
              borderRadius: AppRadius.mediumRadius,
            ),
            child: state.isLoadingLocation
                ? const Padding(
                    padding: EdgeInsets.all(10),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    state.usingDefaultLocation
                        ? Icons.location_off_outlined
                        : Icons.my_location,
                    color: context.iconAccent,
                  ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.locationLabel,
                  style: AppTextStyles.bodyMedium(isDark: sl.isDark),
                ),
                const SizedBox(height: 2),
                Text(
                  'Qibla ${bearing.toStringAsFixed(1)}° ${bearingToCardinal(bearing)}'
                  '${state.distanceToKaabaKm != null ? ' · ${state.distanceToKaabaKm!.toStringAsFixed(0)} km' : ''}'
                  '${state.bearingSource == QiblaBearingSource.aladhan ? ' · Aladhan' : ''}',
                  style: AppTextStyles.caption(
                    isDark: sl.isDark,
                    color: sl.textSecondary,
                  ),
                ),
                if (!state.usingDefaultLocation) ...[
                  const SizedBox(height: 2),
                  Text(
                    'You: ${KaabaCoordinates.formatLat(state.latitude)} · '
                    '${KaabaCoordinates.formatLon(state.longitude)}',
                    style: AppTextStyles.caption(
                      isDark: sl.isDark,
                      color: sl.textSecondary,
                    ),
                  ),
                ],
                if (state.showLiveCompass && state.heading != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Compass ${state.heading!.toStringAsFixed(0)}° · '
                    'turn ${state.qiblaRotationDegrees!.toStringAsFixed(0)}° to Qibla',
                    style: AppTextStyles.caption(
                      isDark: sl.isDark,
                      color: sl.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            icon: const ThemedIcon(Icons.refresh, size: 22),
            onPressed: onRefresh,
            tooltip: 'Refresh location',
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.aligned, required this.label});

  final bool aligned;
  final String label;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: aligned
            ? AppColors.success.withValues(alpha: 0.18)
            : AppColors.primary.withValues(alpha: 0.08),
        borderRadius: AppRadius.mediumRadius,
        border: Border.all(
          color: aligned
              ? AppColors.success
              : AppColors.primary.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            aligned ? Icons.check_circle : Icons.screen_rotation,
            color: aligned ? AppColors.success : context.iconAccent,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              label,
              style: AppTextStyles.bodyMedium(isDark: sl.isDark).copyWith(
                color: aligned ? AppColors.success : null,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompassLoading extends StatelessWidget {
  const _CompassLoading({
    required this.isWeb,
    required this.compassAvailable,
  });

  final bool isWeb;
  final bool compassAvailable;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;

    return ColoredBox(
      color: sl.cardBackground,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!compassAvailable) ...[
              const ThemedIcon(Icons.explore_off_outlined, size: 48),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Compass unavailable',
                style: AppTextStyles.body(isDark: sl.isDark),
              ),
            ] else ...[
              const CircularProgressIndicator(),
              const SizedBox(height: AppSpacing.md),
              Text(
                isWeb ? 'Reading location & compass…' : 'Calibrating compass…',
                style: AppTextStyles.caption(isDark: sl.isDark),
              ),
              const SizedBox(height: AppSpacing.lg),
              const KaabaIllustration(size: 90, glow: true, showLabel: true),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({
    required this.message,
    required this.isWarning,
    this.onAction,
    this.actionLabel,
  });

  final String message;
  final bool isWarning;
  final VoidCallback? onAction;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    final color = isWarning ? AppColors.warning : AppColors.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppRadius.mediumRadius,
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isWarning ? Icons.info_outline : Icons.lightbulb_outline,
            color: color,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.caption(isDark: context.slTheme.isDark),
            ),
          ),
          if (onAction != null && actionLabel != null)
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}

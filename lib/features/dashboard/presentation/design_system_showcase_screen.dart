import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/services/theme_mode_provider.dart';
import 'package:nimazapp/core/widgets/widgets.dart';

/// Design system gallery — demonstrates all reusable UI building blocks.
class DesignSystemShowcaseScreen extends ConsumerStatefulWidget {
  const DesignSystemShowcaseScreen({super.key});

  @override
  ConsumerState<DesignSystemShowcaseScreen> createState() =>
      _DesignSystemShowcaseScreenState();
}

class _DesignSystemShowcaseScreenState
    extends ConsumerState<DesignSystemShowcaseScreen> {
  int _navIndex = 0;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleTheme() {
    final current = ref.read(themeModeProvider);
    ref.read(themeModeProvider.notifier).state =
        current == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(
        title: const Text('SalahLock Design System'),
        actions: [
          AppIconButton(
            icon: context.isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            onPressed: _toggleTheme,
            tooltip: 'Toggle theme',
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _navIndex,
        onTap: (i) => setState(() => _navIndex = i),
        items: const [
          SalahLockNavItem(
            icon: Icons.home_outlined,
            selectedIcon: Icons.home_rounded,
            label: 'Home',
          ),
          SalahLockNavItem(
            icon: Icons.mosque_outlined,
            selectedIcon: Icons.mosque,
            label: 'Prayer',
          ),
          SalahLockNavItem(
            icon: Icons.lock_outline,
            selectedIcon: Icons.lock,
            label: 'Lock',
          ),
          SalahLockNavItem(
            icon: Icons.settings_outlined,
            selectedIcon: Icons.settings,
            label: 'Settings',
          ),
        ],
      ),
      body: AppScrollBody(
        children: [
          FadeAnimation(
            child: SlideAnimation(
              child: _buildHeader(context),
            ),
          ),
          const SectionHeader(
            title: 'Buttons',
            subtitle: 'Primary actions and variants',
          ),
          PrimaryButton(label: 'Verify Prayer', icon: Icons.check, onPressed: () {}),
          const SizedBox(height: AppSpacing.md),
          SecondaryButton(label: 'Manage Apps', onPressed: () {}),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: GhostButton(label: 'Skip', onPressed: () {}),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: DangerButton(label: 'Reset', onPressed: () {}, outlined: true),
              ),
            ],
          ),
          const SectionHeader(title: 'Cards & prayer'),
          PrayerCard(
            prayerName: 'Dhuhr',
            time: '12:45 PM',
            status: PrayerCardStatus.active,
            subtitle: 'Apps locked until verified',
            onTap: () {},
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: StatsCard(
                  label: 'Streak',
                  value: '14',
                  icon: Icons.local_fire_department,
                  trend: '+2 this week',
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: StatsCard(label: 'On time', value: '92%', icon: Icons.schedule),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          FeatureCard(
            title: 'App lock schedule',
            description: 'Choose which apps lock during prayer',
            icon: Icons.apps,
            onTap: () => AppSnackBar.show(
              context,
              message: 'Feature preview — no logic wired',
              type: AppSnackBarType.info,
            ),
          ),
          const SectionHeader(title: 'Inputs'),
          SearchField(
            controller: _searchController,
            hint: 'Search apps to lock',
            onClear: () => _searchController.clear(),
          ),
          const SizedBox(height: AppSpacing.lg),
          const CustomTextField(
            label: 'Email',
            hint: 'you@example.com',
            prefixIcon: Icon(Icons.email_outlined),
          ),
          const SectionHeader(title: 'Dashboard widgets'),
          DailyProgressCard(completedPrayers: 3, totalPrayers: 5),
          const SizedBox(height: AppSpacing.md),
          ActivityChartCard(
            values: const [1, 0.6, 1, 0.8, 1, 0.4, 0.9],
          ),
          const SizedBox(height: AppSpacing.md),
          StreakCounter(count: 14),
          const SectionHeader(title: 'Prayer list'),
          ...[
            ('Fajr', '5:12 AM', PrayerBadgeStatus.completed),
            ('Dhuhr', '12:45 PM', PrayerBadgeStatus.active),
            ('Asr', '4:20 PM', PrayerBadgeStatus.pending),
          ].map(
            (e) => PrayerTimeTile(
              name: e.$1,
              time: e.$2,
              status: e.$3,
              showDivider: e.$1 != 'Asr',
            ),
          ),
          const SectionHeader(title: 'Loading states'),
          const ShimmerListPlaceholder(itemCount: 2),
          const SectionHeader(title: 'Lock preview'),
          SizedBox(
            height: 280,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: LockOverlayWidget(
                prayerName: 'Maghrib',
                message: 'The prayer is better than sleep',
                timeRemaining: 'Window ends in 18 min',
                onVerifyPrayer: () {},
              ),
            ),
          ),
          const SectionHeader(title: 'Verification UI'),
          VerificationPreviewCard(onRetake: () {}),
          const SizedBox(height: AppSpacing.lg),
          Center(child: CameraCaptureButton(onPressed: () {})),
          const SectionHeader(title: 'Feedback states'),
          GlassCard(
            child: UnlockSuccessWidget(onContinue: () {}),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SalahLock',
          style: context.textTheme.displayMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Islamic productivity · Design system v1',
          style: context.textTheme.bodySmall?.copyWith(
            color: context.slTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/services/user_preferences_provider.dart';
import 'package:nimazapp/core/widgets/feedback/app_snackbar.dart';
import 'package:nimazapp/db/adhan/adhan_player_service.dart';
import 'package:nimazapp/db/adhan/adhan_tone.dart';
import 'package:nimazapp/core/widgets/navigation/sub_page_scaffold.dart';
import 'package:nimazapp/core/widgets/settings/settings_tile.dart';
import 'package:nimazapp/db/notifications/prayer_notification_service.dart';

class NotificationsSettingsScreen extends ConsumerWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(userPreferencesProvider);
    final notifier = ref.read(userPreferencesProvider.notifier);

    return SubPageScaffold(
      title: 'Notifications',
      subtitle: 'Adhan and reminders use your GPS prayer times.',
      child: Column(
        children: [
          SettingsGroup(
            title: 'Prayer & Adhan',
            children: [
              SettingsToggleTile(
                icon: Icons.notifications_active_outlined,
                title: 'Prayer alerts',
                subtitle: 'Notify at each salah time for your location',
                value: prefs.prayerReminders,
                onChanged: (v) async {
                  await notifier.setPrayerReminders(v);
                  if (v) {
                    await PrayerNotificationService.instance
                        .requestPermission();
                  }
                },
              ),
              SettingsToggleTile(
                icon: Icons.volume_up_outlined,
                title: 'Adhan sound',
                subtitle: 'Play sound at prayer time (Fajr & Maghrib by default)',
                value: prefs.adhanSound,
                onChanged: prefs.prayerReminders
                    ? notifier.setAdhanSound
                    : (_) {},
              ),
              SettingsToggleTile(
                icon: Icons.mosque_outlined,
                title: 'Adhan for all 5 prayers',
                subtitle: 'Off = Fajr & Maghrib only; On = every salah',
                value: prefs.adhanAllPrayers,
                onChanged: prefs.prayerReminders && prefs.adhanSound
                    ? notifier.setAdhanAllPrayers
                    : (_) {},
              ),
              _PreReminderTile(
                minutes: prefs.prePrayerReminderMinutes,
                enabled: prefs.prayerReminders,
                onChanged: notifier.setPrePrayerReminderMinutes,
              ),
              _AdhanToneTile(
                selected: prefs.adhanToneEnum,
                enabled: prefs.prayerReminders && prefs.adhanSound,
                onSelect: (tone) => notifier.setAdhanTone(tone.id),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SettingsGroup(
            title: 'Focus',
            children: [
              SettingsToggleTile(
                icon: Icons.do_not_disturb_on_total_silence_outlined,
                title: 'Focus mode alerts',
                subtitle: 'Notify when focus session ends',
                value: prefs.focusMode,
                onChanged: notifier.setFocusMode,
              ),
              SettingsToggleTile(
                icon: Icons.celebration_outlined,
                title: 'Streak milestones',
                subtitle: 'Celebrate consistency wins',
                value: prefs.streakMilestones,
                onChanged: notifier.setStreakMilestones,
                showDivider: false,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdhanToneTile extends StatefulWidget {
  const _AdhanToneTile({
    required this.selected,
    required this.enabled,
    required this.onSelect,
  });

  final AdhanTone selected;
  final bool enabled;
  final Future<void> Function(AdhanTone tone) onSelect;

  @override
  State<_AdhanToneTile> createState() => _AdhanToneTileState();
}

class _AdhanToneTileState extends State<_AdhanToneTile> {
  final _player = AdhanPlayerService.instance;
  StreamSubscription<bool>? _playingSub;
  bool _isPlaying = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _isPlaying = _player.isPlaying;
    _playingSub = _player.playingStream.listen((playing) {
      if (mounted) setState(() => _isPlaying = playing);
    });
  }

  @override
  void dispose() {
    _playingSub?.cancel();
    super.dispose();
  }

  Future<void> _togglePreview() async {
    if (_isPlaying) {
      await _player.stop();
      return;
    }

    setState(() => _isLoading = true);
    final result = await _player.preview(widget.selected);
    if (!mounted) return;
    setState(() => _isLoading = false);

    switch (result) {
      case AdhanPreviewResult.played:
        AppSnackBar.show(
          context,
          message: 'Playing ${widget.selected.label}…',
          type: AppSnackBarType.success,
        );
      case AdhanPreviewResult.silent:
        AppSnackBar.show(
          context,
          message: 'Silent mode — no sound at prayer time',
          type: AppSnackBarType.info,
        );
      case AdhanPreviewResult.unsupportedPlatform:
        AppSnackBar.show(
          context,
          message: 'Preview works on the Android/iOS app, not in the browser.',
          type: AppSnackBarType.info,
        );
      case AdhanPreviewResult.missingAsset:
      case AdhanPreviewResult.failed:
        AppSnackBar.show(
          context,
          message:
              'Could not play azan.mp3. Check assets/audio/azan.mp3 exists, then: dart run tool/sync_adhan_android.dart',
          type: AppSnackBarType.error,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final showPreview = widget.enabled && widget.selected.canPreview;

    return Column(
      children: [
        const ListTile(
          leading: Icon(Icons.graphic_eq),
          title: Text('Adhan tone'),
          subtitle: Text('Same sound for preview and prayer notifications'),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Wrap(
            spacing: AppSpacing.sm,
            children: AdhanTone.values.map((tone) {
              final isSel = tone == widget.selected;
              return FilterChip(
                label: Text(tone.label),
                selected: isSel,
                onSelected: widget.enabled
                    ? (_) async {
                        await widget.onSelect(tone);
                        if (_isPlaying) await _player.stop();
                        if (context.mounted) {
                          AppSnackBar.show(
                            context,
                            message: 'Adhan tone: ${tone.label}',
                            type: AppSnackBarType.success,
                          );
                        }
                      }
                    : null,
              );
            }).toList(),
          ),
        ),
        if (showPreview)
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.md,
              right: AppSpacing.md,
              bottom: AppSpacing.md,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.tonalIcon(
                onPressed: _isLoading ? null : _togglePreview,
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(_isPlaying ? Icons.stop_circle_outlined : Icons.play_circle_outline),
                label: Text(_isPlaying ? 'Stop preview' : 'Preview adhan'),
              ),
            ),
          ),
        if (widget.enabled && widget.selected == AdhanTone.silent)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Text(
              'Silent: vibration only at prayer time.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

class _PreReminderTile extends StatelessWidget {
  const _PreReminderTile({
    required this.minutes,
    required this.enabled,
    required this.onChanged,
  });

  final int minutes;
  final bool enabled;
  final ValueChanged<int> onChanged;

  static const _options = [0, 5, 10, 15, 30];

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.schedule_outlined),
      title: const Text('Reminder before prayer'),
      subtitle: Text(
        minutes == 0
            ? 'Off'
            : '$minutes minutes before each salah',
      ),
      trailing: DropdownButton<int>(
        value: _options.contains(minutes) ? minutes : 10,
        onChanged: enabled
            ? (v) {
                if (v != null) onChanged(v);
              }
            : null,
        items: _options
            .map(
              (m) => DropdownMenuItem(
                value: m,
                child: Text(m == 0 ? 'Off' : '$m min'),
              ),
            )
            .toList(),
      ),
    );
  }
}

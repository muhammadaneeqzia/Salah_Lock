import 'package:flutter/material.dart';
import 'package:nimazapp/core/widgets/illustrations/illustration_placeholder.dart';

class PermissionStepData {
  const PermissionStepData({
    required this.title,
    required this.description,
    required this.privacyNote,
    required this.icon,
    required this.tone,
  });

  final String title;
  final String description;
  final String privacyNote;
  final IconData icon;
  final IllustrationTone tone;
}

const permissionSteps = [
  PermissionStepData(
    title: 'Prayer reminders',
    description:
        'SalahLock sends gentle notifications when prayer begins so you can pause distractions mindfully.',
    privacyNote:
        'We only use notifications for prayer alerts. No promotional spam — ever.',
    icon: Icons.notifications_outlined,
    tone: IllustrationTone.calm,
  ),
  PermissionStepData(
    title: 'Display over other apps',
    description:
        'This lets SalahLock show your calming lock screen when distracting apps are opened during salah.',
    privacyNote:
        'The overlay appears only during your prayer lock window. We never record your screen.',
    icon: Icons.layers_outlined,
    tone: IllustrationTone.focus,
  ),
  PermissionStepData(
    title: 'App usage access',
    description:
        'We detect when selected apps open so we can pause them during prayer — nothing more.',
    privacyNote:
        'Usage data stays on your device. We do not sell or share your activity.',
    icon: Icons.analytics_outlined,
    tone: IllustrationTone.trust,
  ),
  PermissionStepData(
    title: 'Accessibility service',
    description:
        'Required on some devices to reliably pause apps during lock. SalahLock uses the minimum access needed.',
    privacyNote:
        'You can revoke this anytime in system settings. SalahLock never reads personal messages.',
    icon: Icons.accessibility_new_outlined,
    tone: IllustrationTone.trust,
  ),
  PermissionStepData(
    title: 'Battery optimization',
    description:
        'Prayer locks work best when SalahLock can run reliably in the background.',
    privacyNote:
        'This only keeps prayer scheduling accurate — not continuous tracking.',
    icon: Icons.battery_charging_full_outlined,
    tone: IllustrationTone.calm,
  ),
];

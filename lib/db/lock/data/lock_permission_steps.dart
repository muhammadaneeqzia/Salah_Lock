import 'package:flutter/material.dart';

enum LockPermissionKind { usage, overlay, accessibility }

class LockPermissionStepData {
  const LockPermissionStepData({
    required this.kind,
    required this.title,
    required this.askTitle,
    required this.askMessage,
    required this.description,
    required this.instructions,
    required this.privacyNote,
    required this.icon,
  });

  final LockPermissionKind kind;
  final String title;
  final String askTitle;
  final String askMessage;
  final String description;
  final List<String> instructions;
  final String privacyNote;
  final IconData icon;

  String get permissionKey {
    switch (kind) {
      case LockPermissionKind.usage:
        return 'usage';
      case LockPermissionKind.overlay:
        return 'overlay';
      case LockPermissionKind.accessibility:
        return 'accessibility';
    }
  }
}

const lockPermissionSteps = [
  LockPermissionStepData(
    kind: LockPermissionKind.usage,
    title: 'Step 1: App usage access',
    askTitle: 'Detect when WhatsApp opens?',
    askMessage:
        'SalahLock needs Usage access to know when a blocked app (like WhatsApp) is on screen during prayer time. We only check the app name — not your messages.',
    description:
        'Without this, SalahLock cannot tell that you opened WhatsApp during salah.',
    instructions: [
      'Tap "Open settings" below',
      'Find SalahLock in the list',
      'Turn ON "Permit usage access" or "Allow"',
      'Press Back to return to SalahLock',
    ],
    privacyNote: 'Usage data stays on your phone. SalahLock does not upload your app activity.',
    icon: Icons.analytics_outlined,
  ),
  LockPermissionStepData(
    kind: LockPermissionKind.overlay,
    title: 'Step 2: Display over other apps',
    askTitle: 'Show prayer message on WhatsApp?',
    askMessage:
        'SalahLock needs permission to draw over other apps so you see "Prayer time" instead of using WhatsApp until you verify salah.',
    description:
        'This is the full-screen message that appears when you try to open a locked app.',
    instructions: [
      'Tap "Open settings" below',
      'Find SalahLock',
      'Turn ON "Allow display over other apps"',
      'Press Back to return to SalahLock',
    ],
    privacyNote: 'The overlay only appears during your prayer lock window — never otherwise.',
    icon: Icons.layers_outlined,
  ),
  LockPermissionStepData(
    kind: LockPermissionKind.accessibility,
    title: 'Step 3: SalahLock accessibility',
    askTitle: 'Pause WhatsApp instantly during prayer?',
    askMessage:
        'On most phones (including Infinix), Accessibility is required to close WhatsApp the moment you open it. SalahLock only uses this to send you home and show the lock screen — not to read chats.',
    description:
        'This is the most important step for real blocking on your device.',
    instructions: [
      'Tap "Open settings" below',
      'Open "Installed apps" or "Downloaded services"',
      'Tap SalahLock',
      'Turn the switch ON and confirm',
      'Press Back to return to SalahLock',
    ],
    privacyNote: 'You can turn this off anytime in system settings. We never read messages or passwords.',
    icon: Icons.accessibility_new_outlined,
  ),
];

int firstIncompleteLockStepIndex(Map<String, bool> perms) {
  for (var i = 0; i < lockPermissionSteps.length; i++) {
    if (perms[lockPermissionSteps[i].permissionKey] != true) return i;
  }
  return lockPermissionSteps.length;
}

bool lockPermissionsComplete(Map<String, bool> perms) =>
    firstIncompleteLockStepIndex(perms) >= lockPermissionSteps.length;

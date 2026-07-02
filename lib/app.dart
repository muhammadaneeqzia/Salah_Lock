import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/core/navigation/app_router.dart';
import 'package:nimazapp/core/services/theme_mode_provider.dart';
import 'package:nimazapp/db/notifications/providers/prayer_notifications_provider.dart';
import 'package:nimazapp/db/settings/providers/settings_providers.dart';
import 'package:nimazapp/core/theme/app_theme.dart';
import 'package:nimazapp/core/theme/app_theme_extension.dart';

class SalahLockApp extends ConsumerWidget {
  const SalahLockApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(routerProvider);
    ref.watch(prayerNotificationsSyncProvider);
    ref.watch(settingsSyncProvider);

    return MaterialApp.router(
      title: 'SalahLock',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) {
        final sl = Theme.of(context).extension<SalahLockThemeExtension>();
        final iconAccent = sl?.iconAccent ??
            (Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF7EC8D8)
                : const Color(0xFF006075));
        return IconTheme(
          data: IconThemeData(color: iconAccent, size: 24),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}

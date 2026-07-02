import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:installed_apps/app_info.dart';
import 'package:installed_apps/installed_apps.dart';

class DeviceAppInfo {
  const DeviceAppInfo({
    required this.name,
    required this.packageName,
    this.icon,
  });

  final String name;
  final String packageName;
  final Uint8List? icon;
}

class AppLockPlatform {
  AppLockPlatform._();
  static final AppLockPlatform instance = AppLockPlatform._();

  static const _channel = MethodChannel('com.nimazapp/salah_lock');

  Future<bool> isSupported() async {
    if (kIsWeb) return false;
    try {
      final r = await _channel.invokeMethod<bool>('isSupported');
      return r ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> setLockActive({
    required bool active,
    required List<String> blockedPackages,
    required String message,
    String title = 'Prayer time',
  }) async {
    if (kIsWeb) return;
    await _channel.invokeMethod<void>('setLockActive', {
      'active': active,
      'packages': blockedPackages,
      'message': message,
      'title': title,
    });
  }

  Future<List<DeviceAppInfo>> getInstalledApps() async {
    if (kIsWeb) return _webFallbackApps();
    try {
      final list = await _channel.invokeMethod<List<dynamic>>('getInstalledApps');
      if (list == null) return [];
      return list.map((e) {
        final m = Map<String, dynamic>.from(e as Map);
        return DeviceAppInfo(
          name: m['name'] as String? ?? '',
          packageName: m['packageName'] as String? ?? '',
        );
      }).where((a) => a.packageName.isNotEmpty).toList();
    } catch (_) {
      return await _installedAppsFallback();
    }
  }

  Future<Map<String, bool>> getLockPermissions() async {
    if (kIsWeb) {
      return {'usage': false, 'overlay': false, 'accessibility': false};
    }
    final map = await _channel.invokeMethod<Map<dynamic, dynamic>>(
      'getLockPermissions',
    );
    return _parsePermMap(map);
  }

  Future<void> openLockPermission(String type) async {
    if (kIsWeb) return;
    await _channel.invokeMethod<void>('openLockPermission', {'type': type});
  }

  Future<Map<String, bool>> requestLockPermissions() async {
    if (kIsWeb) {
      return {'usage': false, 'overlay': false, 'accessibility': false};
    }
    final map = await _channel.invokeMethod<Map<dynamic, dynamic>>(
      'requestLockPermissions',
    );
    return _parsePermMap(map);
  }

  Map<String, bool> _parsePermMap(Map<dynamic, dynamic>? map) {
    return map?.map((k, v) => MapEntry(k.toString(), v == true)) ??
        {'usage': false, 'overlay': false, 'accessibility': false};
  }

  Future<List<DeviceAppInfo>> _installedAppsFallback() async {
    try {
      final apps = await InstalledApps.getInstalledApps(
        excludeSystemApps: true,
        withIcon: false,
      );
      return apps
          .whereType<AppInfo>()
          .where((a) => a.packageName.isNotEmpty)
          .map(
            (a) => DeviceAppInfo(
              name: a.name,
              packageName: a.packageName,
            ),
          )
          .toList();
    } catch (_) {
      return _webFallbackApps();
    }
  }

  List<DeviceAppInfo> _webFallbackApps() => const [
        DeviceAppInfo(name: 'Instagram', packageName: 'com.instagram.android'),
        DeviceAppInfo(name: 'TikTok', packageName: 'com.zhiliaoapp.musically'),
        DeviceAppInfo(name: 'YouTube', packageName: 'com.google.android.youtube'),
        DeviceAppInfo(name: 'Facebook', packageName: 'com.facebook.katana'),
        DeviceAppInfo(name: 'Snapchat', packageName: 'com.snapchat.android'),
        DeviceAppInfo(name: 'Twitter / X', packageName: 'com.twitter.android'),
      ];
}

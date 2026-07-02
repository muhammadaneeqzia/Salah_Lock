import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:nimazapp/db/lock/data/lock_permission_steps.dart';
import 'package:nimazapp/db/lock/services/app_lock_platform.dart';

class LockPermissionsService {
  const LockPermissionsService();

  Future<void> requestAll() async {
    if (kIsWeb) return;

    await [
      Permission.notification,
      Permission.camera,
      Permission.location,
    ].request();

    await AppLockPlatform.instance.requestLockPermissions();
  }

  Future<Map<String, bool>> checkLockPermissions() async {
    return AppLockPlatform.instance.getLockPermissions();
  }

  bool permissionsReady(Map<String, bool> p) => lockPermissionsComplete(p);

  Future<void> openPermissionStep(LockPermissionKind kind) async {
    if (kIsWeb) return;
    await AppLockPlatform.instance.openLockPermission(kind.name);
  }

  bool isStepGranted(Map<String, bool> perms, LockPermissionKind kind) {
    final key = lockPermissionSteps
        .firstWhere((s) => s.kind == kind)
        .permissionKey;
    return perms[key] == true;
  }

  Future<bool> get notificationsGranted async {
    if (kIsWeb) return true;
    return Permission.notification.isGranted;
  }

  Future<bool> get cameraGranted async {
    if (kIsWeb) return true;
    return Permission.camera.isGranted;
  }
}

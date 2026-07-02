package com.aneeq.salahlock

import android.accessibilityservice.AccessibilityServiceInfo
import android.view.accessibility.AccessibilityManager
import android.app.AppOpsManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class PrayerLockPlugin(
    private val context: Context,
) : MethodChannel.MethodCallHandler {

    companion object {
        private const val CHANNEL = "com.nimazapp/salah_lock"

        fun register(flutterEngine: FlutterEngine, context: Context) {
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
                .setMethodCallHandler(PrayerLockPlugin(context))
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isSupported" -> result.success(true)
            "setLockActive" -> {
                val active = call.argument<Boolean>("active") ?: false
                val packages =
                    call.argument<List<String>>("packages")?.toSet() ?: emptySet()
                val message = call.argument<String>("message") ?: ""
                val title = call.argument<String>("title") ?: "Prayer time"
                SalahLockState.isLockActive = active
                SalahLockState.blockedPackages = packages
                SalahLockState.lockTitle = title
                SalahLockState.lockMessage = message

                if (!active) {
                    LockBlockCoordinator.reset()
                }

                val intent = Intent(context, LockMonitorService::class.java)
                if (active && packages.isNotEmpty()) {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        context.startForegroundService(intent)
                    } else {
                        context.startService(intent)
                    }
                } else {
                    context.stopService(intent)
                    LockBlockCoordinator.reset()
                }
                result.success(null)
            }
            "getInstalledApps" -> {
                val pm = context.packageManager
                val apps = pm.getInstalledApplications(PackageManager.GET_META_DATA)
                    .filter { (it.flags and ApplicationInfo.FLAG_SYSTEM) == 0 }
                    .filter { it.packageName != context.packageName }
                    .sortedBy { pm.getApplicationLabel(it).toString().lowercase() }
                    .map { info ->
                        mapOf(
                            "name" to pm.getApplicationLabel(info).toString(),
                            "packageName" to info.packageName,
                        )
                    }
                result.success(apps)
            }
            "getLockPermissions" -> {
                result.success(
                    mapOf(
                        "usage" to hasUsageAccess(),
                        "overlay" to Settings.canDrawOverlays(context),
                        "accessibility" to isAccessibilityEnabled(),
                    ),
                )
            }
            "requestLockPermissions" -> {
                openAllPermissionSettings()
                result.success(currentPermissionsMap())
            }
            "openLockPermission" -> {
                when (call.argument<String>("type")) {
                    "usage" -> {
                        openUsageSettings()
                        result.success(null)
                    }
                    "overlay" -> {
                        openOverlaySettings()
                        result.success(null)
                    }
                    "accessibility" -> {
                        openAccessibilitySettings()
                        result.success(null)
                    }
                    else -> result.error("INVALID", "Unknown permission type", null)
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun hasUsageAccess(): Boolean {
        val appOps = context.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = appOps.checkOpNoThrow(
            AppOpsManager.OPSTR_GET_USAGE_STATS,
            android.os.Process.myUid(),
            context.packageName,
        )
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun isAccessibilityEnabled(): Boolean {
        val am = context.getSystemService(Context.ACCESSIBILITY_SERVICE) as AccessibilityManager
        val enabled = am.getEnabledAccessibilityServiceList(
            AccessibilityServiceInfo.FEEDBACK_ALL_MASK,
        )
        val expected = ComponentName(context, SalahLockAccessibilityService::class.java)
        return enabled.any {
            val cn = ComponentName(
                it.resolveInfo.serviceInfo.packageName,
                it.resolveInfo.serviceInfo.name,
            )
            cn == expected
        }
    }

    private fun currentPermissionsMap(): Map<String, Boolean> = mapOf(
        "usage" to hasUsageAccess(),
        "overlay" to Settings.canDrawOverlays(context),
        "accessibility" to isAccessibilityEnabled(),
    )

    private fun openUsageSettings() {
        context.startActivity(
            Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK,
            ),
        )
    }

    private fun openOverlaySettings() {
        context.startActivity(
            Intent(
                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                Uri.parse("package:${context.packageName}"),
            ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        )
    }

    private fun openAccessibilitySettings() {
        context.startActivity(
            Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS).addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK,
            ),
        )
    }

    private fun openAllPermissionSettings() {
        if (!hasUsageAccess()) openUsageSettings()
        else if (!Settings.canDrawOverlays(context)) openOverlaySettings()
        else if (!isAccessibilityEnabled()) openAccessibilitySettings()
    }
}

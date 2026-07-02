package com.aneeq.salahlock

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper

class LockMonitorService : Service() {

    private val handler = Handler(Looper.getMainLooper())
    private var lastSeenPkg: String? = null

    private val tick = object : Runnable {
        override fun run() {
            if (SalahLockState.isLockActive) {
                checkForegroundApp()
                handler.postDelayed(this, 600)
            } else {
                LockBlockCoordinator.reset()
                handler.postDelayed(this, 2000)
            }
        }
    }

    override fun onCreate() {
        super.onCreate()
        startForeground(77, buildNotification())
        handler.post(tick)
    }

    override fun onDestroy() {
        handler.removeCallbacks(tick)
        LockBlockCoordinator.reset()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun checkForegroundApp() {
        if (!SalahLockState.isLockActive || SalahLockState.blockedPackages.isEmpty()) {
            LockBlockCoordinator.reset()
            lastSeenPkg = null
            return
        }

        val pkg = ForegroundAppDetector.getForegroundPackage(this)
        if (pkg == null) {
            // Unknown foreground — keep overlay if we were blocking an app.
            LockBlockCoordinator.ensureOverlayVisible(this)
            return
        }

        if (pkg == packageName) {
            lastSeenPkg = null
            LockBlockCoordinator.onAllowedForeground(this)
            return
        }

        if (SalahLockState.blockedPackages.contains(pkg)) {
            lastSeenPkg = pkg
            LockBlockCoordinator.onBlockedAppDetected(this, pkg)
            LockBlockCoordinator.ensureOverlayVisible(this)
        } else {
            if (lastSeenPkg != null) {
                LockBlockCoordinator.onAllowedForeground(this)
            }
            lastSeenPkg = null
        }
    }

    private fun buildNotification(): Notification {
        val channelId = "salah_lock_monitor"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                channelId,
                "SalahLock prayer lock",
                NotificationManager.IMPORTANCE_LOW,
            )
            (getSystemService(NOTIFICATION_SERVICE) as NotificationManager)
                .createNotificationChannel(channel)
        }
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, channelId)
                .setContentTitle("SalahLock")
                .setContentText("Prayer lock active — blocked apps show lock screen")
                .setSmallIcon(android.R.drawable.ic_lock_lock)
                .setOngoing(true)
                .build()
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
                .setContentTitle("SalahLock")
                .setContentText("Prayer lock active")
                .setSmallIcon(android.R.drawable.ic_lock_lock)
                .build()
        }
    }
}

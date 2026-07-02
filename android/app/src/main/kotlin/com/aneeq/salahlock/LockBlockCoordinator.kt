package com.aneeq.salahlock

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.provider.Settings

/**
 * Shows the prayer lock overlay immediately when a blocked app opens.
 * Does not force-close the app — the full-screen overlay blocks use and shows the message.
 */
object LockBlockCoordinator {

    /** Wait before hiding overlay after user leaves a blocked app (avoids flicker). */
    private const val HIDE_DELAY_MS = 2_000L

    private val handler = Handler(Looper.getMainLooper())

    private var activeBlockedPkg: String? = null
    private var hideRunnable: Runnable? = null

    fun onBlockedAppDetected(context: Context, pkg: String) {
        if (!SalahLockState.isLockActive || !SalahLockState.blockedPackages.contains(pkg)) {
            return
        }

        cancelHide()
        activeBlockedPkg = pkg
        showLockScreen(context, pkg)
    }

    /** Keep overlay visible while a blocked app stays in foreground. */
    fun ensureOverlayVisible(context: Context) {
        val pkg = activeBlockedPkg ?: return
        if (!SalahLockState.isLockActive || !SalahLockState.blockedPackages.contains(pkg)) {
            return
        }
        showLockScreen(context, pkg)
    }

    fun onAllowedForeground(context: Context) {
        if (activeBlockedPkg == null) return
        scheduleHide(context)
    }

    fun reset() {
        cancelHide()
        activeBlockedPkg = null
        LockOverlayController.hide()
    }

    private fun showLockScreen(context: Context, pkg: String) {
        val appContext = context.applicationContext
        if (Settings.canDrawOverlays(appContext)) {
            LockOverlayController.show(appContext, pkg)
        } else {
            LockOverlayController.showActivityFallback(appContext)
        }
    }

    private fun scheduleHide(context: Context) {
        cancelHide()
        val appContext = context.applicationContext
        hideRunnable = Runnable {
            val fg = ForegroundAppDetector.getForegroundPackage(appContext)
            if (fg != null && SalahLockState.blockedPackages.contains(fg)) {
                activeBlockedPkg = fg
                showLockScreen(appContext, fg)
                return@Runnable
            }
            activeBlockedPkg = null
            LockOverlayController.hide()
        }
        handler.postDelayed(hideRunnable!!, HIDE_DELAY_MS)
    }

    private fun cancelHide() {
        hideRunnable?.let { handler.removeCallbacks(it) }
        hideRunnable = null
    }
}

package com.aneeq.salahlock

import android.accessibilityservice.AccessibilityService
import android.view.accessibility.AccessibilityEvent

/**
 * Detects when user opens a blocked app, waits briefly, then shows lock overlay.
 */
class SalahLockAccessibilityService : AccessibilityService() {

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (!SalahLockState.isLockActive || SalahLockState.blockedPackages.isEmpty()) return
        if (event == null) return

        if (event.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
            return
        }

        val pkg = event.packageName?.toString() ?: return
        if (pkg.isEmpty() || pkg == packageName) return

        if (SalahLockState.blockedPackages.contains(pkg)) {
            LockBlockCoordinator.onBlockedAppDetected(applicationContext, pkg)
        }
    }

    override fun onInterrupt() {}
}

package com.aneeq.salahlock

import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView

/**
 * Full-screen overlay above blocked apps — shows prayer message until user opens SalahLock.
 */
object LockOverlayController {
    private var overlayView: View? = null
    private var windowManager: WindowManager? = null
    private var titleView: TextView? = null
    private var appView: TextView? = null
    private var bodyView: TextView? = null

    private val handler = Handler(Looper.getMainLooper())

    fun show(context: Context, blockedPackage: String? = null) {
        if (!android.provider.Settings.canDrawOverlays(context)) {
            showActivityFallback(context)
            return
        }
        handler.post {
            val appContext = context.applicationContext
            updateContent(appContext, blockedPackage)
            if (overlayView != null) return@post
            windowManager =
                appContext.getSystemService(Context.WINDOW_SERVICE) as WindowManager

            val layout = LinearLayout(appContext).apply {
                orientation = LinearLayout.VERTICAL
                setBackgroundColor(Color.parseColor("#F0000000"))
                gravity = Gravity.CENTER
                setPadding(56, 56, 56, 56)
            }

            titleView = TextView(appContext).apply {
                textSize = 26f
                setTextColor(Color.WHITE)
                gravity = Gravity.CENTER
            }

            appView = TextView(appContext).apply {
                textSize = 15f
                setTextColor(Color.parseColor("#80DEEA"))
                gravity = Gravity.CENTER
                setPadding(0, 12, 0, 0)
            }

            bodyView = TextView(appContext).apply {
                textSize = 17f
                setTextColor(Color.parseColor("#B8E6EE"))
                gravity = Gravity.CENTER
                setPadding(0, 28, 0, 40)
            }

            val button = Button(appContext).apply {
                text = "Open SalahLock"
                setOnClickListener {
                    val launch =
                        appContext.packageManager.getLaunchIntentForPackage(appContext.packageName)
                    if (launch != null) {
                        launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
                        appContext.startActivity(launch)
                    }
                }
            }

            layout.addView(titleView)
            layout.addView(appView)
            layout.addView(bodyView)
            layout.addView(button)

            val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            } else {
                @Suppress("DEPRECATION")
                WindowManager.LayoutParams.TYPE_PHONE
            }

            val params = WindowManager.LayoutParams(
                WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.MATCH_PARENT,
                type,
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                    WindowManager.LayoutParams.FLAG_FULLSCREEN or
                    WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON or
                    WindowManager.LayoutParams.FLAG_DIM_BEHIND,
                PixelFormat.TRANSLUCENT,
            )
            params.dimAmount = 0.85f

            overlayView = layout
            windowManager?.addView(layout, params)
            updateContent(appContext, blockedPackage)
        }
    }

    private fun updateContent(appContext: Context, blockedPackage: String?) {
        titleView?.text = SalahLockState.lockTitle.ifBlank { "Prayer time" }
        bodyView?.text = SalahLockState.lockMessage.ifBlank {
            "Open SalahLock and verify your salah to unlock this app."
        }
        val appLabel = blockedPackage?.let { resolveAppLabel(appContext, it) }
        if (!appLabel.isNullOrBlank()) {
            appView?.text = "$appLabel is locked"
            appView?.visibility = View.VISIBLE
        } else {
            appView?.visibility = View.GONE
        }
    }

    private fun resolveAppLabel(context: Context, pkg: String): String? {
        return try {
            val pm = context.packageManager
            pm.getApplicationLabel(pm.getApplicationInfo(pkg, 0)).toString()
        } catch (_: Exception) {
            null
        }
    }

    fun hide() {
        handler.post {
            val wm = windowManager
            val view = overlayView
            if (wm != null && view != null) {
                try {
                    wm.removeView(view)
                } catch (_: Exception) {
                }
            }
            overlayView = null
            titleView = null
            appView = null
            bodyView = null
        }
    }

    fun showActivityFallback(context: Context) {
        val intent = Intent(context, LockOverlayActivity::class.java).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            putExtra("title", SalahLockState.lockTitle)
            putExtra("message", SalahLockState.lockMessage)
        }
        context.startActivity(intent)
    }
}

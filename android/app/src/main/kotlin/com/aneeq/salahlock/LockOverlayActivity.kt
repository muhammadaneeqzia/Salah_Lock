package com.aneeq.salahlock

import android.content.Intent
import android.os.Bundle
import android.view.KeyEvent
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import android.app.Activity

/** Fallback lock screen when "Display over other apps" is not granted. */
class LockOverlayActivity : Activity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val title = intent.getStringExtra("title")
            ?: SalahLockState.lockTitle
        val message = intent.getStringExtra("message")
            ?: SalahLockState.lockMessage

        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(0xFF0D3B45.toInt())
            setPadding(48, 120, 48, 48)
        }

        val titleView = TextView(this).apply {
            text = title.ifBlank { "Prayer time" }
            textSize = 28f
            setTextColor(0xFFFFFFFF.toInt())
        }

        val body = TextView(this).apply {
            text = message
            textSize = 17f
            setTextColor(0xFFB8E6EE.toInt())
            setPadding(0, 24, 0, 32)
        }

        val openApp = Button(this).apply {
            text = "Open SalahLock"
            setOnClickListener {
                val launch = packageManager.getLaunchIntentForPackage(packageName)
                if (launch != null) {
                    launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
                    startActivity(launch)
                }
                finish()
            }
        }

        layout.addView(titleView)
        layout.addView(body)
        layout.addView(openApp)
        setContentView(layout)
    }

    override fun onResume() {
        super.onResume()
        if (SalahLockState.isLockActive) {
            if (android.provider.Settings.canDrawOverlays(this)) {
                LockOverlayController.show(this, null)
            }
        } else {
            finish()
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {
        sendHome()
    }

    override fun onKeyDown(keyCode: Int, event: KeyEvent?): Boolean {
        if (keyCode == KeyEvent.KEYCODE_BACK) {
            sendHome()
            return true
        }
        return super.onKeyDown(keyCode, event)
    }

    private fun sendHome() {
        val home = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_HOME)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
        startActivity(home)
    }
}

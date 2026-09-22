package com.littlespark.kids.alphabet.learning.game

import android.app.ActivityManager
import android.content.Context
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.littlespark.kids/app_pinning"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startPinning" -> {
                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                            startLockTask()
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    } catch (e: Exception) {
                        result.error("PIN_FAILED", e.message, null)
                    }
                }
                "stopPinning" -> {
                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                            stopLockTask()
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    } catch (e: Exception) {
                        result.error("UNPIN_FAILED", e.message, null)
                    }
                }
                "isPinningActive" -> {
                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            val activityManager = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                            val isInLockTaskMode = activityManager.lockTaskModeState != ActivityManager.LOCK_TASK_MODE_NONE
                            result.success(isInLockTaskMode)
                        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                            val activityManager = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                            @Suppress("DEPRECATION")
                            result.success(activityManager.isInLockTaskMode)
                        } else {
                            result.success(false)
                        }
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}

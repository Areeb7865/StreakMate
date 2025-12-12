package com.syed.streakmate

import android.content.Context
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import java.io.File

class NativeBridge(private val context: Context) : MethodCallHandler {
    companion object {
        const val CHANNEL = "com.syed.streakmate/native"
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "startForegroundTimer" -> {
                val subjectId = call.argument<String>("subjectId")
                startForegroundTimer(subjectId)
                result.success(null)
            }
            "stopForegroundTimer" -> {
                stopForegroundTimer()
                result.success(null)
            }
            "getUsageSummary" -> {
                val startMillis = call.argument<Long>("startMillis") ?: 0L
                val endMillis = call.argument<Long>("endMillis") ?: 0L
                val json = getUsageSummary(startMillis, endMillis)
                result.success(json)
            }
            "updateWidgetJson" -> {
                val json = call.argument<String>("json") ?: "{}"
                val success = updateWidgetJson(json)
                result.success(success)
            }
            else -> {
                result.notImplemented()
            }
        }
    }

    private fun startForegroundTimer(subjectId: String?) {
        // TODO: Implement actual Foreground Service start
        // This is a stub for now.
        println("NativeBridge: Starting foreground timer for subject $subjectId")
    }

    private fun stopForegroundTimer() {
        // TODO: Implement actual Foreground Service stop
        println("NativeBridge: Stopping foreground timer")
    }

    private fun getUsageSummary(startMillis: Long, endMillis: Long): String {
        // TODO: Implement actual usage stats query using UsageStatsManager
        // Returning mock JSON for now
        return """
            {
                "mockData": true,
                "range": {
                    "start": $startMillis,
                    "end": $endMillis
                },
                "usage": [
                    {"pkg": "com.instagram.android", "time": 1200},
                    {"pkg": "com.whatsapp", "time": 600}
                ]
            }
        """.trimIndent()
    }

    private fun updateWidgetJson(json: String): Boolean {
        try {
            val file = File(context.filesDir, "widget_data.json")
            file.writeText(json)
            println("NativeBridge: Widget JSON updated at ${file.absolutePath}")
            return true
        } catch (e: Exception) {
            e.printStackTrace()
            return false
        }
    }
}

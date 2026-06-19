package com.umbrella.umbrella_reminder

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import android.location.Geocoder
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity : FlutterActivity() {
    private val LOCATION_CHANNEL = "umbrella/location"
    private val WIDGET_CHANNEL = "umbrella/widget"

    companion object {
        const val PREFS_NAME = "HomeWidgetPreferences"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // ── 定位频道 ──
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LOCATION_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "reverseGeocode") {
                    val lat = call.argument<Double>("lat") ?: 0.0
                    val lon = call.argument<Double>("lon") ?: 0.0
                    val coordFallback = "%.2f, %.2f".format(lat, lon)
                    try {
                        val geocoder = Geocoder(this, Locale.CHINA)
                        val addresses = geocoder.getFromLocation(lat, lon, 1)
                        if (!addresses.isNullOrEmpty()) {
                            val addr = addresses[0]
                            val city = addr.locality ?: addr.subAdminArea ?: addr.adminArea ?: coordFallback
                            result.success(city)
                        } else {
                            result.success(coordFallback)
                        }
                    } catch (e: Exception) {
                        result.success(coordFallback)
                    }
                } else {
                    result.notImplemented()
                }
            }

        // ── Widget 频道 ──
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WIDGET_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "saveWidgetData" -> {
                        val key = call.argument<String>("key") ?: ""
                        val value = call.argument<String>("value") ?: ""
                        getSharedPreferences(PREFS_NAME, MODE_PRIVATE)
                            .edit()
                            .putString(key, value)
                            .apply()
                        result.success(true)
                    }
                    "updateWidget" -> {
                        val intent = Intent(this, UmbrellaWidgetProvider::class.java).apply {
                            action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                        }
                        val ids = AppWidgetManager.getInstance(this)
                            .getAppWidgetIds(ComponentName(this, UmbrellaWidgetProvider::class.java))
                        intent.putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
                        sendBroadcast(intent)
                        result.success(true)
                    }
                    "requestPinWidget" -> {
                        try {
                            val appWidgetManager = AppWidgetManager.getInstance(this)
                            if (appWidgetManager.isRequestPinAppWidgetSupported) {
                                appWidgetManager.requestPinAppWidget(
                                    ComponentName(this, UmbrellaWidgetProvider::class.java),
                                    null,
                                    null
                                )
                                result.success("pinned")
                            } else {
                                result.success("not_supported")
                            }
                        } catch (e: Exception) {
                            result.success("error")
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}

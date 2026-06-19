package com.umbrella.umbrella_reminder

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.widget.RemoteViews
import org.json.JSONObject
import java.io.BufferedReader
import java.io.InputStreamReader
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.Executors

class UmbrellaWidgetProvider : AppWidgetProvider() {

    companion object {
        private const val PREFS_NAME = "HomeWidgetPreferences"
        private const val SIZE_SMALL_MAX_W = 180
        private const val SIZE_MEDIUM_MAX_W = 270
        private const val API_URL = "https://api.open-meteo.com/v1/forecast"
        private val executor = Executors.newSingleThreadExecutor()
        private val mainHandler = Handler(Looper.getMainLooper())
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle?
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        onUpdate(context, appWidgetManager, intArrayOf(appWidgetId))
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        Log.d("UmbrellaWidget", "onUpdate called, ids=${appWidgetIds.contentToString()}")
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        renderWidgets(context, appWidgetManager, appWidgetIds, prefs)

        // 后台尝试从 Open-Meteo 获取最新天气
        executor.execute { fetchWeatherAndUpdate(context, appWidgetManager, appWidgetIds, prefs) }
    }

    // ── 渲染 Widget（使用已有数据） ──
    private fun renderWidgets(
        context: Context, appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray, prefs: android.content.SharedPreferences
    ) {
        val city = prefs.getString("wx_city", null)
        val temp = prefs.getString("wx_temp", null)
        val tip = prefs.getString("wx_tip", null)
        val time = prefs.getString("wx_time", null)
        val stateName = prefs.getString("wx_state_name", null)
        val isRainy = prefs.getString("is_rainy", "false") == "true"

        for (id in appWidgetIds) {
            val minW = appWidgetManager.getAppWidgetOptions(id)
                .getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 250)
            val views = buildViews(context, city, temp, tip, time, stateName, isRainy, id, minW)
            appWidgetManager.updateAppWidget(id, views)
        }
    }

    // ── 后台 HTTP 获取天气 → 更新 SharedPreferences → 刷新 Widget ──
    private fun fetchWeatherAndUpdate(
        context: Context, appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray, prefs: android.content.SharedPreferences
    ) {
        val lat = prefs.getString("wx_lat", null)?.toDoubleOrNull()
        val lon = prefs.getString("wx_lon", null)?.toDoubleOrNull()
        if (lat == null || lon == null) {
            Log.d("UmbrellaWidget", "fetch skipped: no lat/lon in prefs")
            return
        }
        Log.d("UmbrellaWidget", "fetch start lat=$lat lon=$lon")

        val json = try {
            val url = URL("$API_URL?latitude=$lat&longitude=$lon" +
                    "&hourly=precipitation_probability,weather_code" +
                    "&current=temperature_2m,weather_code" +
                    "&timezone=auto&forecast_hours=12")
            val conn = url.openConnection() as HttpURLConnection
            conn.connectTimeout = 10000
            conn.readTimeout = 10000
            val reader = BufferedReader(InputStreamReader(conn.inputStream))
            val body = reader.readText()
            reader.close()
            conn.disconnect()
            Log.d("UmbrellaWidget", "fetch HTTP 200, body=${body.take(80)}...")
            JSONObject(body)
        } catch (e: Exception) {
            Log.e("UmbrellaWidget", "fetch HTTP failed: ${e.message}")
            null
        }

        if (json == null) return

        try {
            val current = json.getJSONObject("current")
            val temp = "${current.getDouble("temperature_2m").toInt()}°"
            val weatherCode = current.getInt("weather_code")

            val hourly = json.getJSONObject("hourly")
            val popArray = hourly.getJSONArray("precipitation_probability")

            var rainHour = -1
            for (i in 0 until popArray.length()) {
                if (popArray.getInt(i) >= 50) { rainHour = i; break }
            }

            val (stateName, isRainy) = classifyWeather(weatherCode, rainHour >= 0)
            val tip = if (isRainy) "今天记得带伞" else "今天无需带伞"
            val timeStr = when {
                rainHour < 0 -> "全天无降雨"
                rainHour == 0 -> "现在有雨"
                else -> "约${rainHour}小时后有雨"
            }

            Log.d("UmbrellaWidget", "fetch result: $stateName, isRainy=$isRainy, tip=$tip, time=$timeStr, temp=$temp")

            prefs.edit()
                .putString("wx_temp", temp)
                .putString("wx_state_name", stateName)
                .putString("wx_tip", tip)
                .putString("wx_time", timeStr)
                .putString("is_rainy", isRainy.toString())
                .apply()

            mainHandler.post {
                val city = prefs.getString("wx_city", null)
                for (id in appWidgetIds) {
                    val minW = appWidgetManager.getAppWidgetOptions(id)
                        .getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 250)
                    val views = buildViews(context, city, temp, tip, timeStr, stateName, isRainy, id, minW)
                    appWidgetManager.updateAppWidget(id, views)
                }
                Log.d("UmbrellaWidget", "widget views updated on main thread")
            }
        } catch (e: Exception) {
            Log.e("UmbrellaWidget", "fetch parse failed: ${e.message}")
        }
    }

    // ── WMO 天气代码 → 中文状态 ──
    private fun classifyWeather(code: Int, hasRain: Boolean): Pair<String, Boolean> {
        if (hasRain) {
            return when (code) {
                in 51..55 -> "小雨" to true
                in 61..65, in 80..82 -> "中雨" to true
                in 95..99 -> "大雨" to true
                else -> "小雨" to true
            }
        }
        return when (code) {
            0 -> "晴天" to false
            in 1..3 -> "多云" to false
            else -> "阴天" to false
        }
    }

    // ── 构建 RemoteViews ──
    private fun buildViews(
        context: Context,
        city: String?, temp: String?, tip: String?, time: String?,
        stateName: String?, isRainy: Boolean,
        widgetId: Int, minWidth: Int
    ): RemoteViews {
        val layoutRes = when {
            minWidth <= SIZE_SMALL_MAX_W -> R.layout.widget_umbrella_small
            minWidth <= SIZE_MEDIUM_MAX_W -> R.layout.widget_umbrella_medium
            else -> R.layout.widget_umbrella_large
        }
        val views = RemoteViews(context.packageName, layoutRes)

        val intensity = classifyIntensity(stateName)
        val (textPrimary, textSecondary, iconRes, bgRes, glowRes) = themeFor(isRainy, intensity)

        views.setInt(R.id.widget_container, "setBackgroundResource", bgRes)
        views.setImageViewResource(R.id.widget_icon, iconRes)

        val hasData = city != null && city != "--" && city.isNotEmpty()
        val tipText = if (hasData && tip != null) tip else "打开 App 完成初始化"
        views.setTextViewText(R.id.widget_tip, tipText)
        views.setTextColor(R.id.widget_tip, textPrimary)

        if (layoutRes == R.layout.widget_umbrella_small) {
            // header: city + temp
            val cityText = if (hasData && city != null) city else "--"
            val tempText = if (hasData && temp != null) temp else "--°"
            views.setTextViewText(R.id.widget_city, cityText)
            views.setTextColor(R.id.widget_city, textSecondary)
            views.setTextViewText(R.id.widget_temp, tempText)
            views.setTextColor(R.id.widget_temp, textSecondary)
            // time info
            val timeText = if (hasData && time != null) time else "打开 App"
            views.setTextViewText(R.id.widget_time, timeText)
            views.setTextColor(R.id.widget_time, textSecondary)
        } else {
            val infoText = if (hasData) {
                buildString {
                    if (city != null) append(city)
                    if (stateName != null) append(" · $stateName")
                    if (temp != null) append(" · $temp")
                    if (time != null && time != "全天") append(" · $time")
                }
            } else {
                "长按桌面添加小部件"
            }
            views.setTextViewText(R.id.widget_info, infoText)
            views.setTextColor(R.id.widget_info, textSecondary)
            if (layoutRes == R.layout.widget_umbrella_large) {
                views.setImageViewResource(R.id.widget_glow, glowRes)
            }
        }

        val intent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val pi = PendingIntent.getActivity(context, widgetId, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        views.setOnClickPendingIntent(R.id.widget_container, pi)
        return views
    }

    private fun classifyIntensity(state: String?) = when (state) {
        "晴天" -> "sunny"
        "多云", "阴天" -> "cloudy"
        "小雨" -> "lightRain"
        "中雨" -> "moderateRain"
        "大雨" -> "heavyRain"
        else -> "sunny"
    }

    private data class ThemeSet(
        val primary: Int, val secondary: Int,
        val icon: Int, val bg: Int, val glow: Int
    )

    private fun themeFor(isRainy: Boolean, intensity: String): ThemeSet {
        if (!isRainy) {
            return ThemeSet(
                Color.parseColor("#1A2A3A"), Color.parseColor("#6B8AAA"),
                R.drawable.ic_widget_sun, R.drawable.widget_bg_sunny,
                R.drawable.widget_glow_sunny
            )
        }
        return when (intensity) {
            "lightRain" -> ThemeSet(
                Color.WHITE, Color.parseColor("#8DB8D0"),
                R.drawable.ic_widget_umbrella, R.drawable.widget_bg_rainy,
                R.drawable.widget_glow_rainy
            )
            "heavyRain" -> ThemeSet(
                Color.WHITE, Color.parseColor("#B0C8E8"),
                R.drawable.ic_widget_umbrella, R.drawable.widget_bg_rainy_heavy,
                R.drawable.widget_glow_rainy
            )
            else -> ThemeSet(
                Color.WHITE, Color.parseColor("#7DA0CA"),
                R.drawable.ic_widget_umbrella, R.drawable.widget_bg_rainy,
                R.drawable.widget_glow_rainy
            )
        }
    }
}

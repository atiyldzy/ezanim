package com.ezanim.islami

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

open class EzanimMediumWidget : HomeWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.ezanim_medium_widget)
            try {
                val pendingIntent = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
                views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

                val city = widgetData.getString("widget_city", "İstanbul") ?: "İstanbul"
                val nextPrayer = widgetData.getString("widget_next_prayer", "İkindi") ?: "İkindi"
                val activePrayer = widgetData.getString("widget_active_prayer", "") ?: ""
                var nextPrayerTimeMillis = 0L
                try {
                    nextPrayerTimeMillis = widgetData.getLong("widget_next_prayer_millis", 0L)
                } catch (e: Exception) {
                    val str = widgetData.getString("widget_next_prayer_millis", "0") ?: "0"
                    nextPrayerTimeMillis = str.toLongOrNull() ?: 0L
                }
                val countdownStr = widgetData.getString("widget_countdown", "--:--") ?: "--:--"
                val imsak = widgetData.getString("widget_imsak", "05:30") ?: "05:30"
                val gunes = widgetData.getString("widget_gunes", "06:50") ?: "06:50"
                val ogle = widgetData.getString("widget_ogle", "13:15") ?: "13:15"
                val ikindi = widgetData.getString("widget_ikindi", "16:45") ?: "16:45"
                val aksam = widgetData.getString("widget_aksam", "19:50") ?: "19:50"
                val yatsi = widgetData.getString("widget_yatsi", "21:15") ?: "21:15"

                views.setTextViewText(R.id.widget_header, "🕌 Ezanim • $city")
                
                if (nextPrayerTimeMillis > 0L) {
                    views.setChronometer(R.id.widget_next_info, android.os.SystemClock.elapsedRealtime() + (nextPrayerTimeMillis - System.currentTimeMillis()), "Sıradaki: $nextPrayer (%s)", true)
                    if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.N) {
                        views.setChronometerCountDown(R.id.widget_next_info, true)
                    }
                } else {
                    views.setTextViewText(R.id.widget_next_info, "Sıradaki: $nextPrayer ($countdownStr)")
                }
                views.setTextViewText(R.id.widget_imsak, imsak)
                views.setTextViewText(R.id.widget_gunes, gunes)
                views.setTextViewText(R.id.widget_ogle, ogle)
                views.setTextViewText(R.id.widget_ikindi, ikindi)
                views.setTextViewText(R.id.widget_aksam, aksam)
                views.setTextViewText(R.id.widget_yatsi, yatsi)

                // Reset all column backgrounds
                views.setInt(R.id.widget_col_imsak, "setBackgroundResource", 0)
                views.setInt(R.id.widget_col_gunes, "setBackgroundResource", 0)
                views.setInt(R.id.widget_col_ogle, "setBackgroundResource", 0)
                views.setInt(R.id.widget_col_ikindi, "setBackgroundResource", 0)
                views.setInt(R.id.widget_col_aksam, "setBackgroundResource", 0)
                views.setInt(R.id.widget_col_yatsi, "setBackgroundResource", 0)

                // Determine next slot to highlight in green
                val target = nextPrayer

                when {
                    target.contains("imsak", true) || target.contains("sabah", true) -> views.setInt(R.id.widget_col_imsak, "setBackgroundResource", R.drawable.widget_time_active_bg)
                    target.contains("güneş", true) -> views.setInt(R.id.widget_col_gunes, "setBackgroundResource", R.drawable.widget_time_active_bg)
                    target.contains("öğle", true) -> views.setInt(R.id.widget_col_ogle, "setBackgroundResource", R.drawable.widget_time_active_bg)
                    target.contains("ikindi", true) -> views.setInt(R.id.widget_col_ikindi, "setBackgroundResource", R.drawable.widget_time_active_bg)
                    target.contains("akşam", true) -> views.setInt(R.id.widget_col_aksam, "setBackgroundResource", R.drawable.widget_time_active_bg)
                    target.contains("yatsı", true) -> views.setInt(R.id.widget_col_yatsi, "setBackgroundResource", R.drawable.widget_time_active_bg)
                }
            } catch (e: Exception) {
                views.setTextViewText(R.id.widget_header, "Hata: ${e.message}")
            }
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}

class EzanimAppWidget : EzanimMediumWidget()

class EzanimSmallWidget : HomeWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.ezanim_small_widget)
            try {
                val pendingIntent = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
                views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

                val city = widgetData.getString("widget_city", "İstanbul") ?: "İstanbul"
                val nextPrayer = widgetData.getString("widget_next_prayer", "İKİNDİ") ?: "İKİNDİ"
                var nextPrayerTimeMillis = 0L
                try {
                    nextPrayerTimeMillis = widgetData.getLong("widget_next_prayer_millis", 0L)
                } catch (e: Exception) {
                    val str = widgetData.getString("widget_next_prayer_millis", "0") ?: "0"
                    nextPrayerTimeMillis = str.toLongOrNull() ?: 0L
                }
                val countdownStr = widgetData.getString("widget_countdown", "--:--") ?: "--:--"
                val streak = widgetData.getString("widget_streak", "🔥 0 Günlük Seri") ?: "🔥 0 Günlük Seri"

                views.setTextViewText(R.id.widget_city, city)
                views.setTextViewText(R.id.widget_prayer_name, nextPrayer.uppercase())
                
                if (nextPrayerTimeMillis > 0L) {
                    views.setChronometer(R.id.widget_countdown, android.os.SystemClock.elapsedRealtime() + (nextPrayerTimeMillis - System.currentTimeMillis()), "%s", true)
                    if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.N) {
                        views.setChronometerCountDown(R.id.widget_countdown, true)
                    }
                } else {
                    views.setTextViewText(R.id.widget_countdown, countdownStr)
                }
                
                views.setTextViewText(R.id.widget_streak, streak)
            } catch (e: Exception) {
                views.setTextViewText(R.id.widget_city, "Hata")
                views.setTextViewText(R.id.widget_prayer_name, e.message ?: "Unknown error")
            }
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}

class EzanimLargeWidget : HomeWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.ezanim_large_widget)
            try {
                val pendingIntent = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
                views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)
                
                val imsakIntent = es.antonborri.home_widget.HomeWidgetBackgroundIntent.getBroadcast(context, android.net.Uri.parse("ezanim://prayer_done/imsak"))
                views.setOnClickPendingIntent(R.id.widget_btn_imsak, imsakIntent)
                
                val ogleIntent = es.antonborri.home_widget.HomeWidgetBackgroundIntent.getBroadcast(context, android.net.Uri.parse("ezanim://prayer_done/ogle"))
                views.setOnClickPendingIntent(R.id.widget_btn_ogle, ogleIntent)
                
                val ikindiIntent = es.antonborri.home_widget.HomeWidgetBackgroundIntent.getBroadcast(context, android.net.Uri.parse("ezanim://prayer_done/ikindi"))
                views.setOnClickPendingIntent(R.id.widget_btn_ikindi, ikindiIntent)
                
                val aksamIntent = es.antonborri.home_widget.HomeWidgetBackgroundIntent.getBroadcast(context, android.net.Uri.parse("ezanim://prayer_done/aksam"))
                views.setOnClickPendingIntent(R.id.widget_btn_aksam, aksamIntent)
                
                val yatsiIntent = es.antonborri.home_widget.HomeWidgetBackgroundIntent.getBroadcast(context, android.net.Uri.parse("ezanim://prayer_done/yatsi"))
                views.setOnClickPendingIntent(R.id.widget_btn_yatsi, yatsiIntent)

                val city = widgetData.getString("widget_city", "İstanbul") ?: "İstanbul"
                val streakCombined = widgetData.getString("widget_streak_combined", "🔥 0 Seri • 0/5 Kılındı") ?: "🔥 0 Seri • 0/5 Kılındı"
                val quote = widgetData.getString("widget_quote", "“Kalpler ancak Allah’ı anmakla huzur bulur.” (Ra’d 28)") ?: "“Kalpler ancak Allah’ı anmakla huzur bulur.” (Ra’d 28)"
                val imsakDone = widgetData.getString("widget_imsak_done", "false") == "true"
                val ogleDone = widgetData.getString("widget_ogle_done", "false") == "true"
                val ikindiDone = widgetData.getString("widget_ikindi_done", "false") == "true"
                val aksamDone = widgetData.getString("widget_aksam_done", "false") == "true"
                val yatsiDone = widgetData.getString("widget_yatsi_done", "false") == "true"

                val imsakTime = widgetData.getString("widget_imsak", "00:00") ?: "00:00"
                val ogleTime = widgetData.getString("widget_ogle", "00:00") ?: "00:00"
                val ikindiTime = widgetData.getString("widget_ikindi", "00:00") ?: "00:00"
                val aksamTime = widgetData.getString("widget_aksam", "00:00") ?: "00:00"
                val yatsiTime = widgetData.getString("widget_yatsi", "00:00") ?: "00:00"

                views.setTextViewText(R.id.widget_header, "🕌 Ezanim • $city")
                views.setTextViewText(R.id.widget_streak, streakCombined)
                views.setTextViewText(R.id.widget_quote, quote)

                views.setTextViewText(R.id.widget_time_imsak, imsakTime)
                views.setTextViewText(R.id.widget_time_ogle, ogleTime)
                views.setTextViewText(R.id.widget_time_ikindi, ikindiTime)
                views.setTextViewText(R.id.widget_time_aksam, aksamTime)
                views.setTextViewText(R.id.widget_time_yatsi, yatsiTime)

                fun updateCheck(btnId: Int, isDone: Boolean) {
                    if (isDone) {
                        views.setInt(btnId, "setBackgroundResource", R.drawable.widget_circle_done)
                        views.setTextViewText(btnId, "✓")
                        views.setInt(btnId, "setTextColor", android.graphics.Color.parseColor("#00E5FF"))
                    } else {
                        views.setInt(btnId, "setBackgroundResource", R.drawable.widget_circle_todo)
                        views.setTextViewText(btnId, "🕒")
                        views.setInt(btnId, "setTextColor", android.graphics.Color.parseColor("#80FFFFFF"))
                    }
                }

                updateCheck(R.id.widget_check_imsak, imsakDone)
                updateCheck(R.id.widget_check_ogle, ogleDone)
                updateCheck(R.id.widget_check_ikindi, ikindiDone)
                updateCheck(R.id.widget_check_aksam, aksamDone)
                updateCheck(R.id.widget_check_yatsi, yatsiDone)
            } catch (e: Exception) {
                views.setTextViewText(R.id.widget_header, "Hata: ${e.message}")
            }
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}

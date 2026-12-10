package com.ezanim.islami

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.widget.RemoteViews
import androidx.activity.enableEdgeToEdge
import androidx.annotation.NonNull
import androidx.core.app.NotificationCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "showOngoingNotification" -> {
                    val args = call.arguments as Map<String, Any>
                    showCustomNotification(this, args)
                    result.success(null)
                }
                "hideOngoingNotification" -> {
                    lastArgs = null
                    val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                    manager.cancel(NOTIFICATION_ID)
                    result.success(null)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    companion object {
        const val CHANNEL = "com.example.ezanim/notification"
        const val NOTIFICATION_ID = 998
        const val CHANNEL_ID = "ongoing_channel"
        var lastArgs: Map<String, Any>? = null

        fun showCustomNotification(context: Context, args: Map<String, Any>) {
            lastArgs = args
            val nextPrayerName = args["nextPrayerName"] as? String ?: ""
            val targetTimeMillis = args["targetTimeMillis"] as? Long ?: 0L
            val location = args["location"] as? String ?: ""
            val hijriDate = args["hijriDate"] as? String ?: ""
            val themeColorHex = args["themeColorHex"] as? String ?: "#10B981"
            val themeColor = android.graphics.Color.parseColor(themeColorHex)

            val times = args["times"] as? Map<String, String> ?: mapOf()
            
            // We removed collapsedViews usage

            val expandedViews = RemoteViews(context.packageName, R.layout.notification_custom_expanded)
            
            val timeNow = System.currentTimeMillis()
            val diff = targetTimeMillis - timeNow
            val chronometerBase = SystemClock.elapsedRealtime() + diff

            // Set Texts for Expanded
            expandedViews.setTextViewText(R.id.notif_target_text, "$nextPrayerName vaktine ")
            expandedViews.setChronometer(R.id.notif_chronometer_middle, chronometerBase, null, true)
            expandedViews.setChronometerCountDown(R.id.notif_chronometer_middle, true)

            // Set all prayer times
            val slots = listOf("imsak", "sabah", "gunes", "ogle", "ikindi", "aksam", "yatsi")
            val ids = mapOf(
                "imsak" to Pair(R.id.notif_label_imsak, R.id.notif_time_imsak),
                "sabah" to Pair(R.id.notif_label_sabah, R.id.notif_time_sabah),
                "gunes" to Pair(R.id.notif_label_gunes, R.id.notif_time_gunes),
                "ogle" to Pair(R.id.notif_label_ogle, R.id.notif_time_ogle),
                "ikindi" to Pair(R.id.notif_label_ikindi, R.id.notif_time_ikindi),
                "aksam" to Pair(R.id.notif_label_aksam, R.id.notif_time_aksam),
                "yatsi" to Pair(R.id.notif_label_yatsi, R.id.notif_time_yatsi)
            )

            for (slot in slots) {
                val labelId = ids[slot]!!.first
                val timeId = ids[slot]!!.second
                val timeStr = times[slot] ?: "00:00"
                expandedViews.setTextViewText(timeId, timeStr)
                
                if (slot.equals(nextPrayerName, ignoreCase = true) || 
                    (slot == "gunes" && nextPrayerName.equals("güneş", ignoreCase = true)) ||
                    (slot == "ogle" && nextPrayerName.equals("öğle", ignoreCase = true))) {
                    expandedViews.setTextColor(labelId, themeColor)
                    expandedViews.setTextColor(timeId, themeColor)
                }
            }

            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val channel = NotificationChannel(
                    CHANNEL_ID,
                    "Sabit Ezan Bildirimi",
                    NotificationManager.IMPORTANCE_LOW
                ).apply {
                    description = "Sürekli kalan süreyi gösterir"
                    setShowBadge(false)
                }
                manager.createNotificationChannel(channel)
            }

            val deleteIntent = android.content.Intent(context, NotificationDismissReceiver::class.java)
            val deletePendingIntent = android.app.PendingIntent.getBroadcast(
                context, 0, deleteIntent, android.app.PendingIntent.FLAG_UPDATE_CURRENT or android.app.PendingIntent.FLAG_IMMUTABLE
            )

            val notification = NotificationCompat.Builder(context, CHANNEL_ID)
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContent(expandedViews) // Fix unresolved reference
                .setCustomBigContentView(expandedViews)
                .setOngoing(true)
                .setAutoCancel(false)
                .setPriority(NotificationCompat.PRIORITY_LOW)
                .setDeleteIntent(deletePendingIntent)
                .build()

            manager.notify(NOTIFICATION_ID, notification)
        }
    }
}

class NotificationDismissReceiver : android.content.BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val args = MainActivity.lastArgs
        if (args != null) {
            MainActivity.showCustomNotification(context, args)
        }
    }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive/hive.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../../models/location/prayer_time_model.dart';
import '../greeting_service.dart';

/// Her bir namaz vaktine ait bildirim ayarları.
class PrayerNotificationConfig {
  final bool enabled;
  final String soundId;
  final int earlyWarningMins;

  const PrayerNotificationConfig({
    required this.enabled,
    required this.soundId,
    required this.earlyWarningMins,
  });

  PrayerNotificationConfig copyWith({
    bool? enabled,
    String? soundId,
    int? earlyWarningMins,
  }) =>
      PrayerNotificationConfig(
        enabled: enabled ?? this.enabled,
        soundId: soundId ?? this.soundId,
        earlyWarningMins: earlyWarningMins ?? this.earlyWarningMins,
      );

  static const PrayerNotificationConfig defaultConfig =
      PrayerNotificationConfig(
    enabled: true,
    soundId: 'silent',
    earlyWarningMins: 0,
  );
}

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  // ────────────────────────────────────────────────────
  // Initialisation
  // ────────────────────────────────────────────────────
  Future<void> init() async {
    if (_initialized) return;

    try {
      // Timezone setup
      tz.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
      } catch (_) {
        // fallback to UTC
      }

      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      // v22 API: named parameters
      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: _onNotificationTap,
      );

      _initialized = true;

      // Request Android 13+ notification and exact alarm permissions safely
      Future.delayed(const Duration(milliseconds: 600), () async {
        try {
          final androidImpl = _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
          if (androidImpl != null) {
            await androidImpl.requestNotificationsPermission();
            await androidImpl.requestExactAlarmsPermission();
          }
        } catch (e) {
          debugPrint('Permission request error: $e');
        }
      });
    } catch (e) {
      debugPrint('NotificationService init error: $e');
    }
  }

  void _onNotificationTap(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.id}');
  }

  // ────────────────────────────────────────────────────
  // Immediate test notification (v22 named API)
  // ────────────────────────────────────────────────────
  Future<void> showImmediateTest({String soundId = 'silent'}) async {
    await _ensureInitialized();

    const androidDetails = AndroidNotificationDetails(
      'adhan_test_channel',
      'Ezan Test Bildirimi',
      channelDescription: 'Ezan bildirimlerini test etmek için',
      importance: Importance.max,
      priority: Priority.high,
      enableVibration: true,
      playSound: true,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.show(
      id: 999,
      title: '🕌 Test Bildirimi',
      body: 'Ezan bildirim sistemi çalışıyor! Hayırlı namazlar 🤲',
      notificationDetails: details,
    );

    debugPrint('Test notification sent immediately (id=999)');
  }

  // ────────────────────────────────────────────────────
  // Schedule notifications using settings saved in Hive
  // ────────────────────────────────────────────────────
  Future<void> scheduleFromSettings(PrayerTimeModel times) async {
    await _ensureInitialized();

    final box = Hive.box('settingsBox');
    final soundId = box.get('notifSoundId', defaultValue: 'silent') as String;
    final earlyMins = box.get('earlyWarningMins', defaultValue: 0) as int;

    const prayerKeys = ['imsak', 'gunes', 'ogle', 'ikindi', 'aksam', 'yatsi'];
    final configs = <String, PrayerNotificationConfig>{};
    for (final k in prayerKeys) {
      final enabled = box.get('notif_enabled_$k', defaultValue: true) as bool;
      configs[k] = PrayerNotificationConfig(
        enabled: enabled,
        soundId: soundId,
        earlyWarningMins: earlyMins,
      );
    }

    await scheduleAllPrayerNotifications(times, configs);
  }

  // ────────────────────────────────────────────────────
  // Schedule all 6 daily Adhan notifications
  // ────────────────────────────────────────────────────
  Future<void> scheduleAllPrayerNotifications(
    PrayerTimeModel times,
    Map<String, PrayerNotificationConfig> configs,
  ) async {
    await _ensureInitialized();
    for (int i = 100; i <= 105; i++) {
      await cancelById(i);
    }

    final slots = <String, DateTime>{
      'imsak': times.imsak,
      'gunes': times.sunrise,
      'ogle': times.dhuhr,
      'ikindi': times.asr,
      'aksam': times.maghrib,
      'yatsi': times.isha,
    };

    final labels = <String, String>{
      'imsak': '🌙 İmsak Vakti',
      'gunes': '🌅 Güneş Vakti',
      'ogle': '☀️ Öğle Vakti',
      'ikindi': '🌤️ İkindi Vakti',
      'aksam': '🌆 Akşam Vakti',
      'yatsi': '🌃 Yatsı Vakti',
    };

    int id = 100;
    for (final entry in slots.entries) {
      final key = entry.key;
      final config = configs[key] ?? PrayerNotificationConfig.defaultConfig;
      if (!config.enabled) {
        id++;
        continue;
      }

      final scheduledTime = entry.value.subtract(
        Duration(minutes: config.earlyWarningMins),
      );

      if (scheduledTime.isAfter(DateTime.now())) {
        await _scheduleNotification(
          id: id,
          title: labels[key]!,
          body: _earlyWarningBody(config.earlyWarningMins),
          scheduledTime: scheduledTime,
        );
        debugPrint('Scheduled: ${labels[key]} at $scheduledTime (id=$id)');
      }
      id++;
    }
  }

  String _earlyWarningBody(int earlyMins) {
    if (earlyMins == 0) return 'Namaz vakti girdi. Hayırlı namazlar 🤲';
    return 'Namaz vaktine $earlyMins dakika kaldı.';
  }

  // ────────────────────────────────────────────────────
  // Single notification scheduler (v22 named API)
  // ────────────────────────────────────────────────────
  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    final tzTime = tz.TZDateTime.from(scheduledTime, tz.local);

    const androidDetails = AndroidNotificationDetails(
      'adhan_channel_v2',
      'Ezan Bildirimleri',
      channelDescription: 'Namaz vakti bildirimleri',
      importance: Importance.max,
      priority: Priority.high,
      enableVibration: true,
      playSound: true,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tzTime,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('Exact alarm scheduling failed, falling back to inexact: $e');
      try {
        await _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: tzTime,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } catch (e2) {
        debugPrint('Fallback notification scheduling error: $e2');
      }
    }
  }

  // ────────────────────────────────────────────────────
  // Ongoing persistent notification (Countdown)
  // ────────────────────────────────────────────────────
  static const MethodChannel _platform =
      MethodChannel('com.example.ezanim/notification');

  Future<void> showOngoingNotification({
    required String nextPrayer,
    required DateTime targetTime,
    String? location,
    String? hijriDate,
    Map<String, String>? times,
    String? themeColorHex,
  }) async {
    await _ensureInitialized();
    final box = Hive.box('settingsBox');
    final enabled = box.get('ongoingNotifEnabled', defaultValue: false) as bool;
    if (!enabled) {
      await hideOngoingNotification();
      return;
    }

    try {
      await _platform.invokeMethod('showOngoingNotification', {
        'nextPrayerName': nextPrayer,
        'targetTimeMillis': targetTime.millisecondsSinceEpoch,
        'location': location ?? 'İstanbul',
        'hijriDate': hijriDate ?? '15 Safer',
        'themeColorHex': themeColorHex ?? '#10B981',
        'times': times ??
            {
              'imsak': '00:00',
              'gunes': '00:00',
              'ogle': '00:00',
              'ikindi': '00:00',
              'aksam': '00:00',
              'yatsi': '00:00',
            }
      });
    } catch (e) {
      debugPrint('Error invoking MethodChannel for notification: $e');
    }
  }

  Future<void> hideOngoingNotification() async {
    try {
      await _platform.invokeMethod('hideOngoingNotification');
    } catch (e) {
      debugPrint('Error hiding ongoing notification: $e');
    }
  }

  // ────────────────────────────────────────────────────
  // Daily Greeting Notification (Friday / Special Days)
  // ────────────────────────────────────────────────────
  Future<void> scheduleGreetingNotification() async {
    await _ensureInitialized();
    await cancelById(200);

    final greeting = GreetingService.getDailyGreeting("tr");
    if (greeting != null) {
      final now = DateTime.now();
      final scheduledTime = DateTime(now.year, now.month, now.day, 10, 0); // 10:00 AM

      if (scheduledTime.isAfter(now)) {
        await _scheduleNotification(
          id: 200,
          title: greeting.title,
          body: greeting.message,
          scheduledTime: scheduledTime,
        );
        debugPrint('Scheduled Greeting Notification at $scheduledTime (id=200)');
      }
    }
  }

  // ────────────────────────────────────────────────────
  // Helpers
  // ────────────────────────────────────────────────────
  Future<void> cancelAll() async => _plugin.cancelAll();

  Future<void> cancelById(int id) async => _plugin.cancel(id: id);

  Future<void> _ensureInitialized() async {
    if (!_initialized) await init();
  }
}

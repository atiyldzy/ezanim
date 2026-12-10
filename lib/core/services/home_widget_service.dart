import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import '../models/location/prayer_time_model.dart';

class HomeWidgetService {
  static const String _appGroupId = 'group.com.ezanim.islami';
  static const String _iOSWidgetName = 'EzanimWidget';
  static const String _androidWidgetName = 'EzanimAppWidget';

  static Future<void> init() async {
    await HomeWidget.setAppGroupId(_appGroupId);
  }

  static Future<void> updateWidget(PrayerTimeModel times, String city, String countdown, String nextPrayer, [String activePrayer = '', int nextPrayerTimeMillis = 0]) async {
    String fmt(DateTime t) =>
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

    await HomeWidget.saveWidgetData('widget_city', city);
    await HomeWidget.saveWidgetData('widget_countdown', countdown);
    await HomeWidget.saveWidgetData('widget_prayer_name', '${nextPrayer.toUpperCase()} VAKTİNE');
    await HomeWidget.saveWidgetData('widget_next_prayer', nextPrayer);
    await HomeWidget.saveWidgetData('widget_active_prayer', activePrayer);
    await HomeWidget.saveWidgetData('widget_next_prayer_millis', nextPrayerTimeMillis);
    await HomeWidget.saveWidgetData('widget_imsak', fmt(times.imsak));
    await HomeWidget.saveWidgetData('widget_gunes', fmt(times.sunrise));
    await HomeWidget.saveWidgetData('widget_ogle', fmt(times.dhuhr));
    await HomeWidget.saveWidgetData('widget_ikindi', fmt(times.asr));
    await HomeWidget.saveWidgetData('widget_aksam', fmt(times.maghrib));
    await HomeWidget.saveWidgetData('widget_yatsi', fmt(times.isha));
    await HomeWidget.saveWidgetData('widget_date', _formatDate(times.date));

    await _triggerAllWidgetsUpdate();
  }

  static Future<void> updateHabitAndQuoteData({
    required int streak,
    required int completedCount,
    required bool imsakDone,
    required bool ogleDone,
    required bool ikindiDone,
    required bool aksamDone,
    required bool yatsiDone,
    required String quote,
  }) async {
    await HomeWidget.saveWidgetData('widget_streak', '🔥 $streak Günlük Seri');
    await HomeWidget.saveWidgetData('widget_completed_count', '$completedCount/5 Vakit Kılındı');
    await HomeWidget.saveWidgetData('widget_streak_combined', '🔥 $streak Seri • $completedCount/5 Kılındı');
    await HomeWidget.saveWidgetData('widget_imsak_done', imsakDone ? 'true' : 'false');
    await HomeWidget.saveWidgetData('widget_ogle_done', ogleDone ? 'true' : 'false');
    await HomeWidget.saveWidgetData('widget_ikindi_done', ikindiDone ? 'true' : 'false');
    await HomeWidget.saveWidgetData('widget_aksam_done', aksamDone ? 'true' : 'false');
    await HomeWidget.saveWidgetData('widget_yatsi_done', yatsiDone ? 'true' : 'false');
    await HomeWidget.saveWidgetData('widget_quote', quote);

    await _triggerAllWidgetsUpdate();
  }

  static Future<void> _triggerAllWidgetsUpdate() async {
    try {
      await HomeWidget.updateWidget(
        name: _androidWidgetName,
        iOSName: _iOSWidgetName,
        androidName: _androidWidgetName,
      );
      await HomeWidget.updateWidget(name: 'EzanimSmallWidget', androidName: 'EzanimSmallWidget');
      await HomeWidget.updateWidget(name: 'EzanimMediumWidget', androidName: 'EzanimMediumWidget');
      await HomeWidget.updateWidget(name: 'EzanimLargeWidget', androidName: 'EzanimLargeWidget');
    } catch (e) {
      debugPrint('HomeWidget update error: $e');
    }
  }

  static String _formatDate(DateTime d) {
    const months = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}

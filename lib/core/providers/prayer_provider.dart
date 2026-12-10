import 'dart:async';
import 'package:hive/hive.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/location/prayer_time_model.dart';
import '../models/location/coordinates_model.dart';
import '../services/prayer_service.dart';
import '../services/home_widget_service.dart';
import '../services/notification/notification_service.dart';
import 'package:hijri/hijri_calendar.dart';

class PrayerProvider extends ChangeNotifier {
  final PrayerService _prayerService = PrayerService();
  Timer? _ticker;

  PrayerTimeModel? todayTimes;
  List<PrayerTimeModel> monthlyTimes = [];
  bool isLoading = false;
  
  String activePrayerSlot = '';
  String nextPrayerSlot = '';
  final ValueNotifier<String> countdownNotifier = ValueNotifier('00:00:00');
  String currentCity = 'İstanbul';
  String miladiDateStr = '';
  String hijriDateStr = '';
  CoordinatesModel? _lastCoords;
  DateTime? _lastWidgetUpdate;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void initialize(CoordinatesModel coords, {String? city}) {
    _lastCoords = coords;
    monthlyTimes = [];
    if (city != null && city.isNotEmpty) {
      currentCity = city;
    }
    
    // Immediate fallback/cached load so UI never stutters
    _loadImmediateTimes();
    
    // Start continuous countdown ticker
    _startTicker();

    // Asynchronously fetch 100% official Diyanet API times
    refreshDiyanetTimes();
  }

  /// Sync prayer times with new coordinates only if they actually changed
  void syncWithLocation(CoordinatesModel coords, {String? city}) {
    final normNewCity =
        city?.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();
    final normCurrCity =
        currentCity.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();
    if (_lastCoords != null &&
        (_lastCoords!.latitude - coords.latitude).abs() < 0.0001 &&
        (_lastCoords!.longitude - coords.longitude).abs() < 0.0001 &&
        (normNewCity == null || normNewCity == normCurrCity)) {
      return; // Already up to date
    }
    initialize(coords, city: city);
  }

  void _loadImmediateTimes() {
    if (_lastCoords == null) return;
    final now = DateTime.now();
    final box = Hive.box('settingsBox');
    final method = box.get('calcMethod', defaultValue: 'Diyanet') as String;

    final dateKey = '${now.year}_${now.month.toString().padLeft(2, '0')}_${now.day.toString().padLeft(2, '0')}';
    final cacheKey = 'diyanet_${currentCity.toLowerCase()}_$dateKey';
    final prayerBox = Hive.box('prayerTimesBox');

    if (prayerBox.containsKey(cacheKey) && prayerBox.get(cacheKey) is PrayerTimeModel) {
      todayTimes = prayerBox.get(cacheKey) as PrayerTimeModel;
    } else {
      todayTimes = _prayerService.calculateDailyPrayerTimesFallback(_lastCoords!, now, method: method);
    }

    _updateDateStrings(now);
    _lastWidgetUpdate = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }

  Future<void> refreshDiyanetTimes() async {
    if (_lastCoords == null) return;
    isLoading = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });

    try {
      final now = DateTime.now();
      final box = Hive.box('settingsBox');
      final method = box.get('calcMethod', defaultValue: 'Diyanet') as String;

      final fetchedToday = await _prayerService.getDailyPrayerTimes(
        coords: _lastCoords!,
        city: currentCity,
        date: now,
        method: method,
      );

      final fetchedMonthly = await _prayerService.getMonthlyImsakiye(
        coords: _lastCoords!,
        city: currentCity,
        year: now.year,
        month: now.month,
        method: method,
      );

      todayTimes = fetchedToday;
      monthlyTimes = fetchedMonthly;
      _updateDateStrings(now);

      _lastWidgetUpdate = null; // Force home widget update with exact Diyanet times
      _updateCountdown();

      // Reschedule accurate notifications with official Diyanet times
      if (todayTimes != null) {
        NotificationService().scheduleFromSettings(todayTimes!).catchError(
          (e) => debugPrint('Notification schedule error: $e'),
        );
        NotificationService().scheduleGreetingNotification().catchError(
          (e) => debugPrint('Greeting notification schedule error: $e'),
        );
      }
    } catch (e) {
      debugPrint('Error refreshing Diyanet times: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void _updateDateStrings(DateTime now) {
    final months = ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'];
    miladiDateStr = '${now.day} ${months[now.month - 1]} ${now.year}';
    
    final hDate = HijriCalendar.fromDate(now);
    final hMonths = ['Muharrem', 'Safer', 'Rebiülevvel', 'Rebiülahir', 'Cemaziyelevvel', 'Cemaziyelahir', 'Recep', 'Şaban', 'Ramazan', 'Şevval', 'Zilkade', 'Zilhicce'];
    hijriDateStr = '${hDate.hDay} ${hMonths[hDate.hMonth - 1]} ${hDate.hYear}';
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateCountdown();
    });
    _updateCountdown();
  }

  void _updateCountdown() {
    if (todayTimes == null) return;
    
    final now = DateTime.now();
    
    if (now.day != todayTimes!.date.day || now.month != todayTimes!.date.month || now.year != todayTimes!.date.year) {
      refreshDiyanetTimes();
      return;
    }

    DateTime? nextTime;

    final prevActive = activePrayerSlot;
    final prevNext = nextPrayerSlot;

    if (now.isBefore(todayTimes!.imsak)) {
      activePrayerSlot = 'isha'.tr();
      nextPrayerSlot = 'imsak'.tr();
      nextTime = todayTimes!.imsak;
    } else if (now.isBefore(todayTimes!.sunrise)) {
      activePrayerSlot = 'imsak'.tr();
      nextPrayerSlot = 'sunrise'.tr();
      nextTime = todayTimes!.sunrise;
    } else if (now.isBefore(todayTimes!.dhuhr)) {
      activePrayerSlot = 'sunrise'.tr();
      nextPrayerSlot = 'dhuhr'.tr();
      nextTime = todayTimes!.dhuhr;
    } else if (now.isBefore(todayTimes!.asr)) {
      activePrayerSlot = 'dhuhr'.tr();
      nextPrayerSlot = 'asr'.tr();
      nextTime = todayTimes!.asr;
    } else if (now.isBefore(todayTimes!.maghrib)) {
      activePrayerSlot = 'asr'.tr();
      nextPrayerSlot = 'maghrib'.tr();
      nextTime = todayTimes!.maghrib;
    } else if (now.isBefore(todayTimes!.isha)) {
      activePrayerSlot = 'maghrib'.tr();
      nextPrayerSlot = 'isha'.tr();
      nextTime = todayTimes!.isha;
    } else {
      activePrayerSlot = 'isha'.tr();
      nextPrayerSlot = 'İmsak (Yarın)';
      nextTime = todayTimes!.imsak.add(const Duration(days: 1));
    }

    bool shouldNotify = false;
    if (activePrayerSlot != prevActive || nextPrayerSlot != prevNext) {
      shouldNotify = true;
    }

    final diff = nextTime.difference(now);
    final hours = diff.inHours.toString().padLeft(2, '0');
    final minutes = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (diff.inSeconds % 60).toString().padLeft(2, '0');
    countdownNotifier.value = '$hours:$minutes:$seconds';

    if (_lastWidgetUpdate == null || now.difference(_lastWidgetUpdate!).inSeconds >= 60) {
      _lastWidgetUpdate = now;
      HomeWidgetService.updateWidget(
        todayTimes!, 
        currentCity, 
        countdownNotifier.value, 
        nextPrayerSlot, 
        activePrayerSlot, 
        nextTime.millisecondsSinceEpoch,
      );
    }

    if (shouldNotify) {
      String fmt(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
      final timesMap = {
        'imsak': fmt(todayTimes!.imsak),
        'sabah': fmt(todayTimes!.fajr),
        'gunes': fmt(todayTimes!.sunrise),
        'ogle': fmt(todayTimes!.dhuhr),
        'ikindi': fmt(todayTimes!.asr),
        'aksam': fmt(todayTimes!.maghrib),
        'yatsi': fmt(todayTimes!.isha),
      };

      NotificationService().showOngoingNotification(
        nextPrayer: nextPrayerSlot,
        targetTime: nextTime,
        location: currentCity,
        hijriDate: hijriDateStr,
        times: timesMap,
      );
      notifyListeners();
    }
  }
}

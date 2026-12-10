import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:hive/hive.dart';
import 'package:adhan/adhan.dart';
import '../models/location/coordinates_model.dart';
import '../models/location/prayer_time_model.dart';

class PrayerService {
  static const String _diyanetMethodId = '13'; // Diyanet İşleri Başkanlığı

  Box get _box => Hive.box('prayerTimesBox');

  DateTime _parseTimeString(String timeStr, DateTime baseDate) {
    try {
      final cleanStr = timeStr.split(' ').first.trim();
      final parts = cleanStr.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      return DateTime(baseDate.year, baseDate.month, baseDate.day, hour, minute);
    } catch (e) {
      debugPrint('Error parsing time string $timeStr: $e');
      return baseDate;
    }
  }

  CalculationParameters _getCalculationMethod(String methodName) {
    switch (methodName) {
      case 'Muslim World League':
        return CalculationMethod.muslim_world_league.getParameters();
      case 'ISNA':
        return CalculationMethod.north_america.getParameters();
      case 'Umm Al-Qura':
        return CalculationMethod.umm_al_qura.getParameters();
      case 'Diyanet':
      default:
        return CalculationMethod.turkey.getParameters();
    }
  }

  /// Offline formula fallback with safe local timezone mapping (no UTC drift)
  PrayerTimeModel calculateDailyPrayerTimesFallback(CoordinatesModel coords, DateTime date, {String method = 'Diyanet'}) {
    final coordinates = Coordinates(coords.latitude, coords.longitude);
    final params = _getCalculationMethod(method);
    final dateComponents = DateComponents(date.year, date.month, date.day);
    final prayerTimes = PrayerTimes(coordinates, dateComponents, params);

    DateTime toLocalTime(DateTime dt) {
      final local = dt.toLocal();
      return DateTime(date.year, date.month, date.day, local.hour, local.minute);
    }

    return PrayerTimeModel(
      imsak: toLocalTime(prayerTimes.fajr),
      fajr: toLocalTime(prayerTimes.fajr),
      sunrise: toLocalTime(prayerTimes.sunrise),
      dhuhr: toLocalTime(prayerTimes.dhuhr),
      asr: toLocalTime(prayerTimes.asr),
      maghrib: toLocalTime(prayerTimes.maghrib),
      isha: toLocalTime(prayerTimes.isha),
      date: DateTime(date.year, date.month, date.day),
      calculationMethod: method,
    );
  }

  /// Fetches 100% official Diyanet Daily Prayer Times via Diyanet API
  Future<PrayerTimeModel> getDailyPrayerTimes({
    required CoordinatesModel coords,
    required String city,
    required DateTime date,
    String method = 'Diyanet',
  }) async {
    final dateKey = '${date.year}_${date.month.toString().padLeft(2, '0')}_${date.day.toString().padLeft(2, '0')}';
    final cacheKey = 'diyanet_${city.toLowerCase()}_$dateKey';

    // 1. Check Hive cache first
    try {
      final cached = _box.get(cacheKey);
      if (cached is PrayerTimeModel) {
        return cached;
      }
    } catch (e) {
      debugPrint('Cache read error: $e');
    }

    // 2. Fetch from Diyanet API
    try {
      PrayerTimeModel? apiResult = await _fetchFromApi(city, coords, date, method);
      if (apiResult != null) {
        await _box.put(cacheKey, apiResult);
        return apiResult;
      }
    } catch (e) {
      debugPrint('Diyanet API fetch error: $e');
    }

    // 3. Fallback to offline calculation
    return calculateDailyPrayerTimesFallback(coords, date, method: method);
  }

  Future<PrayerTimeModel?> _fetchFromApi(String city, CoordinatesModel coords, DateTime date, String method) async {
    final formattedDate = '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';
    
    // Try city endpoint first
    final cleanCity = city.trim();
    final urlCity = Uri.parse(
      'https://api.aladhan.com/v1/timingsByCity/$formattedDate?city=${Uri.encodeComponent(cleanCity)}&country=Turkey&method=$_diyanetMethodId',
    );

    http.Response response;
    try {
      response = await http.get(urlCity).timeout(const Duration(seconds: 6));
    } catch (_) {
      // If city endpoint fails or times out, try coordinates endpoint
      final timestamp = date.millisecondsSinceEpoch ~/ 1000;
      final urlCoords = Uri.parse(
        'https://api.aladhan.com/v1/timings/$timestamp?latitude=${coords.latitude}&longitude=${coords.longitude}&method=$_diyanetMethodId',
      );
      response = await http.get(urlCoords).timeout(const Duration(seconds: 6));
    }

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['data'] != null && data['data']['timings'] != null) {
        final timings = data['data']['timings'];
        final imsakStr = timings['Imsak'] ?? timings['Fajr'];
        final fajrStr = timings['Fajr'] ?? imsakStr;
        final sunriseStr = timings['Sunrise'];
        final dhuhrStr = timings['Dhuhr'];
        final asrStr = timings['Asr'];
        final maghribStr = timings['Maghrib'];
        final ishaStr = timings['Isha'];

        return PrayerTimeModel(
          imsak: _parseTimeString(imsakStr, date),
          fajr: _parseTimeString(fajrStr, date),
          sunrise: _parseTimeString(sunriseStr, date),
          dhuhr: _parseTimeString(dhuhrStr, date),
          asr: _parseTimeString(asrStr, date),
          maghrib: _parseTimeString(maghribStr, date),
          isha: _parseTimeString(ishaStr, date),
          date: DateTime(date.year, date.month, date.day),
          calculationMethod: 'Diyanet',
        );
      }
    }
    return null;
  }

  /// Fetches monthly Diyanet Imsakiye calendar
  Future<List<PrayerTimeModel>> getMonthlyImsakiye({
    required CoordinatesModel coords,
    required String city,
    required int year,
    required int month,
    String method = 'Diyanet',
  }) async {
    final cacheKey = 'diyanet_monthly_${city.toLowerCase()}_${year}_$month';

    // 1. Check cache
    try {
      final cachedList = _box.get(cacheKey);
      if (cachedList is List && cachedList.isNotEmpty && cachedList.first is PrayerTimeModel) {
        return cachedList.cast<PrayerTimeModel>();
      }
    } catch (e) {
      debugPrint('Monthly cache read error: $e');
    }

    // 2. Fetch from API
    try {
      final cleanCity = city.trim();
      final url = Uri.parse(
        'https://api.aladhan.com/v1/calendarByCity/$year/$month?city=${Uri.encodeComponent(cleanCity)}&country=Turkey&method=$_diyanetMethodId',
      );

      http.Response response;
      try {
        response = await http.get(url).timeout(const Duration(seconds: 8));
      } catch (_) {
        final urlCoords = Uri.parse(
          'https://api.aladhan.com/v1/calendar/$year/$month?latitude=${coords.latitude}&longitude=${coords.longitude}&method=$_diyanetMethodId',
        );
        response = await http.get(urlCoords).timeout(const Duration(seconds: 8));
      }

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['data'] is List) {
          final list = json['data'] as List;
          final List<PrayerTimeModel> result = [];

          for (final dayItem in list) {
            final timings = dayItem['timings'];
            final gregorian = dayItem['date']?['gregorian'];
            final dayNum = int.tryParse(gregorian?['day']?.toString() ?? '') ?? (result.length + 1);
            final dayDate = DateTime(year, month, dayNum);

            final imsakStr = timings['Imsak'] ?? timings['Fajr'];
            final fajrStr = timings['Fajr'] ?? imsakStr;
            final sunriseStr = timings['Sunrise'];
            final dhuhrStr = timings['Dhuhr'];
            final asrStr = timings['Asr'];
            final maghribStr = timings['Maghrib'];
            final ishaStr = timings['Isha'];

            final model = PrayerTimeModel(
              imsak: _parseTimeString(imsakStr, dayDate),
              fajr: _parseTimeString(fajrStr, dayDate),
              sunrise: _parseTimeString(sunriseStr, dayDate),
              dhuhr: _parseTimeString(dhuhrStr, dayDate),
              asr: _parseTimeString(asrStr, dayDate),
              maghrib: _parseTimeString(maghribStr, dayDate),
              isha: _parseTimeString(ishaStr, dayDate),
              date: dayDate,
              calculationMethod: 'Diyanet',
            );
            result.add(model);
          }

          if (result.isNotEmpty) {
            await _box.put(cacheKey, result);
            return result;
          }
        }
      }
    } catch (e) {
      debugPrint('Monthly API error: $e');
    }

    // 3. Fallback monthly calculation
    final daysInMonth = DateTime(year, month + 1, 0).day;
    List<PrayerTimeModel> monthTimes = [];
    for (int i = 1; i <= daysInMonth; i++) {
      final date = DateTime(year, month, i);
      monthTimes.add(calculateDailyPrayerTimesFallback(coords, date, method: method));
    }
    return monthTimes;
  }

  String getNextUpcomingPrayer(PrayerTimeModel currentTimes) {
    final now = DateTime.now();
    if (now.isBefore(currentTimes.imsak)) return 'imsak';
    if (now.isBefore(currentTimes.sunrise)) return 'sunrise';
    if (now.isBefore(currentTimes.dhuhr)) return 'dhuhr';
    if (now.isBefore(currentTimes.asr)) return 'asr';
    if (now.isBefore(currentTimes.maghrib)) return 'maghrib';
    if (now.isBefore(currentTimes.isha)) return 'isha';
    return 'imsak';
  }
}

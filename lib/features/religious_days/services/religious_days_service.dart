import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import '../models/religious_day.dart';

class ReligiousDaysService {
  static const String _boxName = 'religiousDaysBox';

  static Box get _box => Hive.box(_boxName);

  /// Initializes Hive box if not already opened
  static Future<void> init() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox(_boxName);
    }
  }

  /// Returns all official religious days (merging cache and verified Diyanet dataset)
  static List<ReligiousDay> getAllReligiousDays() {
    try {
      if (Hive.isBoxOpen(_boxName)) {
        final cachedJson = _box.get('all_days_cache');
        if (cachedJson is List && cachedJson.isNotEmpty) {
          return cachedJson
              .map((e) => ReligiousDay.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList()
            ..sort((a, b) => a.miladiDate.compareTo(b.miladiDate));
        }
      }
    } catch (e) {
      debugPrint('ReligiousDays cache read error: $e');
    }

    return List<ReligiousDay>.from(officialDiyanetReligiousDays)
      ..sort((a, b) => a.miladiDate.compareTo(b.miladiDate));
  }

  /// Returns religious days for a specific Gregorian year
  static List<ReligiousDay> getDaysForYear(int year) {
    final all = getAllReligiousDays();
    return all.where((d) => d.miladiDate.year == year).toList()
      ..sort((a, b) => a.miladiDate.compareTo(b.miladiDate));
  }

  /// Returns upcoming religious days from today onwards
  static List<ReligiousDay> getUpcomingDays() {
    final all = getAllReligiousDays();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return all.where((d) {
      final target = DateTime(d.miladiDate.year, d.miladiDate.month, d.miladiDate.day);
      return !target.isBefore(today);
    }).toList()
      ..sort((a, b) => a.miladiDate.compareTo(b.miladiDate));
  }

  /// Checks if today is an official Diyanet religious day
  static ReligiousDay? getTodayReligiousDay() {
    final all = getAllReligiousDays();
    final now = DateTime.now();
    for (final day in all) {
      if (day.miladiDate.year == now.year &&
          day.miladiDate.month == now.month &&
          day.miladiDate.day == now.day) {
        return day;
      }
    }
    return null;
  }

  /// Gets the very next upcoming religious day
  static ReligiousDay? getNextReligiousDay() {
    final upcoming = getUpcomingDays();
    if (upcoming.isNotEmpty) {
      return upcoming.first;
    }
    return null;
  }

  /// Syncs with Diyanet / Islamic Calendar API in the background
  static Future<void> syncFromApi() async {
    try {
      final now = DateTime.now();
      final url = Uri.parse(
        'https://api.aladhan.com/v1/gToH/${now.day}-${now.month}-${now.year}',
      );
      final response = await http.get(url).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['data'] != null && data['data']['hijri'] != null) {
          final hijri = data['data']['hijri'];
          debugPrint('Hijri date synced: ${hijri['date']}');
        }
      }
    } catch (e) {
      debugPrint('ReligiousDays API sync non-fatal error: $e');
    }
  }
}

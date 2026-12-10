import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/recommendations_data.dart';
import '../models/recommendation_model.dart';

class RecommendationProvider extends ChangeNotifier {
  int _cycleOffset = 0;
  final List<RecommendationModel> _items = allRecommendationsData;

  RecommendationModel? _cachedSuggestion;
  String? _lastSlot;
  bool? _lastCompleted;
  int? _lastDayOfYear;

  int get _todayDayOfYear {
    final now = DateTime.now();
    return now.year * 1000 + int.parse(DateFormat('D').format(now));
  }

  RecommendationModel getSuggestion({String? currentSlot, bool isCompleted = false}) {
    final currentDay = _todayDayOfYear;

    // Invalidate cached suggestion if the day changed or slot changed
    if (_cachedSuggestion == null ||
        _lastSlot != currentSlot ||
        _lastCompleted != isCompleted ||
        _lastDayOfYear != currentDay) {
      _lastSlot = currentSlot;
      _lastCompleted = isCompleted;
      _lastDayOfYear = currentDay;
      _selectNewSuggestion(currentSlot: currentSlot, isCompleted: isCompleted);
    }
    return _cachedSuggestion!;
  }

  void _selectNewSuggestion({String? currentSlot, bool isCompleted = false}) {
    List<RecommendationModel> pool = [];

    if (isCompleted) {
      pool = _items.where((i) => i.isForCompleted).toList();
    }

    if (pool.isEmpty && currentSlot != null && currentSlot.isNotEmpty) {
      final slot = currentSlot.toLowerCase();
      pool = _items.where((i) {
        if (i.isForCompleted) return false;
        if (i.applicableTime == 'all') return true;
        if (slot.contains('sabah') || slot.contains('imsak') || slot.contains('gunes')) {
          return i.applicableTime == 'imsak';
        } else if (slot.contains('öğle') || slot.contains('ogle')) {
          return i.applicableTime == 'ogle';
        } else if (slot.contains('ikindi')) {
          return i.applicableTime == 'ikindi';
        } else if (slot.contains('akşam') || slot.contains('aksam')) {
          return i.applicableTime == 'aksam';
        } else if (slot.contains('yatsı') || slot.contains('yatsi')) {
          return i.applicableTime == 'yatsi';
        }
        return false;
      }).toList();
    }

    if (pool.isEmpty) {
      pool = _items.where((i) => !i.isForCompleted).toList();
    }

    if (pool.isEmpty) {
      pool = _items;
    }

    // Daily deterministic calculation: each day of the year rotates through pool
    final dayIndex = _todayDayOfYear;
    final index = (dayIndex + _cycleOffset) % pool.length;
    _cachedSuggestion = pool[index];
  }

  void nextSuggestion() {
    _cycleOffset++;
    _selectNewSuggestion(currentSlot: _lastSlot, isCompleted: _lastCompleted ?? false);
    notifyListeners();
  }
}

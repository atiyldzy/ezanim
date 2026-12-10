import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/habit_model.dart';
import '../../../core/services/home_widget_service.dart';
import '../../achievements/providers/achievements_provider.dart' as import_achievements;

class HabitProvider extends ChangeNotifier {
  Box<HabitModel>? _habitBox;
  HabitModel? todayHabit;

  Box<HabitModel> get box {
    if (_habitBox != null && _habitBox!.isOpen) return _habitBox!;
    if (Hive.isBoxOpen('habitBox')) {
      _habitBox = Hive.box<HabitModel>('habitBox');
      return _habitBox!;
    }
    throw StateError('habitBox is not opened yet');
  }

  HabitProvider() {
    _init();
  }

  Future<void> _init() async {
    if (!Hive.isAdapterRegistered(9)) {
      Hive.registerAdapter(HabitModelAdapter());
    }
    if (Hive.isBoxOpen('habitBox')) {
      _habitBox = Hive.box<HabitModel>('habitBox');
    } else {
      _habitBox = await Hive.openBox<HabitModel>('habitBox');
    }
    _loadTodayHabit();
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  void _loadTodayHabit() {
    try {
      final todayStr = _formatDate(DateTime.now());
      todayHabit = box.get(todayStr);
      if (todayHabit == null) {
        todayHabit = HabitModel(dateStr: todayStr);
        box.put(todayStr, todayHabit!);
      }
      _updateWidget();
      notifyListeners();
    } catch (_) {}
  }

  void _updateWidget() {
    if (todayHabit == null) return;
    HomeWidgetService.updateHabitAndQuoteData(
      streak: currentStreak,
      completedCount: todayHabit!.completedCount,
      imsakDone: todayHabit!.imsak,
      ogleDone: todayHabit!.ogle,
      ikindiDone: todayHabit!.ikindi,
      aksamDone: todayHabit!.aksam,
      yatsiDone: todayHabit!.yatsi,
      quote: 'Kalpler ancak Allah’ı anmakla huzur bulur.',
    );
  }

  void togglePrayer(String slot) {
    if (todayHabit == null) _loadTodayHabit();
    if (todayHabit == null) return;
    switch (slot.toLowerCase()) {
      case 'imsak':
      case 'sabah':
        todayHabit!.imsak = !todayHabit!.imsak;
        break;
      case 'ogle':
      case 'öğle':
        todayHabit!.ogle = !todayHabit!.ogle;
        break;
      case 'ikindi':
        todayHabit!.ikindi = !todayHabit!.ikindi;
        break;
      case 'aksam':
      case 'akşam':
        todayHabit!.aksam = !todayHabit!.aksam;
        break;
      case 'yatsi':
      case 'yatsı':
        todayHabit!.yatsi = !todayHabit!.yatsi;
        break;
    }
    todayHabit!.save();
    _updateWidget();
    
    // Check for streak achievements
    if (todayHabit!.completedCount == 5) {
      import_achievements.AchievementsProvider.unlockBackground('streak_$currentStreak');
    }
    
    notifyListeners();
  }

  bool isPrayerCompleted(String slot) {
    if (todayHabit == null) return false;
    switch (slot.toLowerCase()) {
      case 'imsak':
      case 'sabah':
        return todayHabit!.imsak;
      case 'ogle':
      case 'öğle':
        return todayHabit!.ogle;
      case 'ikindi':
        return todayHabit!.ikindi;
      case 'aksam':
      case 'akşam':
        return todayHabit!.aksam;
      case 'yatsi':
      case 'yatsı':
        return todayHabit!.yatsi;
      default:
        return false;
    }
  }

  int get currentStreak {
    try {
      final b = box;
      int streak = 0;
      DateTime checkDate = DateTime.now();
      
      // Check today first
      String dateStr = _formatDate(checkDate);
      HabitModel? model = b.get(dateStr);
      if (model != null && model.completedCount > 0) {
        streak++;
      }

      // Check past days backwards
      while (true) {
        checkDate = checkDate.subtract(const Duration(days: 1));
        dateStr = _formatDate(checkDate);
        model = b.get(dateStr);
        if (model != null && model.completedCount > 0) {
          streak++;
        } else {
          break;
        }
      }
      return streak;
    } catch (_) {
      return 0;
    }
  }

  List<HabitModel> getLast7Days() {
    try {
      final b = box;
      List<HabitModel> list = [];
      DateTime date = DateTime.now();
      for (int i = 6; i >= 0; i--) {
        final checkDate = date.subtract(Duration(days: i));
        final str = _formatDate(checkDate);
        HabitModel? model = b.get(str);
        list.add(model ?? HabitModel(dateStr: str));
      }
      return list;
    } catch (_) {
      return [];
    }
  }

  double get weeklyCompletionRate {
    final days = getLast7Days();
    if (days.isEmpty) return 0.0;
    int totalCompleted = 0;
    for (var d in days) {
      totalCompleted += d.completedCount;
    }
    return totalCompleted / (7 * 5); // 35 prayers total in 7 days
  }
}

import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../../features/tools/models/dhikr_model.dart';
import '../../features/achievements/providers/achievements_provider.dart' as import_achievements;
import 'package:supabase_flutter/supabase_flutter.dart';

class DhikrProvider extends ChangeNotifier {
  DhikrModel? activeDhikr;
  int counter = 0;
  int lap = 0;
  bool isVibrationEnabled = true;
  bool isSoundEnabled = true;

  void selectDhikr(DhikrModel item) {
    activeDhikr = item;
    counter = item.currentCount;
    lap = item.lapCount;
    notifyListeners();
  }

  int get totalDhikrCount {
    int total = 0;
    try {
      if (Hive.isBoxOpen('dhikrBox')) {
        final dhikrBox = Hive.box<DhikrModel>('dhikrBox');
        for (var dhikr in dhikrBox.values) {
          total += dhikr.currentCount;
        }
      }
    } catch (_) {}
    return total;
  }

  void _syncOneDhikrToSupabase() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    
    try {
      // 1. Read current total from cloud
      final data = await Supabase.instance.client.from('profiles').select('total_dhikr').eq('id', user.id).maybeSingle();
      int cloudTotal = 0;
      if (data != null && data['total_dhikr'] != null) {
          cloudTotal = data['total_dhikr'];
      }
      
      // 2. Add increment
      int newTotal = cloudTotal + 1;
      
      // 3. Write back
      await Supabase.instance.client
          .from('profiles')
          .update({'total_dhikr': newTotal})
          .eq('id', user.id);
    } catch (e) {
      debugPrint('Supabase total_dhikr update error: $e');
    }
  }

  void increment() {
    counter++;
    if (activeDhikr != null) {
      if (activeDhikr!.targetCount > 0 && counter % activeDhikr!.targetCount == 0 && counter > 0) {
        lap++;
      }
      activeDhikr!.currentCount = counter;
      activeDhikr!.lapCount = lap;
      try {
        if (activeDhikr!.isInBox) {
          activeDhikr!.save();
        } else {
          Hive.box('dhikrBox').put(activeDhikr!.id, activeDhikr!);
        }
      } catch (e) {
        debugPrint('Dhikr save error: $e');
      }
    }
    
    final dhikrCounts = [100, 300, 500, 1000, 2500, 5000, 10000, 50000, 100000];
    if (dhikrCounts.contains(counter)) {
      import_achievements.AchievementsProvider.unlockBackground('dhikr_$counter');
    }
    
    // Check total dhikr tasks
    final total = totalDhikrCount;
    if (dhikrCounts.contains(total)) {
      import_achievements.AchievementsProvider.unlockBackground('total_dhikr_$total');
    }
    
    _syncOneDhikrToSupabase();
    
    notifyListeners();
  }

  void reset() {
    counter = 0;
    lap = 0;
    if (activeDhikr != null) {
      activeDhikr!.currentCount = 0;
      activeDhikr!.lapCount = 0;
      try {
        if (activeDhikr!.isInBox) {
          activeDhikr!.save();
        } else {
          Hive.box('dhikrBox').put(activeDhikr!.id, activeDhikr!);
        }
      } catch (e) {
        debugPrint('Dhikr reset save error: $e');
      }
    }
    notifyListeners();
  }

  void toggleVibration(bool val) {
    isVibrationEnabled = val;
    notifyListeners();
  }

  void toggleSound(bool val) {
    isSoundEnabled = val;
    notifyListeners();
  }
}

import 'package:hive_flutter/hive_flutter.dart';
import 'auth_service.dart';
import '../../features/achievements/providers/achievements_provider.dart';
import '../../features/achievements/models/achievement_model.dart';
import '../../features/tools/models/dhikr_model.dart';
import '../../features/habit_tracker/models/habit_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProgressSyncService {
  static final ProgressSyncService _instance = ProgressSyncService._();
  factory ProgressSyncService() => _instance;
  ProgressSyncService._();

  final AuthService _authService = AuthService();

  /// Pulls data from Supabase and applies it to local Hive boxes
  Future<void> pullFromCloud(AchievementsProvider achProv) async {
    final appData = await _authService.getAppData();
    if (appData.isEmpty) return;

    // 1. Sync Achievements (Badges)
    if (appData.containsKey('unlocked_achievements')) {
      final List<dynamic> unlockedIds = appData['unlocked_achievements'];
      if (Hive.isBoxOpen('achievementsBox')) {
        final box = Hive.box<AchievementModel>('achievementsBox');
        bool changed = false;
        for (var id in unlockedIds) {
          final ach = box.get(id.toString());
          if (ach != null && !ach.isUnlocked) {
            ach.isUnlocked = true;
            ach.save();
            changed = true;
          }
        }
        if (changed) {
            achProv.achievements = box.values.toList();
        }
      }
    }

    // 2. Sync Profile Stats (XP, Level, Streak, Total Dhikr)
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      try {
        final profile = await Supabase.instance.client
            .from('profiles')
            .select('xp, level, streak, total_dhikr')
            .eq('id', user.id)
            .maybeSingle();
            
        if (profile != null) {
          // If we want to store these locally, we can put them in settingsBox or similar
          final settings = await Hive.openBox('settingsBox');
          settings.put('cloud_xp', profile['xp'] ?? 0);
          settings.put('cloud_level', profile['level'] ?? 1);
          settings.put('cloud_streak', profile['streak'] ?? 0);
          settings.put('cloud_total_dhikr', profile['total_dhikr'] ?? 0);
        }
      } catch (_) {}
    }
  }

  /// Pushes local progress to Supabase
  Future<void> pushToCloud(AchievementsProvider achProv) async {
    final unlockedIds = achProv.achievements
        .where((a) => a.isUnlocked)
        .map((a) => a.id)
        .toList();

    int totalDhikr = 0;
    try {
      if (Hive.isBoxOpen('dhikrBox')) {
        final dhikrBox = Hive.box<DhikrModel>('dhikrBox');
        for (var dhikr in dhikrBox.values) {
          totalDhikr += dhikr.currentCount;
        }
      }
    } catch (_) {}


    int currentStreak = 0;
    try {
      if (Hive.isBoxOpen('habitBox')) {
        final habitBox = Hive.box<HabitModel>('habitBox');
        DateTime checkDate = DateTime.now();
        while (true) {
          final str = '${checkDate.year}-${checkDate.month.toString().padLeft(2, '0')}-${checkDate.day.toString().padLeft(2, '0')}';
          final model = habitBox.get(str);
          if (model != null && model.completedCount > 0) {
            currentStreak++;
            checkDate = checkDate.subtract(const Duration(days: 1));
          } else {
            break;
          }
        }
      }
    } catch (_) {}

    final totalXp = unlockedIds.length * 50;
    final calculatedLevel = (totalXp ~/ 200) + 1;

    final dataToMerge = {
      'unlocked_achievements': unlockedIds,
      'total_dhikr': totalDhikr,
      'level': calculatedLevel,
      'total_xp': totalXp,
    };

    await _authService.syncAppData(dataToMerge);
    
    // YENİ İSTEK: Sütunları da direkt güncelliyoruz
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client.from('profiles').update({
          'xp': totalXp,
          'level': calculatedLevel,
          'streak': currentStreak,
        }).eq('id', user.id);
      } catch (e) {
        // ignore
      }
    }
  }

  /// GOOGLE HESABINA BAĞLI PROFİL & İLERLEME MİMARİSİ (Upsert)
  Future<void> saveUserProgressAndProfile({
    String? displayName,
    String? avatarUrl,
    int? addXp,
    int? newStreak,
    int? totalDhikr,
  }) async {
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      if (user == null) return;

      // Mevcut profili çek
      final currentProfile = await supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      int currentXp = currentProfile?['xp'] ?? 0;
      int currentTotalDhikr = currentProfile?['total_dhikr'] ?? 0;

      int updatedXp = currentXp + (addXp ?? 0);
      int updatedLevel = (updatedXp / 100).floor() + 1; // Her 100 XP'de 1 seviye
      int updatedDhikr = (totalDhikr != null) ? totalDhikr : currentTotalDhikr;

      await supabase.from('profiles').upsert({
        'id': user.id,
        'email': user.email,
        'display_name': displayName ?? currentProfile?['display_name'] ?? user.userMetadata?['full_name'] ?? 'Mümin',
        'avatar_url': avatarUrl ?? currentProfile?['avatar_url'] ?? user.userMetadata?['avatar_url'] ?? '',
        'xp': updatedXp,
        'level': updatedLevel,
        'streak': newStreak ?? currentProfile?['streak'] ?? 0,
        'total_dhikr': updatedDhikr,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print("Cloud Save/Profil Hatası: $e");
    }
  }
}

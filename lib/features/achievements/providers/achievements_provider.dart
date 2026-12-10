import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/glass_card.dart';
import '../../../core/services/progress_sync_service.dart';
import '../models/achievement_model.dart';

class AchievementsProvider extends ChangeNotifier {
  late Box<AchievementModel> _box;
  List<AchievementModel> achievements = [];

  AchievementsProvider() {
    _init();
  }

  Future<void> _init() async {
    if (!Hive.isAdapterRegistered(10)) {
      Hive.registerAdapter(AchievementModelAdapter());
    }
    _box = await Hive.openBox<AchievementModel>('achievementsBox');
    _loadDefaultAchievements();
  }

  static const streakDays = [3, 7, 10, 14, 21, 30, 40, 50, 60, 90, 100, 150, 200, 250, 300, 365];
  static const dhikrCounts = [100, 300, 500, 1000, 2500, 5000, 10000, 50000, 100000];
  static const specialSurahs = ['Yasin', 'Mülk', 'Kehf', 'Vakıa', 'Rahman', 'Amme'];

  void _loadDefaultAchievements() {
    final List<AchievementModel> defaults = [
      AchievementModel(id: 'first_step', title: 'İlk Adım', description: 'İlk namaz vaktini işaretlediniz', icon: '🕌'),
      AchievementModel(id: 'quran_reader', title: 'Kuran Kaşifi', description: 'Kuran-ı Kerim okuma ekranını ziyaret ettiniz', icon: '📖'),
      AchievementModel(id: 'qibla_finder', title: 'Doğru Yön', description: 'Kıble pusulasını açıp yönünüzü buldunuz', icon: '🧭'),
      AchievementModel(id: 'night_prayer', title: 'Gece Nuru', description: 'Yatsı namazı vaktini tamamladınız', icon: '🌙'),
      AchievementModel(id: 'friday_prayer', title: 'Cuma Cemaati', description: 'Cuma gününü bereketli geçirdiniz', icon: '🤲'),
    ];

    // Namaz Serileri (Streak)
    for (var day in streakDays) {
      String icon = day >= 100 ? '👑' : (day >= 30 ? '🏅' : (day >= 7 ? '🎖️' : '🔥'));
      defaults.add(AchievementModel(
        id: 'streak_$day',
        title: '$day Günlük Seri',
        description: '$day gün üst üste namaz takip ettiniz',
        icon: icon,
      ));
    }

    // Zikirmatikte çekilen zikirler
    for (var count in dhikrCounts) {
      String icon = count >= 10000 ? '🌌' : (count >= 1000 ? '🏵️' : '📿');
      defaults.add(AchievementModel(
        id: 'dhikr_$count',
        title: count >= 1000 ? '${count ~/ 1000}B Zikir' : '$count Zikir',
        description: 'Zikirmatikte $count zikir çektiniz',
        icon: icon,
      ));
    }

    // Kuran Cüzleri (30 Cüz)
    for (int i = 1; i <= 30; i++) {
      defaults.add(AchievementModel(
        id: 'quran_juz_$i',
        title: '$i. Cüz',
        description: '$i. Cüz okumasını tamamladınız',
        icon: '📜',
      ));
    }

    // Özel Kuran Sureleri
    for (var surah in specialSurahs) {
      defaults.add(AchievementModel(
        id: 'surah_${surah.toLowerCase()}',
        title: '$surah Suresi',
        description: '$surah suresini okudunuz',
        icon: '🕊️',
      ));
    }

    for (var def in defaults) {
      if (!_box.containsKey(def.id)) {
        _box.put(def.id, def);
      } else {
         // Update icon/title in case of app update
         final existing = _box.get(def.id)!;
         existing.title = def.title;
         existing.description = def.description;
         existing.icon = def.icon;
         existing.save();
      }
    }
    achievements = _box.values.toList();
    notifyListeners();
  }

  // Zincirleme Görev Ağacı (Progressive Task Tree) için Getter'lar
  List<AchievementModel> get dhikrChain {
    return dhikrCounts.map((c) => _box.get('dhikr_$c')).whereType<AchievementModel>().toList();
  }

  List<AchievementModel> get streakChain {
    return streakDays.map((d) => _box.get('streak_$d')).whereType<AchievementModel>().toList();
  }

  List<AchievementModel> get quranJuzChain {
    return List.generate(30, (i) => i + 1).map((j) => _box.get('quran_juz_$j')).whereType<AchievementModel>().toList();
  }
  
  List<AchievementModel> get otherAchievements {
    final chainIds = {
      ...dhikrCounts.map((c) => 'dhikr_$c'),
      ...streakDays.map((d) => 'streak_$d'),
      ...List.generate(30, (i) => 'quran_juz_${i+1}')
    };
    return achievements.where((a) => !chainIds.contains(a.id) && !a.id.startsWith('hidden_')).toList();
  }

  void unlock(BuildContext context, String id) {
    if (!_box.isOpen) return;
    final item = _box.get(id);
    if (item != null && !item.isUnlocked) {
      item.isUnlocked = true;
      item.unlockedAtStr = DateTime.now().toString();
      item.save();
      achievements = _box.values.toList();
      notifyListeners();
      
      // Push progress to cloud
      ProgressSyncService().pushToCloud(this);

      if (context.mounted) {
        _showCelebrationDialog(context, item);
      }
    }
  }

  static Future<void> unlockBackground(String id) async {
    try {
      if (!Hive.isAdapterRegistered(10)) {
        Hive.registerAdapter(AchievementModelAdapter());
      }
      final box = await Hive.openBox<AchievementModel>('achievementsBox');
      final item = box.get(id);
      if (item != null && !item.isUnlocked) {
        item.isUnlocked = true;
        item.unlockedAtStr = DateTime.now().toString();
        await item.save();
      }
    } catch (_) {}
  }

  void _showCelebrationDialog(BuildContext context, AchievementModel item) {
    showDialog(
      context: context,
      builder: (ctx) {
        final themeProvider = ctx.watch<ThemeProvider>();
        return Dialog(
          backgroundColor: Colors.transparent,
          child: GlassCard(
            padding: const EdgeInsets.all(24),
            borderRadius: BorderRadius.circular(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Text(
                  '🎉 YENİ ROZET KAZANDINIZ! 🎉',
                  style: TextStyle(
                    color: themeProvider.accentColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 120,
                  width: 120,
                  child: Lottie.network(
                    'https://assets10.lottiefiles.com/packages/lf20_touohxv0.json',
                    repeat: false,
                    errorBuilder: (context, error, stackTrace) {
                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.8, end: 1.2),
                        duration: const Duration(milliseconds: 600),
                        builder: (context, val, child) {
                          return Transform.scale(
                            scale: val,
                            child: Center(
                              child: Text(item.icon, style: const TextStyle(fontSize: 64)),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${item.icon} ${item.title}',
                  style: TextStyle(
                    color: themeProvider.textPrimaryColor,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.description,
                  style: TextStyle(
                    color: themeProvider.textSecondaryColor,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeProvider.accentColor,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('HARİKA!', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

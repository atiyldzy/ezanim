import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/glass_card.dart';
import '../../../core/utils/navigation_utils.dart';
import '../providers/habit_provider.dart';
import '../models/habit_model.dart';
import '../../achievements/providers/achievements_provider.dart';
import '../../achievements/screens/achievements_screen.dart';

class HabitTrackerScreen extends StatelessWidget {
  const HabitTrackerScreen({super.key});

  void _onPrayerToggled(BuildContext context, HabitProvider habitProv, String slot) {
    habitProv.togglePrayer(slot);
    final achProv = context.read<AchievementsProvider>();
    achProv.unlock(context, 'first_step');
    if (habitProv.currentStreak >= 3) achProv.unlock(context, 'streak_3');
    if (habitProv.currentStreak >= 7) achProv.unlock(context, 'streak_7');
    if (habitProv.currentStreak >= 30) achProv.unlock(context, 'streak_30');
    if (slot == 'yatsi' && habitProv.isPrayerCompleted('yatsi')) {
      achProv.unlock(context, 'night_prayer');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitProvider>(
      builder: (context, habitProv, child) {
        final themeProvider = context.watch<ThemeProvider>();
        final today = habitProv.todayHabit ?? HabitModel(dateStr: '');
        final last7Days = habitProv.getLast7Days();
        final streak = habitProv.currentStreak;
        final weeklyRate = (habitProv.weeklyCompletionRate * 100).round();

        return Scaffold(
          body: Container(
            decoration: themeProvider.currentDecoration,
            child: SafeArea(
              child: Column(
                children: [
                  // App Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => NavigationUtils.safePop(context),
                          child: Icon(Icons.arrow_back_ios, color: themeProvider.textPrimaryColor),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Namaz Alışkanlığı & İstatistikler',
                            style: TextStyle(
                              color: themeProvider.textPrimaryColor,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Text('🏆', style: TextStyle(fontSize: 24)),
                          tooltip: 'Rozet Vitrini',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const AchievementsScreen()),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 8),

                          // Streak & Stats Header Card
                          GlassCard(
                            padding: const EdgeInsets.all(20),
                            borderRadius: BorderRadius.circular(22),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _StatBox(
                                  icon: '🔥',
                                  title: '$streak Gün',
                                  subtitle: 'Kesintisiz Seri',
                                  color: Colors.orangeAccent,
                                  themeProvider: themeProvider,
                                ),
                                Container(width: 1, height: 60, color: themeProvider.textSecondaryColor.withValues(alpha: 0.2)),
                                _StatBox(
                                  icon: '📊',
                                  title: '%$weeklyRate',
                                  subtitle: 'Haftalık Oran',
                                  color: themeProvider.accentColor,
                                  themeProvider: themeProvider,
                                ),
                                Container(width: 1, height: 60, color: themeProvider.textSecondaryColor.withValues(alpha: 0.2)),
                                _StatBox(
                                  icon: '✅',
                                  title: '${today.completedCount}/5',
                                  subtitle: 'Bugün Kılınan',
                                  color: Colors.greenAccent,
                                  themeProvider: themeProvider,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Today's Checkbuttons
                          Text(
                            '📌 Bugünün Vakitleri',
                            style: TextStyle(
                              color: themeProvider.textPrimaryColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          GlassCard(
                            padding: const EdgeInsets.all(12),
                            borderRadius: BorderRadius.circular(18),
                            child: Column(
                              children: [
                                _PrayerCheckTile(
                                  slotName: 'Sabah (İmsak)',
                                  isCompleted: today.imsak,
                                  onTap: () => _onPrayerToggled(context, habitProv, 'imsak'),
                                  themeProvider: themeProvider,
                                ),
                                _PrayerCheckTile(
                                  slotName: 'dhuhr'.tr(),
                                  isCompleted: today.ogle,
                                  onTap: () => _onPrayerToggled(context, habitProv, 'ogle'),
                                  themeProvider: themeProvider,
                                ),
                                _PrayerCheckTile(
                                  slotName: 'asr'.tr(),
                                  isCompleted: today.ikindi,
                                  onTap: () => _onPrayerToggled(context, habitProv, 'ikindi'),
                                  themeProvider: themeProvider,
                                ),
                                _PrayerCheckTile(
                                  slotName: 'maghrib'.tr(),
                                  isCompleted: today.aksam,
                                  onTap: () => _onPrayerToggled(context, habitProv, 'aksam'),
                                  themeProvider: themeProvider,
                                ),
                                _PrayerCheckTile(
                                  slotName: 'isha'.tr(),
                                  isCompleted: today.yatsi,
                                  onTap: () => _onPrayerToggled(context, habitProv, 'yatsi'),
                                  themeProvider: themeProvider,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Weekly Chart
                          Text(
                            '📅 Son 7 Günlük Performans',
                            style: TextStyle(
                              color: themeProvider.textPrimaryColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          GlassCard(
                            padding: const EdgeInsets.all(16),
                            borderRadius: BorderRadius.circular(18),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: last7Days.map((day) {
                                return _DayColumn(day: day, themeProvider: themeProvider);
                              }).toList(),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Open Achievements Button
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: themeProvider.accentColor.withValues(alpha: 0.2),
                              foregroundColor: themeProvider.accentColor,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(color: themeProvider.accentColor),
                              ),
                            ),
                            icon: const Text('🏆', style: TextStyle(fontSize: 20)),
                            label: const Text(
                              'Başarılar & Rozet Vitrinini İncele',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const AchievementsScreen()),
                              );
                            },
                          ),

                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatBox extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final Color color;
  final ThemeProvider themeProvider;

  const _StatBox({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.themeProvider,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 26)),
        const SizedBox(height: 4),
        Text(title, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(subtitle, style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 11)),
      ],
    );
  }
}

class _PrayerCheckTile extends StatelessWidget {
  final String slotName;
  final bool isCompleted;
  final VoidCallback onTap;
  final ThemeProvider themeProvider;

  const _PrayerCheckTile({
    required this.slotName,
    required this.isCompleted,
    required this.onTap,
    required this.themeProvider,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isCompleted
              ? themeProvider.accentColor.withValues(alpha: 0.2)
              : themeProvider.textPrimaryColor.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isCompleted ? themeProvider.accentColor : themeProvider.textSecondaryColor.withValues(alpha: 0.2),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              slotName,
              style: TextStyle(
                color: isCompleted ? themeProvider.accentColor : themeProvider.textPrimaryColor,
                fontSize: 15,
                fontWeight: isCompleted ? FontWeight.bold : FontWeight.w500,
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: isCompleted ? themeProvider.accentColor : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isCompleted ? themeProvider.accentColor : themeProvider.textSecondaryColor,
                  width: 2,
                ),
              ),
              child: isCompleted
                  ? const Icon(Icons.check, color: Colors.white, size: 18)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _DayColumn extends StatelessWidget {
  final HabitModel day;
  final ThemeProvider themeProvider;

  const _DayColumn({required this.day, required this.themeProvider});

  String _getShortDay(String dateStr) {
    if (dateStr.isEmpty) return '-';
    try {
      final parts = dateStr.split('-');
      if (parts.length == 3) {
        final dt = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
        const days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
        return days[dt.weekday - 1];
      }
    } catch (_) {}
    return '-';
  }

  @override
  Widget build(BuildContext context) {
    final count = day.completedCount;
    final pct = count / 5.0;
    final shortDay = _getShortDay(day.dateStr);

    return Column(
      children: [
        Text('$count/5', style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 11)),
        const SizedBox(height: 6),
        Container(
          width: 24,
          height: 90,
          decoration: BoxDecoration(
            color: themeProvider.textPrimaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.bottomCenter,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 24,
            height: 90 * pct,
            decoration: BoxDecoration(
              color: count == 5 ? Colors.greenAccent : (count > 0 ? themeProvider.accentColor : Colors.transparent),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(shortDay, style: TextStyle(color: themeProvider.textPrimaryColor, fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

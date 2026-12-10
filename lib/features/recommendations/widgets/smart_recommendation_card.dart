import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/prayer_provider.dart';
import '../../../core/theme/glass_card.dart';
import '../../habit_tracker/providers/habit_provider.dart';
import '../providers/recommendation_provider.dart';

class SmartRecommendationCard extends StatelessWidget {
  const SmartRecommendationCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer3<RecommendationProvider, PrayerProvider, HabitProvider>(
      builder: (context, recProv, prayerProv, habitProv, child) {
        final themeProvider = context.watch<ThemeProvider>();
        
        // Find current slot and whether it is completed
        final currentSlot = prayerProv.nextPrayerSlot; // or active slot
        bool isCompleted = false;
        final today = habitProv.todayHabit;
        if (today != null && currentSlot.isNotEmpty) {
          final slotLower = currentSlot.toLowerCase();
          if (slotLower.contains('sabah') || slotLower.contains('imsak')) {
            isCompleted = today.imsak;
          } else if (slotLower.contains('öğle') || slotLower.contains('ogle')) {
            isCompleted = today.ogle;
          } else if (slotLower.contains('ikindi')) {
            isCompleted = today.ikindi;
          } else if (slotLower.contains('akşam') || slotLower.contains('aksam')) {
            isCompleted = today.aksam;
          } else if (slotLower.contains('yatsı') || slotLower.contains('yatsi')) {
            isCompleted = today.yatsi;
          }
        }

        final suggestion = recProv.getSuggestion(
          currentSlot: currentSlot,
          isCompleted: isCompleted,
        );

        return GlassCard(
          padding: const EdgeInsets.all(16),
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Header Bar
              Row(
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: themeProvider.accentColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: themeProvider.accentColor.withValues(alpha: 0.6), width: 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(suggestion.icon, style: const TextStyle(fontSize: 14)),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              suggestion.category,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: themeProvider.accentColor,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: '“${suggestion.text}” — ${suggestion.source}'));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('copied'.tr()),
                          backgroundColor: themeProvider.accentColor,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Row(
                        children: [
                          Icon(Icons.copy, size: 16, color: themeProvider.textSecondaryColor),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () {
                      recProv.nextSuggestion();
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Row(
                        children: [
                          Text(
                            'Değiştir',
                            style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 11),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.refresh, size: 16, color: themeProvider.textSecondaryColor),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Animated Quote Content
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                transitionBuilder: (child, animation) {
                  return FadeTransition(opacity: animation, child: child);
                },
                child: Column(
                  key: ValueKey<String>(suggestion.text),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '“${suggestion.text}”',
                      style: TextStyle(
                        color: themeProvider.textPrimaryColor,
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '— ${suggestion.source}',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: themeProvider.textSecondaryColor.withValues(alpha: 0.8),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

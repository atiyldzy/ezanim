import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/glass_card.dart';
import '../../../core/utils/navigation_utils.dart';
import '../providers/achievements_provider.dart';
import '../models/achievement_model.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AchievementsProvider>(
      builder: (context, achProv, child) {
        final themeProvider = context.watch<ThemeProvider>();
        final list = achProv.achievements;
        final unlockedCount = list.where((a) => a.isUnlocked).length;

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
                            'Görevler & Rozetler',
                            style: TextStyle(
                              color: themeProvider.textPrimaryColor,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: themeProvider.accentColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: themeProvider.accentColor),
                          ),
                          child: Text(
                            '$unlockedCount/${list.length}',
                            style: TextStyle(color: themeProvider.accentColor, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Intro description
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                    child: GlassCard(
                      padding: const EdgeInsets.all(14),
                      borderRadius: BorderRadius.circular(16),
                      child: Row(
                        children: [
                          const Text('🗺️', style: TextStyle(fontSize: 28)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'İlerleme ağacında görevleri sırasıyla tamamlayın ve yeni rozetlerin kilidini açın!',
                              style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Progress Trees
                  Expanded(
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      children: [
                        _buildProgressTree('📿 Zikir İlerlemesi', achProv.dhikrChain, themeProvider),
                        const SizedBox(height: 16),
                        _buildProgressTree('🔥 Namaz Serisi', achProv.streakChain, themeProvider),
                        const SizedBox(height: 16),
                        _buildProgressTree('📜 Kuran Hatmi', achProv.quranJuzChain, themeProvider),
                        const SizedBox(height: 16),
                        _buildProgressTree('✨ Özel Rozetler', achProv.otherAchievements, themeProvider, isProgressive: false),
                        const SizedBox(height: 32),
                      ],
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

  Widget _buildProgressTree(String title, List<AchievementModel> chain, ThemeProvider themeProvider, {bool isProgressive = true}) {
    if (chain.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
          child: Text(
            title,
            style: TextStyle(
              color: themeProvider.textPrimaryColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(
          height: 160,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: chain.length,
            itemBuilder: (context, index) {
              final item = chain[index];
              // In progressive mode, if previous item is locked, hide this one or show as mystery
              bool isVisible = true;
              if (isProgressive && index > 0) {
                final prevItem = chain[index - 1];
                if (!prevItem.isUnlocked) {
                  isVisible = false;
                }
              }

              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: isVisible 
                    ? SizedBox(width: 130, child: _BadgeCard(item: item, themeProvider: themeProvider))
                    : SizedBox(width: 130, child: _LockedMysteryCard(themeProvider: themeProvider)),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _LockedMysteryCard extends StatelessWidget {
  final ThemeProvider themeProvider;
  const _LockedMysteryCard({required this.themeProvider});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      borderRadius: BorderRadius.circular(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.lock_outline, color: Colors.grey, size: 28),
          ),
          const SizedBox(height: 10),
          Text(
            'Kilitli',
            style: TextStyle(
              color: themeProvider.textSecondaryColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Önceki görevi tamamlayın',
            style: TextStyle(
              color: themeProvider.textSecondaryColor.withValues(alpha: 0.5),
              fontSize: 10,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _BadgeCard extends StatelessWidget {
  final AchievementModel item;
  final ThemeProvider themeProvider;

  const _BadgeCard({required this.item, required this.themeProvider});

  @override
  Widget build(BuildContext context) {
    final bool unlocked = item.isUnlocked;
    return Container(
      decoration: unlocked
          ? BoxDecoration(
              color: themeProvider.accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: themeProvider.accentColor, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: themeProvider.accentColor.withValues(alpha: 0.2),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
            )
          : null,
      child: GlassCard(
        padding: const EdgeInsets.all(12),
        borderRadius: BorderRadius.circular(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.topRight,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: unlocked
                        ? themeProvider.accentColor.withValues(alpha: 0.25)
                        : Colors.white.withValues(alpha: 0.05),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    item.icon,
                    style: TextStyle(fontSize: 26, color: unlocked ? null : Colors.grey),
                  ),
                ),
                if (!unlocked)
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                    child: const Icon(Icons.lock, color: Colors.white70, size: 12),
                  ),
                if (unlocked)
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(color: Colors.greenAccent, shape: BoxShape.circle),
                    child: const Icon(Icons.check, color: Colors.black, size: 12),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.title,
              style: TextStyle(
                color: unlocked ? themeProvider.textPrimaryColor : themeProvider.textSecondaryColor,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Text(
                item.description,
                style: TextStyle(
                  color: unlocked ? themeProvider.textSecondaryColor : themeProvider.textSecondaryColor.withValues(alpha: 0.5),
                  fontSize: 10,
                ),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


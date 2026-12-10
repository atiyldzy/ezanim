import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/quran_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/glass_card.dart';
import '../../../core/models/quran_data.dart';
import 'quran_reader_screen.dart';
import '../../../core/utils/navigation_utils.dart';
import '../../../core/services/ad_service.dart';


class SurahListScreen extends StatefulWidget {
  const SurahListScreen({super.key});

  @override
  State<SurahListScreen> createState() => _SurahListScreenState();
}

class _SurahListScreenState extends State<SurahListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QuranProvider>().loadSurahs();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Scaffold(
          body: Container(
            decoration: themeProvider.currentDecoration,
            child: SafeArea(
              child: Column(
                children: [
                  // Header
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
                            'Kuran-ı Kerim',
                            style: TextStyle(
                              color: themeProvider.textPrimaryColor,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Icon(Icons.bookmark, color: AppColors.accentGlowAmber),
                      ],
                    ),
                  ),

                  // Last Read Resume Card
                  Consumer<QuranProvider>(
                    builder: (context, quranProvider, child) {
                      String surahName = 'Fatiha';
                      try {
                        surahName = QuranData.surahList.firstWhere(
                          (s) => s['id'] == quranProvider.lastReadSurah,
                          orElse: () => {'nameTurkish': 'Fatiha'}
                        )['nameTurkish'] as String;
                      } catch (_) {}
                      
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => QuranReaderScreen(
                                  surahId: quranProvider.lastReadSurah,
                                  initialAyah: quranProvider.lastReadAyah,
                                ),
                              ),
                            );
                          },
                          child: GlassCard(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            borderRadius: BorderRadius.circular(16),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.accentGlowAmber.withValues(alpha: 0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.bookmark, color: AppColors.accentGlowAmber, size: 24),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Kaldığın yerden devam et',
                                          style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12)),
                                      const SizedBox(height: 4),
                                      Text('$surahName · ${quranProvider.lastReadAyah}. Ayet',
                                          style: TextStyle(
                                              color: themeProvider.textPrimaryColor,
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                ),
                                Icon(Icons.play_circle_filled,
                                    color: themeProvider.accentColor, size: 32),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                  ),

                  const SizedBox(height: 16),

                  // Search Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => context.read<QuranProvider>().searchSurah(value),
                      style: TextStyle(color: themeProvider.textPrimaryColor),
                      decoration: InputDecoration(
                        hintText: 'Sure adı, numarası veya sayfa ara...',
                        hintStyle: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 14),
                        prefixIcon: Icon(Icons.search, color: themeProvider.textSecondaryColor),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? GestureDetector(
                                onTap: () {
                                  _searchController.clear();
                                  context.read<QuranProvider>().searchSurah('');
                                },
                                child: Icon(Icons.clear, color: themeProvider.textSecondaryColor),
                              )
                            : null,
                        filled: true,
                        fillColor: themeProvider.isLightMode
                            ? Colors.black.withValues(alpha: 0.05)
                            : Colors.white.withValues(alpha: 0.07),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Tab Bar (114 Sure | 30 Cüz | Favoriler)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: themeProvider.isLightMode
                            ? Colors.black.withValues(alpha: 0.05)
                            : Colors.white.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        indicator: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: themeProvider.accentColor,
                        ),
                        labelColor: Colors.black87,
                        unselectedLabelColor: themeProvider.textSecondaryColor,
                        dividerColor: Colors.transparent,
                        tabs: const [
                          Tab(text: '114 Sure'),
                          Tab(text: '30 Cüz'),
                          Tab(text: 'Favoriler'),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Tab Content
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _SurahListTab(),
                        _JuzListTab(),
                        _FavoriteSurahsTab(),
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
}

class _SurahListTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return Consumer<QuranProvider>(
      builder: (context, provider, child) {
        final surahs = provider.filteredSurahs.isEmpty
            ? QuranData.surahList
            : provider.filteredSurahs;

        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          physics: const BouncingScrollPhysics(),
          itemCount: surahs.length,
          separatorBuilder: (_, __) => Divider(
            color: themeProvider.textSecondaryColor.withValues(alpha: 0.15),
            height: 1,
          ),
          itemBuilder: (context, index) {
            final surah = surahs[index];
            Widget item = Material(
              color: Colors.transparent,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
                leading: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.accentGlowAmber.withValues(alpha: 0.5), width: 1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${surah['id']}',
                    style: const TextStyle(
                        color: AppColors.accentGlowAmber,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(
                  surah['nameTurkish'] as String,
                  style: TextStyle(
                      color: themeProvider.textPrimaryColor, fontWeight: FontWeight.w600, fontSize: 15),
                ),
                subtitle: Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: themeProvider.textPrimaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        surah['revelationType'] as String,
                        style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 11),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '${surah['totalAyahs']} Ayet',
                        style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () {
                        provider.toggleSurahBookmark(surah['id'] as int);
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(right: 12.0),
                        child: Icon(
                          provider.bookmarkedSurahs.contains(surah['id']) ? Icons.favorite : Icons.favorite_border,
                          color: provider.bookmarkedSurahs.contains(surah['id']) ? Colors.redAccent : themeProvider.textSecondaryColor,
                        ),
                      ),
                    ),
                    Text(
                      surah['nameArabic'] as String,
                      style: TextStyle(
                          color: themeProvider.textPrimaryColor,
                          fontSize: 20,
                          fontFamily: 'Scheherazade'),
                    ),
                  ],
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuranReaderScreen(surahId: surah['id'] as int),
                    ),
                  );
                },
              ),
            );
            
            if (index > 0 && index % 10 == 0) {
              return Column(
                children: [
                  const AdBannerWidget(),
                  const SizedBox(height: 8),
                  item,
                ],
              );
            }
            return item;
          },
        );
      },
    );
  }
}

const Map<int, Map<String, int>> juzStarts = {
  1: {'surah': 1, 'ayah': 1},
  2: {'surah': 2, 'ayah': 142},
  3: {'surah': 2, 'ayah': 253},
  4: {'surah': 3, 'ayah': 93},
  5: {'surah': 4, 'ayah': 24},
  6: {'surah': 4, 'ayah': 148},
  7: {'surah': 5, 'ayah': 82},
  8: {'surah': 6, 'ayah': 111},
  9: {'surah': 7, 'ayah': 88},
  10: {'surah': 8, 'ayah': 41},
  11: {'surah': 9, 'ayah': 93},
  12: {'surah': 11, 'ayah': 6},
  13: {'surah': 12, 'ayah': 53},
  14: {'surah': 15, 'ayah': 1},
  15: {'surah': 17, 'ayah': 1},
  16: {'surah': 18, 'ayah': 75},
  17: {'surah': 21, 'ayah': 1},
  18: {'surah': 23, 'ayah': 1},
  19: {'surah': 25, 'ayah': 21},
  20: {'surah': 27, 'ayah': 56},
  21: {'surah': 29, 'ayah': 46},
  22: {'surah': 33, 'ayah': 31},
  23: {'surah': 36, 'ayah': 28},
  24: {'surah': 39, 'ayah': 32},
  25: {'surah': 41, 'ayah': 47},
  26: {'surah': 46, 'ayah': 1},
  27: {'surah': 51, 'ayah': 31},
  28: {'surah': 58, 'ayah': 1},
  29: {'surah': 67, 'ayah': 1},
  30: {'surah': 78, 'ayah': 1},
};

class _JuzListTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      physics: const BouncingScrollPhysics(),
      itemCount: 30,
      itemBuilder: (context, index) {
        Widget item = Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: () {
                final juz = index + 1;
                final start = juzStarts[juz];
                if (start != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuranReaderScreen(
                        surahId: start['surah']!,
                        initialAyah: start['ayah']!,
                      ),
                    ),
                  );
                }
              },
              child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: themeProvider.accentColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                        color: themeProvider.accentColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 18),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${index + 1}. Cüz',
                        style: TextStyle(
                            color: themeProvider.textPrimaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Sure ve ayet bilgileri',
                        style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: themeProvider.textSecondaryColor),
              ],
            ),
          ),
          ),
        );
        
        if (index > 0 && index % 10 == 0) {
          return Column(
            children: [
              const AdBannerWidget(),
              item,
            ],
          );
        }
        return item;
      },
    );
  }
}

class _FavoriteSurahsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return Consumer<QuranProvider>(
      builder: (context, provider, child) {
        final favIds = provider.bookmarkedSurahs;
        if (favIds.isEmpty) {
          return Center(
            child: Text(
              'Henüz favori sureniz bulunmuyor.\nSurelerin yanındaki kalp simgesine dokunarak favorilerinize ekleyebilirsiniz.',
              textAlign: TextAlign.center,
              style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 14),
            ),
          );
        }

        final surahs = QuranData.surahList.where((s) => favIds.contains(s['id'])).toList();

        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          physics: const BouncingScrollPhysics(),
          itemCount: surahs.length,
          separatorBuilder: (_, __) => Divider(
            color: themeProvider.textSecondaryColor.withValues(alpha: 0.15),
            height: 1,
          ),
          itemBuilder: (context, index) {
            final surah = surahs[index];
            final surahId = surah['id'] as int;
            return Material(
              color: Colors.transparent,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
                leading: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.accentGlowAmber.withValues(alpha: 0.5), width: 1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    surahId.toString(),
                    style: const TextStyle(color: AppColors.accentGlowAmber, fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(surah['nameTurkish'] as String, style: TextStyle(color: themeProvider.textPrimaryColor, fontWeight: FontWeight.bold)),
                subtitle: Text('${surah['nameArabic']} • ${surah['totalAyahs']} Ayet',
                    style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () {
                        provider.toggleSurahBookmark(surahId);
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Icon(
                          Icons.favorite,
                          color: Colors.redAccent,
                        ),
                      ),
                    ),
                    Icon(Icons.chevron_right, color: themeProvider.textSecondaryColor),
                  ],
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuranReaderScreen(surahId: surahId),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/quran_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/glass_card.dart';
import '../../../core/utils/navigation_utils.dart';
import '../../../core/services/ad_service.dart';
import '../../achievements/providers/achievements_provider.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

class QuranReaderScreen extends StatefulWidget {
  final int surahId;
  final int? initialAyah;
  const QuranReaderScreen({super.key, required this.surahId, this.initialAyah});

  @override
  State<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends State<QuranReaderScreen> {
  final ItemScrollController _itemScrollController = ItemScrollController();
  final ItemPositionsListener _itemPositionsListener = ItemPositionsListener.create();
  bool _showFontControls = false;
  late QuranProvider _quranProvider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _quranProvider = context.read<QuranProvider>();
      try {
        context.read<AchievementsProvider>().unlock(context, 'quran_reader');
      } catch (_) {}
      final provider = _quranProvider;
      await provider.loadAyahs(widget.surahId);
      if (widget.initialAyah != null && mounted) {
        // Find the index (ayah ID - 1 usually, but let's calculate based on provider's jumpToAyah logic)
        final index = (widget.initialAyah! - 1).clamp(0, provider.currentAyahCount - 1);
        provider.jumpToAyah(widget.initialAyah!);
        
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted && _itemScrollController.isAttached) {
            _itemScrollController.jumpTo(index: index);
          }
        });
      }
    });
  }

  @override
  void dispose() {
    try {
      final positions = _itemPositionsListener.itemPositions.value;
      if (positions.isNotEmpty) {
        int visibleIndex = 0;
        double minEdge = 1.0;
        for (var pos in positions) {
          if (pos.itemLeadingEdge < minEdge && pos.itemTrailingEdge > 0) {
            minEdge = pos.itemLeadingEdge;
            visibleIndex = pos.index;
          }
        }
        _quranProvider.saveLastReadPosition(widget.surahId, visibleIndex + 1);
      }
    } catch (e) {
      debugPrint('Save last read position error: $e');
    }

    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Okuma tamamlandı. (Test: Geçiş Reklamı)'),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (_) {}
    
    AdService.showInterstitialAd(context);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QuranProvider>(
      builder: (context, provider, child) {
        final themeProvider = context.watch<ThemeProvider>();
        return Scaffold(
          body: Container(
            decoration: themeProvider.currentDecoration,
            child: SafeArea(
              child: Column(
                children: [
                  // App Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 12.0),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            provider.stopAudio();
                            NavigationUtils.safePop(context);
                          },
                          child: Icon(Icons.arrow_back_ios,
                              color: themeProvider.textPrimaryColor),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                provider.currentSurahName.isNotEmpty
                                    ? provider.currentSurahName
                                    : 'Sure ${widget.surahId}',
                                style: TextStyle(
                                    color: themeProvider.textPrimaryColor,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold),
                              ),
                              Text(
                                '${provider.currentAyahIndex + 1} / ${provider.currentAyahCount} Ayet',
                                style: TextStyle(
                                    color: themeProvider.textSecondaryColor, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setState(
                              () => _showFontControls = !_showFontControls),
                          child: Icon(Icons.text_fields,
                              color: themeProvider.textPrimaryColor),
                        ),
                      ],
                    ),
                  ),

                  // Font Size Controls
                  if (_showFontControls)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: GlassCard(
                        padding: const EdgeInsets.all(12),
                        borderRadius: BorderRadius.circular(14),
                        child: Column(
                          children: [
                            _FontSlider(
                              label: 'Arapça Metin',
                              value: provider.fontSizeArabic,
                              min: 18,
                              max: 40,
                              onChanged: (v) =>
                                  provider.setArabicFontSize(v),
                            ),
                            const SizedBox(height: 8),
                            _FontSlider(
                              label: 'Meal Metin',
                              value: provider.fontSizeTurkish,
                              min: 12,
                              max: 24,
                              onChanged: (v) =>
                                  provider.setTurkishFontSize(v),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Audio Control Panel
                  _buildAudioControlBar(context, provider, themeProvider),

                  // Quick Jump to Ayah
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 4.0),
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      borderRadius: BorderRadius.circular(12),
                      child: Row(
                        children: [
                          Icon(Icons.flash_on,
                              color: themeProvider.accentColor, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Hızlı Ayet Geçişi:',
                            style:
                                TextStyle(color: themeProvider.textSecondaryColor, fontSize: 13),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              keyboardType: TextInputType.number,
                              style: TextStyle(
                                  color: themeProvider.textPrimaryColor, fontSize: 13),
                              textAlign: TextAlign.center,
                              decoration: InputDecoration(
                                isDense: true,
                                hintText: 'Ayet No...',
                                hintStyle: TextStyle(
                                    color: themeProvider.textSecondaryColor.withValues(alpha: 0.5), fontSize: 12),
                                border: InputBorder.none,
                              ),
                              onSubmitted: (val) {
                                final n = int.tryParse(val);
                                if (n != null) {
                                  provider.jumpToAyah(n);
                                  final idx = (n - 1).clamp(0, provider.currentAyahCount - 1);
                                  if (_itemScrollController.isAttached) {
                                    _itemScrollController.scrollTo(
                                      index: idx,
                                      duration: const Duration(milliseconds: 300),
                                    );
                                  }
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Ayah List
                  Expanded(
                    child: provider.currentAyahCount == 0
                        ? Center(
                            child: CircularProgressIndicator(
                                color: themeProvider.accentColor))
                        : ScrollablePositionedList.builder(
                            itemScrollController: _itemScrollController,
                            itemPositionsListener: _itemPositionsListener,
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 4),
                            itemCount: provider.currentAyahCount,
                            itemBuilder: (context, index) {
                              final isActive = index == provider.currentAyahIndex;
                              return _AyahCard(
                                index: index,
                                arabic:
                                    provider.getArabicText(index),
                                turkish:
                                    provider.getTurkishText(index),
                                arabicFontSize: provider.fontSizeArabic,
                                turkishFontSize: provider.fontSizeTurkish,
                                isActive: isActive,
                                isBookmarked: provider.isAyahBookmarked(index),
                                isPlayingThis: isActive && provider.isPlaying,
                                onPlay: () {
                                  if (isActive && provider.isPlaying) {
                                    provider.togglePlayPause();
                                  } else {
                                    provider.playAyah(index);
                                  }
                                },
                                onBookmark: () =>
                                    provider.toggleBookmarkByIndex(index),
                                onShare: () {
                                  final text =
                                      '${provider.getArabicText(index)}\n\n${provider.getTurkishText(index)}';
                                  Clipboard.setData(ClipboardData(text: text));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text('copied'.tr())),
                                  );
                                },
                              );
                            },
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

  Widget _buildAudioControlBar(BuildContext context, QuranProvider provider, ThemeProvider themeProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        borderRadius: BorderRadius.circular(16),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              IconButton(
                icon: Icon(
                  provider.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                  color: themeProvider.accentColor,
                  size: 34,
                ),
                onPressed: () => provider.togglePlayPause(),
              ),
              if (provider.isPlaying)
                IconButton(
                  icon: const Icon(Icons.stop, color: Colors.redAccent, size: 26),
                  onPressed: () => provider.stopAudio(),
                ),
              const SizedBox(width: 4),
              SizedBox(
                width: 180,
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: provider.selectedReciter,
                    dropdownColor: const Color(0xFF1E293B),
                    icon: Icon(Icons.arrow_drop_down, color: themeProvider.textPrimaryColor),
                    style: TextStyle(color: themeProvider.textPrimaryColor, fontSize: 13),
                    isExpanded: true,
                    onChanged: (val) {
                      if (val != null) provider.setReciter(val);
                    },
                    items: QuranProvider.reciters.entries.map((e) {
                      return DropdownMenuItem<String>(
                        value: e.key,
                        child: Text(e.value, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: themeProvider.accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<double>(
                    value: provider.playbackSpeed,
                    dropdownColor: const Color(0xFF1E293B),
                    icon: Icon(Icons.speed, color: themeProvider.accentColor, size: 16),
                    style: TextStyle(color: themeProvider.accentColor, fontSize: 12, fontWeight: FontWeight.bold),
                    onChanged: (val) {
                      if (val != null) provider.setPlaybackSpeed(val);
                    },
                    items: QuranProvider.speeds.map((s) {
                      return DropdownMenuItem<double>(
                        value: s,
                        child: Text('${s}x'),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AyahCard extends StatelessWidget {
  final int index;
  final String arabic;
  final String turkish;
  final double arabicFontSize;
  final double turkishFontSize;
  final bool isActive;
  final bool isBookmarked;
  final bool isPlayingThis;
  final VoidCallback onPlay;
  final VoidCallback onBookmark;
  final VoidCallback onShare;

  const _AyahCard({
    required this.index,
    required this.arabic,
    required this.turkish,
    required this.arabicFontSize,
    required this.turkishFontSize,
    required this.isActive,
    required this.isBookmarked,
    required this.isPlayingThis,
    required this.onPlay,
    required this.onBookmark,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: isActive
          ? BoxDecoration(
              color: themeProvider.accentColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: themeProvider.accentColor, width: 1.5),
            )
          : null,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Ayah Number & Actions
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isActive
                        ? themeProvider.accentColor.withValues(alpha: 0.3)
                        : themeProvider.textPrimaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                        color: isActive
                            ? themeProvider.accentColor
                            : themeProvider.textSecondaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: onPlay,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Icon(
                          isPlayingThis ? Icons.pause_circle_filled : Icons.play_circle_fill,
                          color: isPlayingThis ? themeProvider.accentColor : themeProvider.textSecondaryColor,
                          size: 24,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: onBookmark,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: Icon(
                          isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                          color: isBookmarked
                              ? themeProvider.accentColor
                              : themeProvider.textSecondaryColor,
                          size: 20,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: onShare,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 4.0),
                        child: Icon(Icons.share, color: themeProvider.textSecondaryColor, size: 20),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Arabic Text (RTL)
            Directionality(
              textDirection: ui.TextDirection.rtl,
              child: Text(
                arabic.isNotEmpty ? arabic : '﴿ بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ ﴾',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: isActive ? themeProvider.accentColor : themeProvider.textPrimaryColor,
                  fontSize: arabicFontSize,
                  height: 2.0,
                  fontFamily: 'Scheherazade',
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Divider
            Divider(color: themeProvider.textPrimaryColor.withValues(alpha: 0.1), height: 1),

            const SizedBox(height: 12),

            // Turkish Meal (Sade Turkish meal without Diyanet prefix)
            Text(
              turkish.isNotEmpty
                  ? turkish
                  : 'Meal bilgisi yükleniyor...',
              style: TextStyle(
                color: themeProvider.textSecondaryColor,
                fontSize: turkishFontSize,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _FontSlider extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  const _FontSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return Row(
      children: [
        Text(label, style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12)),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(
              activeTrackColor: themeProvider.accentColor,
              inactiveTrackColor: themeProvider.textSecondaryColor.withValues(alpha: 0.2),
              thumbColor: themeProvider.accentColor,
              overlayColor: themeProvider.accentColor.withValues(alpha: 0.2),
            ),
            child: Slider(value: value, min: min, max: max, onChanged: onChanged),
          ),
        ),
        Text('${value.round()}', style: TextStyle(color: themeProvider.textPrimaryColor, fontSize: 12)),
      ],
    );
  }
}

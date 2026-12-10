import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/prayer_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/glass_card.dart';
import '../../../core/services/notification/adhan_sound_library.dart';
import '../../../core/services/notification/notification_service.dart';
import '../../../core/utils/navigation_utils.dart';


class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  final _settingsBox = Hive.box('settingsBox');
  final AudioPlayer _previewPlayer = AudioPlayer();

  // Per-prayer toggles
  late Map<String, bool> _enabledMap;
  // Global sound selection
  late String _selectedSoundId;
  // Global early-warning minutes
  late int _earlyWarningMins;
  late bool _ongoingNotifEnabled;

  static const _prayerKeys = [
    'imsak', 'gunes', 'ogle', 'ikindi', 'aksam', 'yatsi'
  ];
  static const _prayerLabels = {
    'imsak':  '🌙 İmsak',
    'gunes':  '🌅 Güneş',
    'ogle':   '☀️ Öğle',
    'ikindi': '🌤️ İkindi',
    'aksam':  '🌆 Akşam',
    'yatsi':  '🌃 Yatsı',
  };

  @override
  void initState() {
    super.initState();
    _selectedSoundId = _settingsBox.get('notifSoundId', defaultValue: 'silent') as String;
    _earlyWarningMins = _settingsBox.get('earlyWarningMins', defaultValue: 0) as int;
    _ongoingNotifEnabled = _settingsBox.get('ongoingNotifEnabled', defaultValue: false) as bool;
    _enabledMap = {
      for (final k in _prayerKeys)
        k: _settingsBox.get('notif_enabled_$k', defaultValue: true) as bool,
    };
  }

  @override
  void dispose() {
    _previewPlayer.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // 1. Persist settings
    await _settingsBox.put('notifSoundId', _selectedSoundId);
    await _settingsBox.put('earlyWarningMins', _earlyWarningMins);
    await _settingsBox.put('ongoingNotifEnabled', _ongoingNotifEnabled);
    for (final k in _prayerKeys) {
      await _settingsBox.put('notif_enabled_$k', _enabledMap[k]);
    }

    // 2. Reschedule all notifications with new settings
    try {
      if (!mounted) return;
      final prayerProvider = context.read<PrayerProvider>();
      if (prayerProvider.todayTimes != null) {
        await NotificationService().scheduleFromSettings(prayerProvider.todayTimes!);
        // Force update ongoing notification
        String fmt(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
        final timesMap = {
          'imsak': fmt(prayerProvider.todayTimes!.imsak),
          'sabah': fmt(prayerProvider.todayTimes!.fajr),
          'gunes': fmt(prayerProvider.todayTimes!.sunrise),
          'ogle': fmt(prayerProvider.todayTimes!.dhuhr),
          'ikindi': fmt(prayerProvider.todayTimes!.asr),
          'aksam': fmt(prayerProvider.todayTimes!.maghrib),
          'yatsi': fmt(prayerProvider.todayTimes!.isha),
        };

        NotificationService().showOngoingNotification(
          nextPrayer: prayerProvider.nextPrayerSlot,
          targetTime: prayerProvider.activePrayerSlot == 'isha'.tr() && prayerProvider.nextPrayerSlot.contains('imsak'.tr())
            ? prayerProvider.todayTimes!.imsak.add(const Duration(days: 1))
            : prayerProvider.todayTimes!.timeForPrayer(prayerProvider.nextPrayerSlot.toLowerCase().replaceAll('öğle', 'dhuhr').replaceAll('ikindi', 'asr').replaceAll('akşam', 'maghrib').replaceAll('yatsı', 'isha').replaceAll('güneş', 'sunrise')) ?? DateTime.now(),
          location: prayerProvider.currentCity,
          times: timesMap,
        );
      }
    } catch (e) {
      debugPrint('Could not reschedule notifications: $e');
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green.withValues(alpha: 0.85),
          content: const Text('Bildirim ayarları kaydedildi ve yeniden programlandı ✓',
              style: TextStyle(color: Colors.white)),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  Future<void> _previewSound(String soundId) async {
    final asset = AdhanSoundLibrary.assetById(soundId);
    if (asset.isEmpty) return;
    try {
      await _previewPlayer.stop();
      await _previewPlayer.setAsset(asset);
      await _previewPlayer.play();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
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
                      onTap: () => NavigationUtils.safePop(context),
                      child: Icon(Icons.arrow_back_ios,
                          color: themeProvider.textPrimaryColor),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'settings_notif'.tr(),
                        style: TextStyle(
                            color: themeProvider.textPrimaryColor,
                            fontSize: 20,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    GestureDetector(
                      onTap: _save,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.accentGlowCyan.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.accentGlowCyan),
                        ),
                        child: Text('save'.tr(),
                            style: TextStyle(
                                color: AppColors.accentGlowCyan,
                                fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ── Ezan Sesi Seçimi ───────────────────────────────
                      _SectionHeader(title: '🔊 Ezan Sesi'),
                      const SizedBox(height: 8),
                      GlassCard(
                        padding: const EdgeInsets.all(12),
                        borderRadius: BorderRadius.circular(18),
                        child: Column(
                          children: AdhanSoundLibrary.options
                              .map((opt) => _SoundOptionTile(
                                    id: opt['id']!,
                                    label: opt['label']!,
                                    isSelected: _selectedSoundId == opt['id'],
                                    onSelect: () => setState(
                                        () => _selectedSoundId = opt['id']!),
                                    onPreview: () => _previewSound(opt['id']!),
                                  ))
                              .toList(),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── Erken Uyarı ────────────────────────────────────
                      _SectionHeader(title: '⏰ Erken Uyarı'),
                      const SizedBox(height: 8),
                      GlassCard(
                        padding: const EdgeInsets.all(16),
                        borderRadius: BorderRadius.circular(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Namaz vaktinden kaç dakika önce bildirim alayım?',
                              style: TextStyle(
                                  color: themeProvider.textSecondaryColor, fontSize: 13),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [0, 10, 15, 30].map((mins) {
                                final isSelected = _earlyWarningMins == mins;
                                return GestureDetector(
                                  onTap: () =>
                                      setState(() => _earlyWarningMins = mins),
                                  child: AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.accentGlowAmber
                                              .withValues(alpha: 0.25)
                                          : themeProvider.isLightMode ? Colors.black.withValues(alpha: 0.06) : Colors.white.withValues(alpha: 0.06),
                                      borderRadius:
                                          BorderRadius.circular(20),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.accentGlowAmber
                                            : Colors.transparent,
                                      ),
                                    ),
                                    child: Text(
                                      mins == 0 ? 'Tam Vakit' : '$mins dk',
                                      style: TextStyle(
                                        color: isSelected
                                            ? AppColors.accentGlowAmber
                                            : themeProvider.textSecondaryColor,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── Sabit Bildirim ─────────────────────────────────
                      _SectionHeader(title: '📌 Sabit Bildirim (Status Bar)'),
                      const SizedBox(height: 8),
                      GlassCard(
                        padding: const EdgeInsets.all(4),
                        borderRadius: BorderRadius.circular(18),
                        child: Material(
                          color: Colors.transparent,
                          child: SwitchListTile(
                            value: _ongoingNotifEnabled,
                            onChanged: (v) => setState(() => _ongoingNotifEnabled = v),
                            title: Text(
                              'Sürekli Ezan Vakti Bildirimi',
                              style: TextStyle(
                                  color: themeProvider.textPrimaryColor,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 15),
                            ),
                            subtitle: Text(
                              'Durum çubuğunda sıradaki vakti ve kalan süreyi sabit gösterir.',
                              style: TextStyle(
                                  color: themeProvider.textSecondaryColor, fontSize: 12),
                            ),
                            activeThumbColor: AppColors.accentGlowCyan,
                            inactiveThumbColor: themeProvider.textSecondaryColor,
                            inactiveTrackColor: themeProvider.isLightMode ? Colors.black12 : Colors.white12,
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── Vakit Bazlı Açma/Kapama ────────────────────────
                      _SectionHeader(title: '🕌 Vakitlere Göre'),
                      const SizedBox(height: 8),
                      GlassCard(
                        padding: const EdgeInsets.all(4),
                        borderRadius: BorderRadius.circular(18),
                        child: Column(
                          children: _prayerKeys.map((key) {
                            return Material(
                              color: Colors.transparent,
                              child: SwitchListTile(
                                value: _enabledMap[key]!,
                                onChanged: (v) =>
                                    setState(() => _enabledMap[key] = v),
                                title: Text(
                                  _prayerLabels[key]!,
                                  style: TextStyle(
                                      color: themeProvider.textPrimaryColor,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 15),
                                ),
                                subtitle: Text(
                                  _enabledMap[key]!
                                      ? 'Bildirim açık'
                                      : 'Bildirim kapalı',
                                  style: TextStyle(
                                      color: themeProvider.textSecondaryColor, fontSize: 12),
                                ),
                                activeThumbColor: AppColors.accentGlowCyan,
                                inactiveThumbColor: themeProvider.textSecondaryColor,
                                inactiveTrackColor: themeProvider.isLightMode ? Colors.black12 : Colors.white12,
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── Test Bildirimi ─────────────────────────────────
                      _SectionHeader(title: '🧪 Test'),
                      const SizedBox(height: 8),
                      GlassCard(
                        padding: const EdgeInsets.all(16),
                        borderRadius: BorderRadius.circular(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Bildirim sistemini test etmek için tıklayın. Anında ekrana bir bildirim gelir.',
                              style:
                                  TextStyle(color: themeProvider.textSecondaryColor, fontSize: 13),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    AppColors.accentGlowCyan.withValues(alpha: 0.2),
                                foregroundColor: AppColors.accentGlowCyan,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                                side: const BorderSide(
                                    color: AppColors.accentGlowCyan),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 14),
                              ),
                              icon: const Icon(Icons.notifications_active),
                              label: const Text('Test Bildirimi Gönder',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold)),
                              onPressed: () async {
                                await NotificationService().showImmediateTest();
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: AppColors.accentGlowCyan.withValues(alpha: 0.9),
                                    content: const Text('Test bildirimi gönderildi! 🔔',
                                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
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
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Helper widgets
// ─────────────────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Text(
      title,
      style: TextStyle(
          color: themeProvider.textPrimaryColor, fontSize: 16, fontWeight: FontWeight.bold),
    );
  }
}

class _SoundOptionTile extends StatelessWidget {
  final String id;
  final String label;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onPreview;

  const _SoundOptionTile({
    required this.id,
    required this.label,
    required this.isSelected,
    required this.onSelect,
    required this.onPreview,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return GestureDetector(
      onTap: onSelect,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.accentGlowCyan.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.accentGlowCyan : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? AppColors.accentGlowCyan : themeProvider.textSecondaryColor,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label,
                  style: TextStyle(
                      color: isSelected ? themeProvider.textPrimaryColor : themeProvider.textSecondaryColor,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal)),
            ),
            if (id != 'silent')
              GestureDetector(
                onTap: onPreview,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: themeProvider.isLightMode ? Colors.black.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.play_circle_outline,
                          color: themeProvider.textSecondaryColor, size: 16),
                      const SizedBox(width: 4),
                      Text('Dinle',
                          style:
                              TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

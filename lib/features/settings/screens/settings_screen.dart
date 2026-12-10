import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/location_provider.dart';
import '../../../core/providers/prayer_provider.dart';
import '../../../core/models/city_data.dart';
import '../../../core/models/location/coordinates_model.dart' as import_coords;
import '../../../core/theme/glass_card.dart';
import '../../settings/screens/notification_settings_screen.dart';
import '../../achievements/screens/achievements_screen.dart';
import '../../achievements/providers/achievements_provider.dart';
import '../../widgets/screens/widget_guide_screen.dart';
import '../../../core/utils/navigation_utils.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/progress_sync_service.dart';
import '../../auth/screens/auth_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _box = Hive.box('settingsBox');
  final _authService = AuthService();
  bool _isAuthProcessing = false;

  @override
  void initState() {
    super.initState();
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  String get _calcMethod => _box.get('calcMethod', defaultValue: 'Diyanet') as String;
  String get _themeMode {
    final saved = _box.get('themeMode', defaultValue: 'Koyu (Dark)') as String;
    if (saved == 'Glassmorphism' || saved == 'System' || saved == 'Dark') {
      return 'Koyu (Dark)';
    }
    return saved;
  }

  static const _calcMethods = ['Diyanet', 'Muslim World League', 'ISNA', 'Umm Al-Qura'];
  static const _themes      = ['Yeşil & Beyaz', 'Koyu (Dark)', 'Yeşil & Siyah'];

  String _getThemeDescription(String t) {
    switch (t) {
      case 'Yeşil & Beyaz':
        return 'Zümrüt yeşili vurgular ve ferah açık krem/beyaz arayüz';
      case 'Yeşil & Siyah':
        return 'Canlı yeşil detaylar ve derin mat siyah OLED arayüz';
      case 'Koyu (Dark)':
      default:
        return 'Mavi-gümüş cam kartlar ve şık koyu lacivert arayüz';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: context.watch<ThemeProvider>().currentDecoration,
        child: SafeArea(
          child: Column(
            children: [
              // ── App Bar ────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => NavigationUtils.safePop(context),
                      child: Icon(Icons.arrow_back_ios, color: context.watch<ThemeProvider>().textPrimaryColor),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text('settings_title'.tr(),
                          style: TextStyle(color: context.watch<ThemeProvider>().textPrimaryColor, fontSize: 22, fontWeight: FontWeight.bold)),
                    ),
                    Icon(Icons.settings, color: context.watch<ThemeProvider>().accentColor),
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

                      // ── Hesaplama Yöntemi ────────────────────────────
                                            // 🌍 Dil Ayarları 🌍
                      _Section(title: '🌍 Dil (Language)'),
                      GlassCard(
                        padding: const EdgeInsets.all(4),
                        borderRadius: BorderRadius.circular(18),
                        child: Column(
                          children: [
                            Material(
                              color: Colors.transparent,
                              child: RadioListTile<String>(
                                value: 'tr',
                                groupValue: context.locale.languageCode,
                                title: Text('turkish'.tr(), style: TextStyle(color: context.watch<ThemeProvider>().textPrimaryColor, fontSize: 14)),
                                activeColor: context.watch<ThemeProvider>().accentColor,
                                onChanged: (v) {
                                  if (v != null) {
                                    context.setLocale(const Locale('tr'));
                                  }
                                },
                              ),
                            ),
                            Material(
                              color: Colors.transparent,
                              child: RadioListTile<String>(
                                value: 'en',
                                groupValue: context.locale.languageCode,
                                title: Text('english'.tr(), style: TextStyle(color: context.watch<ThemeProvider>().textPrimaryColor, fontSize: 14)),
                                activeColor: context.watch<ThemeProvider>().accentColor,
                                onChanged: (v) {
                                  if (v != null) {
                                    context.setLocale(const Locale('en'));
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

_Section(title: '🕌 Hesaplama Yöntemi'),
                      GlassCard(
                        padding: const EdgeInsets.all(4),
                        borderRadius: BorderRadius.circular(18),
                        child: Column(
                          children: _calcMethods.map((m) => Material(
                            color: Colors.transparent,
                            child: RadioListTile<String>(
                              value: m,
                              groupValue: _calcMethod,
                              title: Text(m, style: TextStyle(color: context.watch<ThemeProvider>().textPrimaryColor, fontSize: 14)),
                              subtitle: Text(
                                m == 'Diyanet' ? 'Türkiye Diyanet İşleri Başkanlığı (Varsayılan)' : '',
                                style: TextStyle(color: context.watch<ThemeProvider>().textSecondaryColor, fontSize: 12),
                              ),
                              activeColor: context.watch<ThemeProvider>().accentColor,
                              onChanged: (v) {
                                if (v != null) {
                                  _box.put('calcMethod', v);
                                  setState(() {});
                                  
                                  // Re-initialize prayer times
                                  final locProv = context.read<LocationProvider>();
                                  if (locProv.currentLocation != null) {
                                    final coords = import_coords.CoordinatesModel(
                                      latitude: CityData.getCoordinatesForCity(locProv.currentLocation!.city)['lat'],
                                      longitude: CityData.getCoordinatesForCity(locProv.currentLocation!.city)['lon']
                                    );
                                    context.read<PrayerProvider>().initialize(coords, city: locProv.currentLocation!.city);
                                  }
                                }
                              },
                            ),
                          )).toList(),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ── Bildirim Ayarları ──────────────────────────
                      _Section(title: '🔔 Bildirim & Ezan'),
                      GlassCard(
                        padding: EdgeInsets.zero,
                        borderRadius: BorderRadius.circular(18),
                        child: Material(
                          color: Colors.transparent,
                          child: ListTile(
                            leading: Icon(Icons.notifications_active, color: context.watch<ThemeProvider>().accentColor),
                            title: Text('settings_notif'.tr(),
                                style: TextStyle(color: context.watch<ThemeProvider>().textPrimaryColor, fontWeight: FontWeight.w600)),
                            subtitle: Text('settings_notif_desc'.tr(),
                                style: TextStyle(color: context.watch<ThemeProvider>().textSecondaryColor, fontSize: 12)),
                            trailing: Icon(Icons.chevron_right, color: context.watch<ThemeProvider>().textSecondaryColor),
                            onTap: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => const NotificationSettingsScreen())),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ── Tema ─────────────────────────────────────────
                      _Section(title: '🎨 Tema & Görünüm'),
                      GlassCard(
                        padding: const EdgeInsets.all(4),
                        borderRadius: BorderRadius.circular(18),
                        child: Column(
                          children: _themes.map((t) => Material(
                            color: Colors.transparent,
                            child: RadioListTile<String>(
                              value: t,
                              groupValue: _themeMode,
                              title: Text(t, style: TextStyle(color: context.watch<ThemeProvider>().textPrimaryColor, fontSize: 14)),
                              subtitle: Text(
                                _getThemeDescription(t),
                                style: TextStyle(color: context.watch<ThemeProvider>().textSecondaryColor, fontSize: 12),
                              ),
                              activeColor: context.watch<ThemeProvider>().accentColor,
                              onChanged: (v) {
                                if (v != null) {
                                  _box.put('themeMode', v);
                                  context.read<ThemeProvider>().setThemeMode(v);
                                  setState(() {});
                                }
                              },
                            ),
                          )).toList(),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ── Özel Vurgu Rengi (Custom Accent Color) ─────────
                      _Section(title: '🎨 Özel Vurgu Rengi'),
                      GlassCard(
                        padding: const EdgeInsets.all(12),
                        borderRadius: BorderRadius.circular(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Glow efektleri ve butonlar için kendi renginizi seçin. Temanın varsayılan rengini kullanmak için çarpı (x) butonuna basın.',
                              style: TextStyle(color: context.watch<ThemeProvider>().textSecondaryColor, fontSize: 12),
                            ),
                            const SizedBox(height: 12),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              child: Row(
                                children: [
                                  _ColorOption(
                                    color: Colors.transparent,
                                    isDefault: true,
                                    isSelected: context.watch<ThemeProvider>().customAccentColor == null,
                                    onTap: () => context.read<ThemeProvider>().setCustomAccentColor(null),
                                  ),
                                  ...[
                                    const Color(0xFF00E5FF), // Cyan
                                    const Color(0xFFFFC400), // Amber
                                    const Color(0xFFE91E63), // Pink
                                    const Color(0xFF9C27B0), // Purple
                                    const Color(0xFF4CAF50), // Green
                                    const Color(0xFFFF5722), // Deep Orange
                                    const Color(0xFFF44336), // Red
                                    const Color(0xFFFFFFFF), // White
                                  ].map((c) => _ColorOption(
                                    color: c,
                                    isSelected: context.watch<ThemeProvider>().customAccentColor == c,
                                    onTap: () => context.read<ThemeProvider>().setCustomAccentColor(c),
                                  )),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // ── Özellikler & Araçlar ─────────────────────────────
                      _Section(title: '✨ Özellikler & Araçlar'),
                      GlassCard(
                        padding: EdgeInsets.zero,
                        borderRadius: BorderRadius.circular(18),
                        child: Column(
                          children: [
                            Material(
                              color: Colors.transparent,
                              child: ListTile(
                                leading: Icon(Icons.widgets_outlined, color: context.watch<ThemeProvider>().accentColor),
                                title: Text('settings_widget_guide'.tr(),
                                    style: TextStyle(color: context.watch<ThemeProvider>().textPrimaryColor, fontWeight: FontWeight.w600)),
                                subtitle: Text('settings_widget_guide_desc'.tr(),
                                    style: TextStyle(color: context.watch<ThemeProvider>().textSecondaryColor, fontSize: 12)),
                                trailing: Icon(Icons.chevron_right, color: context.watch<ThemeProvider>().textSecondaryColor),
                                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WidgetGuideScreen())),
                              ),
                            ),
                            Container(height: 1, color: context.watch<ThemeProvider>().textSecondaryColor.withValues(alpha: 0.1)),
                            Material(
                              color: Colors.transparent,
                              child: ListTile(
                                leading: const Text('🏆', style: TextStyle(fontSize: 22)),
                                title: Text('settings_badges'.tr(),
                                    style: TextStyle(color: context.watch<ThemeProvider>().textPrimaryColor, fontWeight: FontWeight.w600)),
                                subtitle: Text('settings_badges_desc'.tr(),
                                    style: TextStyle(color: context.watch<ThemeProvider>().textSecondaryColor, fontSize: 12)),
                                trailing: Icon(Icons.chevron_right, color: context.watch<ThemeProvider>().textSecondaryColor),
                                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AchievementsScreen())),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ── Hesap & Oturum ──────────────────────────────
                      _Section(title: '👤 Hesap & Oturum'),
                      GlassCard(
                        padding: EdgeInsets.zero,
                        borderRadius: BorderRadius.circular(18),
                        child: Column(
                          children: [
                            if (Supabase.instance.client.auth.currentUser != null) ...[
                              Material(
                                color: Colors.transparent,
                                child: ListTile(
                                  leading: Icon(Icons.account_circle, color: context.watch<ThemeProvider>().accentColor, size: 28),
                                  title: Text(
                                    Supabase.instance.client.auth.currentUser?.email ?? 'Google Hesabı',
                                    style: TextStyle(color: context.watch<ThemeProvider>().textPrimaryColor, fontWeight: FontWeight.w600, fontSize: 14),
                                  ),
                                  subtitle: Text(
                                    'Google ile Bağlandı',
                                    style: TextStyle(color: Colors.green.shade400, fontSize: 12),
                                  ),
                                ),
                              ),
                              Container(height: 1, color: context.watch<ThemeProvider>().textSecondaryColor.withValues(alpha: 0.1)),
                              Material(
                                color: Colors.transparent,
                                child: ListTile(
                                  leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                                  title: Text(
                                    'settings_logout'.tr(),
                                    style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600, fontSize: 14),
                                  ),
                                  subtitle: Text(
                                    'Oturumu kapatıp giriş ekranına dönün',
                                    style: TextStyle(color: context.watch<ThemeProvider>().textSecondaryColor, fontSize: 12),
                                  ),
                                  onTap: () => _confirmSignOut(context),
                                ),
                              ),
                            ] else ...[
                              Material(
                                color: Colors.transparent,
                                child: ListTile(
                                  leading: const Icon(Icons.person_outline_rounded, color: Colors.amber, size: 28),
                                  title: Text(
                                    'Misafir Modu',
                                    style: TextStyle(color: context.watch<ThemeProvider>().textPrimaryColor, fontWeight: FontWeight.w600, fontSize: 14),
                                  ),
                                  subtitle: Text(
                                    'Verilerinizi bulutta saklamak ve Pro plana geçmek için giriş yapın.',
                                    style: TextStyle(color: context.watch<ThemeProvider>().textSecondaryColor, fontSize: 12),
                                  ),
                                ),
                              ),
                              Container(height: 1, color: context.watch<ThemeProvider>().textSecondaryColor.withValues(alpha: 0.1)),
                              Material(
                                color: Colors.transparent,
                                child: ListTile(
                                  leading: const Icon(Icons.login_rounded, color: Color(0xFF00E5FF)),
                                  title: Text(
                                    'Google ile Giriş Yap',
                                    style: TextStyle(color: context.watch<ThemeProvider>().textPrimaryColor, fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                  trailing: _isAuthProcessing
                                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                      : const Icon(Icons.chevron_right, color: Colors.white70),
                                  onTap: _isAuthProcessing ? null : _handleSignInFromSettings,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ── Hakkında ─────────────────────────────────────
                      _Section(title: 'ℹ️ Hakkında'),
                      GlassCard(
                        padding: const EdgeInsets.all(16),
                        borderRadius: BorderRadius.circular(18),
                        child: Column(
                          children: [
                            _InfoRow(label: 'settings_app_name'.tr(),  value: 'Ezanim'),
                            _InfoRow(label: 'settings_version'.tr(),       value: '1.0.0'),
                            _InfoRow(label: 'settings_calculation'.tr(),      value: 'adhan_library'.tr()),
                            _InfoRow(label: 'settings_data_source'.tr(),   value: 'Yerel & Çevrimiçi'),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ── Tehlikeli Alan ────────────────────────────────
                      _Section(title: '⚠️ Veri'),
                      GlassCard(
                        padding: EdgeInsets.zero,
                        borderRadius: BorderRadius.circular(18),
                        child: Material(
                          color: Colors.transparent,
                          child: ListTile(
                            leading: Icon(Icons.info_outline, color: context.watch<ThemeProvider>().accentColor),
                            title: Text('settings_clear_cache'.tr(),
                                style: TextStyle(color: context.watch<ThemeProvider>().textPrimaryColor, fontWeight: FontWeight.w600)),
                            subtitle: Text('settings_clear_cache_desc'.tr(),
                                style: TextStyle(color: context.watch<ThemeProvider>().textSecondaryColor, fontSize: 12)),
                            trailing: Icon(Icons.chevron_right, color: context.watch<ThemeProvider>().textSecondaryColor),
                            onTap: () => _confirmClearCache(context),
                          ),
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

  Future<void> _handleSignInFromSettings() async {
    setState(() => _isAuthProcessing = true);
    try {
      await _authService.signInWithGoogle();
      
      final box = Hive.box('settingsBox');
      await box.put('isLoggedIn', true);
      await box.put('isGuest', false);

      await _authService.syncUserProfile();

      if (!mounted) return;
      final achProv = context.read<AchievementsProvider>();
      await ProgressSyncService().pullFromCloud(achProv);
      setState(() {});
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Google ile başarıyla giriş yapıldı.'), backgroundColor: Colors.green),
      );
    } catch (e) {
      debugPrint('Settings Google Login Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Giriş yapılamadı: ${e.toString().contains("iptal") ? "İşlem iptal edildi." : "Lütfen tekrar deneyin."}'),
            backgroundColor: Colors.orange.shade800,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isAuthProcessing = false);
    }
  }

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('settings_logout'.tr(), style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text(
          'Hesabınızdan çıkış yapmak istediğinize emin misiniz?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            child: Text('cancel'.tr(), style: TextStyle(color: Colors.white54)),
            onPressed: () => NavigationUtils.safePop(context),
          ),
          TextButton(
            child: Text('settings_logout'.tr(), style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            onPressed: () async {
              await _authService.signOut();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
    );
  }

  void _confirmClearCache(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('settings_clear_cache'.tr(), style: TextStyle(color: Colors.white)),
        content: const Text(
          'Konum ve namaz vakti verileri silinecek. Devam etmek istiyor musunuz?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            child: Text('cancel'.tr(), style: TextStyle(color: Colors.white54)),
            onPressed: () => NavigationUtils.safePop(context),
          ),
          TextButton(
            child: Text('clear'.tr(), style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            onPressed: () async {
              await _box.delete('cachedLocation');
              if (context.mounted) {
                NavigationUtils.safePop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('cache_cleared'.tr())),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  const _Section({required this.title});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 4),
        child: Text(title,
            style: TextStyle(color: context.watch<ThemeProvider>().textPrimaryColor, fontSize: 15, fontWeight: FontWeight.bold)),
      );
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(color: context.watch<ThemeProvider>().textSecondaryColor, fontSize: 14)),
            Text(value,
                style: TextStyle(
                    color: context.watch<ThemeProvider>().textPrimaryColor, fontSize: 14, fontWeight: FontWeight.w600)),
          ],
        ),
      );
}

class _ColorOption extends StatelessWidget {
  final Color color;
  final bool isDefault;
  final bool isSelected;
  final VoidCallback onTap;

  const _ColorOption({
    required this.color,
    this.isDefault = false,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isDefault ? Colors.grey.withValues(alpha: 0.2) : color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? (isDefault ? Colors.white : color) : Colors.transparent,
            width: 3,
          ),
          boxShadow: isSelected && !isDefault
              ? [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 10, spreadRadius: 2)]
              : null,
        ),
        child: isDefault
            ? Icon(Icons.close, color: context.watch<ThemeProvider>().textPrimaryColor, size: 20)
            : (isSelected ? const Icon(Icons.check, color: Colors.black, size: 20) : null),
      ),
    );
  }
}

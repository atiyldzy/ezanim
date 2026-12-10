import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/prayer_provider.dart';
import '../../../core/providers/location_provider.dart';
import '../../../core/theme/glass_card.dart';
import '../../../core/utils/navigation_utils.dart';
import '../../habit_tracker/providers/habit_provider.dart';

class WidgetGuideScreen extends StatelessWidget {
  const WidgetGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer3<PrayerProvider, HabitProvider, LocationProvider>(
      builder: (context, prayerProv, habitProv, locationProv, child) {
        final themeProvider = context.watch<ThemeProvider>();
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
                            'settings_widget_guide'.tr(),
                            style: TextStyle(
                              color: themeProvider.textPrimaryColor,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          GlassCard(
                            padding: const EdgeInsets.all(16),
                            borderRadius: BorderRadius.circular(18),
                            child: Row(
                              children: [
                                const Text('📱', style: TextStyle(fontSize: 32)),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    'Uygulamayı açmadan vakitleri takip edin ve namazlarınızı ana ekranınızdan tek dokunuşla işaretleyin!',
                                    style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),
                          Text(
                            '1. Küçük Widget (2x2 - Özet Vakit)',
                            style: TextStyle(color: themeProvider.textPrimaryColor, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Geniş yer kaplamayan, sıradaki vakit sayacını ve namaz serinizi gösteren minimal tasarım.',
                            style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12),
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: _buildMockup2x2(themeProvider),
                          ),



                          const SizedBox(height: 32),
                          Text(
                            '3. Büyük Akıllı Widget (4x4 - Etkileşimli Namaz İşaretleme)',
                            style: TextStyle(color: themeProvider.textPrimaryColor, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tüm vakitleri, günün ayetini ve doğrudan ekrandan namazı "Kıldım" olarak işaretleyebileceğiniz butonları içerir.',
                            style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12),
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: _buildMockup4x4(themeProvider),
                          ),

                          const SizedBox(height: 32),
                          GlassCard(
                            padding: const EdgeInsets.all(16),
                            borderRadius: BorderRadius.circular(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.help_outline, color: themeProvider.accentColor),
                                    const SizedBox(width: 8),
                                    Text('Nasıl Eklenir?', style: TextStyle(color: themeProvider.textPrimaryColor, fontSize: 15, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '1. Ana ekranınızda boş bir alana parmağınızı basılı tutun.\n'
                                  '2. Açılan menüden "Widget\'lar (Araçlar)" seçeneğine dokunun.\n'
                                  '3. Listeden "Ezanim" uygulamasını bulun.\n'
                                  '4. İstediğiniz widget boyutunu (2x2, 4x2 veya 4x4) seçip ana ekranınıza sürükleyin.',
                                  style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 13, height: 1.5),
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
      },
    );
  }

  Widget _buildMockup2x2(ThemeProvider theme) {
    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        color: theme.isLightMode ? Colors.white : const Color(0xFF1B262C),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.accentColor.withValues(alpha: 0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.mosque, color: theme.accentColor, size: 32),
          const SizedBox(height: 12),
          Text('asr'.tr(), style: TextStyle(color: theme.textSecondaryColor, fontSize: 14)),
          const SizedBox(height: 4),
          Text('02:45:10', style: TextStyle(color: theme.textPrimaryColor, fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildMockup4x4(ThemeProvider theme) {
    return Container(
      width: double.infinity,
      height: 220,
      decoration: BoxDecoration(
        color: theme.isLightMode ? Colors.white : const Color(0xFF1B262C),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.accentColor.withValues(alpha: 0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Bugünün Vakitleri', style: TextStyle(color: theme.textPrimaryColor, fontSize: 16, fontWeight: FontWeight.bold)),
              Icon(Icons.calendar_month, color: theme.accentColor, size: 20),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildMockupTimeCol('imsak'.tr(), '04:12', theme),
                _buildMockupTimeCol('sunrise'.tr(), '05:40', theme),
                _buildMockupTimeCol('dhuhr'.tr(), '13:05', theme),
                _buildMockupTimeCol('asr'.tr(), '16:45', theme, isActive: true),
                _buildMockupTimeCol('maghrib'.tr(), '19:50', theme),
                _buildMockupTimeCol('isha'.tr(), '21:12', theme),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: theme.accentColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle_outline, color: theme.accentColor),
                const SizedBox(width: 12),
                Text('İkindi vaktini kıldım işaretle', style: TextStyle(color: theme.accentColor, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMockupTimeCol(String name, String time, ThemeProvider theme, {bool isActive = false}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(name, style: TextStyle(color: isActive ? theme.accentColor : theme.textSecondaryColor, fontSize: 12, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
        const SizedBox(height: 8),
        Text(time, style: TextStyle(color: theme.textPrimaryColor, fontSize: 13, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
      ],
    );
  }
}

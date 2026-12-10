import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/prayer_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/glass_card.dart';

class HeroCountdownCard extends StatelessWidget {
  const HeroCountdownCard({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Consumer<PrayerProvider>(
      builder: (context, prayerProvider, child) {
        final nextSlot = prayerProvider.nextPrayerSlot.isNotEmpty ? prayerProvider.nextPrayerSlot : 'loading'.tr();
        
        return GlassCard(
          padding: EdgeInsets.zero,
          child: Stack(
            children: [
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24.0),
                  child: Opacity(
                    opacity: 0.15,
                    child: Image.asset(
                      'assets/images/mosque_bg.jpg',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    flex: 1,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        prayerProvider.hijriDateStr,
                        style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 1,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        prayerProvider.miladiDateStr,
                        style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 14),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                '${nextSlot.toUpperCase()} VAKTİNE KALAN SÜRE',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: themeProvider.textPrimaryColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              ValueListenableBuilder<String>(
                valueListenable: prayerProvider.countdownNotifier,
                builder: (context, countdown, child) {
                  return FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      countdown,
                      style: TextStyle(
                        color: themeProvider.textPrimaryColor,
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2.0,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: 0.65,
                  backgroundColor: themeProvider.isLightMode ? Colors.black12 : Colors.white24,
                  valueColor: AlwaysStoppedAnimation<Color>(themeProvider.accentColor),
                  minHeight: 8,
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

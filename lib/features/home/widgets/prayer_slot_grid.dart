import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/prayer_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/glass_card.dart';

class PrayerSlotGrid extends StatelessWidget {
  const PrayerSlotGrid({super.key});

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PrayerProvider>(
      builder: (context, prayerProvider, child) {
        final times = prayerProvider.todayTimes;
        final highlightSlot = prayerProvider.nextPrayerSlot.replaceAll(' (Yarın)', '');
        
        if (times == null) {
          return const Center(child: CircularProgressIndicator(color: Colors.white));
        }
        
        final slots = [
          {'name': 'imsak'.tr(), 'time': _formatTime(times.imsak), 'icon': Icons.brightness_3},
          {'name': 'sunrise'.tr(), 'time': _formatTime(times.sunrise), 'icon': Icons.wb_twilight},
          {'name': 'dhuhr'.tr(), 'time': _formatTime(times.dhuhr), 'icon': Icons.wb_sunny},
          {'name': 'asr'.tr(), 'time': _formatTime(times.asr), 'icon': Icons.wb_sunny_outlined},
          {'name': 'maghrib'.tr(), 'time': _formatTime(times.maghrib), 'icon': Icons.nights_stay},
          {'name': 'isha'.tr(), 'time': _formatTime(times.isha), 'icon': Icons.bedtime},
        ];

        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final aspectRatio = width < 360 ? 0.86 : (width > 600 ? 1.15 : 0.95);

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: slots.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: width < 360 ? 6 : 10,
                mainAxisSpacing: width < 360 ? 6 : 10,
                childAspectRatio: aspectRatio,
              ),
              itemBuilder: (context, index) {
                final slot = slots[index];
                final isActive = slot['name'] == highlightSlot;
                return _PrayerSlotTile(
                  name: slot['name'] as String,
                  time: slot['time'] as String,
                  icon: slot['icon'] as IconData,
                  isActive: isActive,
                );
              },
            );
          },
        );
      },
    );
  }
}

class _PrayerSlotTile extends StatelessWidget {
  final String name;
  final String time;
  final IconData icon;
  final bool isActive;

  const _PrayerSlotTile({
    required this.name,
    required this.time,
    required this.icon,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final accent = themeProvider.accentColor;
    final primaryText = themeProvider.textPrimaryColor;
    final secondaryText = themeProvider.textSecondaryColor;

    return Container(
      decoration: isActive
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.4),
                  blurRadius: 15,
                  spreadRadius: 2,
                )
              ],
            )
          : null,
      child: GlassCard(
        padding: const EdgeInsets.all(8),
        borderRadius: BorderRadius.circular(16),
        customColor: isActive ? accent.withValues(alpha: themeProvider.isLightMode ? 0.15 : 0.25) : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: isActive ? accent : primaryText, size: 22),
                  Icon(Icons.notifications_active, color: primaryText.withValues(alpha: 0.4), size: 14),
                ],
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                time,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isActive ? accent : primaryText,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isActive ? accent.withValues(alpha: 0.8) : secondaryText,
                  fontSize: 14,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/prayer_provider.dart';
import '../../../core/providers/location_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/glass_card.dart';
import '../../../core/utils/navigation_utils.dart';


class ImsakiyeScreen extends StatelessWidget {
  const ImsakiyeScreen({super.key});

  String _fmt(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  String _weekday(DateTime d) {
    const days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    return days[d.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return Consumer2<PrayerProvider, LocationProvider>(
      builder: (context, prayerProvider, locationProvider, child) {
        final monthly = prayerProvider.monthlyTimes;
        final location = locationProvider.currentLocation;
        final now = DateTime.now();

        return Scaffold(
          body: Container(
            decoration: themeProvider.currentDecoration,
            child: SafeArea(
              child: Column(
                children: [
                  // ── App Bar ──────────────────────────────────────────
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Aylık İmsakiye',
                                  style: TextStyle(color: themeProvider.textPrimaryColor, fontSize: 20, fontWeight: FontWeight.bold)),
                              if (location != null)
                                Text('${location.district}, ${location.city}',
                                    style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12)),
                            ],
                          ),
                        ),
                        const Icon(Icons.picture_as_pdf, color: AppColors.accentGlowAmber),
                      ],
                    ),
                  ),

                  // ── Column headers ────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    color: themeProvider.textPrimaryColor.withValues(alpha: 0.05),
                    child: Row(
                      children: [
                        SizedBox(width: 56, child: Text('Tarih', style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 11, fontWeight: FontWeight.bold))),
                        Expanded(child: Text('imsak'.tr(), textAlign: TextAlign.center, style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 11))),
                        Expanded(child: Text('sunrise'.tr(), textAlign: TextAlign.center, style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 11))),
                        Expanded(child: Text('dhuhr'.tr(), textAlign: TextAlign.center, style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 11))),
                        Expanded(child: Text('asr'.tr(), textAlign: TextAlign.center, style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 11))),
                        Expanded(child: Text('maghrib'.tr(), textAlign: TextAlign.center, style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 11))),
                        Expanded(child: Text('isha'.tr(), textAlign: TextAlign.center, style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 11))),
                      ],
                    ),
                  ),

                  // ── Days ─────────────────────────────────────────────
                  Expanded(
                    child: monthly.isEmpty
                        ? const Center(child: CircularProgressIndicator(color: AppColors.accentGlowCyan))
                        : ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            itemCount: monthly.length,
                            itemBuilder: (context, i) {
                              final t = monthly[i];
                              final isToday = t.date.day == now.day &&
                                  t.date.month == now.month &&
                                  t.date.year == now.year;
                              final isFriday = t.date.weekday == DateTime.friday;

                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                                decoration: BoxDecoration(
                                  color: isToday
                                      ? AppColors.accentGlowCyan.withValues(alpha: 0.15)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                  border: isToday
                                      ? Border.all(color: AppColors.accentGlowCyan.withValues(alpha: 0.5))
                                      : null,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 56,
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${t.date.day}',
                                              style: TextStyle(
                                                color: isToday
                                                    ? themeProvider.accentColor
                                                    : isFriday
                                                        ? AppColors.accentGlowAmber
                                                        : themeProvider.textPrimaryColor,
                                                fontWeight: isToday || isFriday
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                                fontSize: 15,
                                              ),
                                            ),
                                            Text(
                                              _weekday(t.date),
                                              style: TextStyle(
                                                color: isFriday
                                                    ? AppColors.accentGlowAmber
                                                    : themeProvider.textSecondaryColor,
                                                fontSize: 10,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      ...[t.imsak, t.sunrise, t.dhuhr, t.asr, t.maghrib, t.isha]
                                          .map((time) => Expanded(
                                                child: Text(
                                                  _fmt(time),
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    color: isToday ? themeProvider.accentColor : themeProvider.textPrimaryColor,
                                                    fontSize: 12,
                                                    fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                                                  ),
                                                ),
                                              ))
                                          ,
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),

                  // ── PDF Export Button ─────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: GlassCard(
                      padding: const EdgeInsets.all(14),
                      borderRadius: BorderRadius.circular(16),
                      child: Row(
                        children: [
                          const Icon(Icons.picture_as_pdf, color: AppColors.accentGlowAmber),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('PDF Olarak Kaydet',
                                    style: TextStyle(color: themeProvider.textPrimaryColor, fontWeight: FontWeight.bold)),
                                Text('Aylık imsakiyeyi paylaşılabilir PDF\'e aktar',
                                    style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12)),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text('pdf_export_prep'.tr()),
                                backgroundColor: Colors.green,
                              ));
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppColors.accentGlowAmber.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.accentGlowAmber),
                              ),
                              child: const Text('İndir',
                                  style: TextStyle(color: AppColors.accentGlowAmber, fontWeight: FontWeight.bold)),
                            ),
                          ),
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

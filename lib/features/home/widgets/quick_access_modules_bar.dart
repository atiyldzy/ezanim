import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/glass_card.dart';
import '../../../core/providers/navigation_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../esma/screens/esma_screen.dart';
import '../../imsakiye/screens/imsakiye_screen.dart';
import '../../kaza/screens/kaza_screen.dart';
import '../../mosques/screens/nearby_mosques_screen.dart';
import '../../religious_days/screens/religious_days_screen.dart';

class QuickAccessModulesBar extends StatelessWidget {
  const QuickAccessModulesBar({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final modules = [
      {'title': 'Kuran-ı Kerim', 'icon': Icons.menu_book},
      {'title': 'qibla_compass'.tr(), 'icon': Icons.explore},
      {'title': 'Zikirmatik', 'icon': Icons.touch_app},
      {'title': 'Esmaül Hüsna', 'icon': Icons.star},
      {'title': 'imsakiye'.tr(), 'icon': Icons.calendar_month},
      {'title': 'Kaza Takibi', 'icon': Icons.fact_check},
      {'title': 'mosques'.tr(), 'icon': Icons.mosque},
      {'title': 'Dini Günler', 'icon': Icons.event},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hızlı Erişim',
          style: TextStyle(color: themeProvider.textPrimaryColor, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: modules.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 0.85,
          ),
          itemBuilder: (context, index) {
            final mod = modules[index];
            return GlassCard(
              padding: const EdgeInsets.all(8.0),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: () {
                  final title = mod['title'] as String;
                  if (title == 'Kuran-ı Kerim') {
                    Provider.of<NavigationProvider>(context, listen: false).setIndex(1);
                  } else if (title == 'qibla_compass'.tr()) {
                    Provider.of<NavigationProvider>(context, listen: false).setIndex(2);
                  } else if (title == 'Zikirmatik') {
                    Provider.of<NavigationProvider>(context, listen: false).setIndex(3);
                  } else if (title == 'Esmaül Hüsna') {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const EsmaScreen()));
                  } else if (title == 'imsakiye'.tr()) {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ImsakiyeScreen()));
                  } else if (title == 'Kaza Takibi') {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const KazaScreen()));
                  } else if (title == 'mosques'.tr()) {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const NearbyMosquesScreen()));
                  } else if (title == 'Dini Günler') {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ReligiousDaysScreen()));
                  }
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(mod['icon'] as IconData, color: themeProvider.accentColor, size: 28),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        mod['title'] as String,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: TextStyle(color: themeProvider.textPrimaryColor, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

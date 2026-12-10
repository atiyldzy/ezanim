import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/prayer_provider.dart';
import '../widgets/location_header_widget.dart';
import '../widgets/hero_countdown_card.dart';
import '../widgets/prayer_slot_grid.dart';
import '../widgets/quick_access_modules_bar.dart';
import '../../habit_tracker/widgets/habit_home_card.dart';
import '../../recommendations/widgets/smart_recommendation_card.dart';
import '../widgets/greeting_widget.dart';
import '../../../core/services/ad_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Scaffold(
          body: Container(
            decoration: themeProvider.currentDecoration,
            child: SafeArea(
              child: RefreshIndicator(
                color: themeProvider.accentColor,
                onRefresh: () => context.read<PrayerProvider>().refreshDiyanetTimes(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: const [
                      LocationHeaderWidget(),
                      SizedBox(height: 12),
                      GreetingWidget(),
                      RepaintBoundary(child: HeroCountdownCard()),
                      SizedBox(height: 12),
                      SmartRecommendationCard(),
                      SizedBox(height: 12),
                      RepaintBoundary(child: PrayerSlotGrid()),
                      SizedBox(height: 12),
                      HabitHomeCard(),
                      SizedBox(height: 12),
                      QuickAccessModulesBar(),
                      SizedBox(height: 12),
                      RepaintBoundary(child: AdBannerWidget()),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

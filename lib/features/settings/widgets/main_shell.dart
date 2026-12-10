import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/prayer_provider.dart';
import '../../../core/providers/navigation_provider.dart';
import '../../home/screens/home_screen.dart';
import '../../quran/screens/surah_list_screen.dart';
import '../../qibla/screens/qibla_screen.dart';
import '../../dhikr/screens/dhikr_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../../core/theme/app_colors.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final List<Widget> _screens = const [
    HomeScreen(),
    SurahListScreen(),
    QiblaScreen(),
    DhikrScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer3<ThemeProvider, PrayerProvider, NavigationProvider>(
      builder: (context, themeProvider, prayerProvider, navProvider, child) {
        // Keep theme in sync with active prayer slot
        WidgetsBinding.instance.addPostFrameCallback((_) {
          themeProvider.updateThemeForSlot(prayerProvider.activePrayerSlot);
        });

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
          ),
          child: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) async {
              if (didPop) return;

              // If user is on any other tab (Quran, Qibla, Dhikr, Profile), return to Home first
              if (navProvider.currentIndex != 0) {
                navProvider.setIndex(0);
                return;
              }

              // If already on Home tab, ask for exit confirmation
              final shouldExit = await _showExitDialog(context, themeProvider);
              if (shouldExit == true) {
                SystemNavigator.pop();
              }
            },
            child: Scaffold(
              extendBody: true,
              body: IndexedStack(
                index: navProvider.currentIndex,
                children: _screens,
              ),
              bottomNavigationBar: Container(
                color: Colors.transparent,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CurvedNavigationBar(
                      index: navProvider.currentIndex,
                      height: 60,
                      color: const Color(0xFF1E1E2E),
                      buttonBackgroundColor: AppColors.accentGlowCyan,
                      backgroundColor: Colors.transparent,
                      animationCurve: Curves.easeInOut,
                      animationDuration: const Duration(milliseconds: 350),
                      onTap: (index) => navProvider.setIndex(index),
                      items: const [
                        Icon(Icons.home_rounded,       color: Colors.white, size: 26),
                        Icon(Icons.menu_book_rounded,  color: Colors.white, size: 26),
                        Icon(Icons.explore_rounded,    color: Colors.white, size: 26),
                        Icon(Icons.touch_app_rounded,  color: Colors.white, size: 26),
                        Icon(Icons.person_rounded,     color: Colors.white, size: 26),
                      ],
                    ),
                    Container(
                      color: const Color(0xFF1E1E2E),
                      height: MediaQuery.of(context).padding.bottom,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<bool?> _showExitDialog(BuildContext context, ThemeProvider themeProvider) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E2E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(
              color: Colors.white.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.accentGlowCyan.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.exit_to_app_rounded,
                  color: AppColors.accentGlowCyan,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'exit_dialog_title'.tr(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Text(
            'exit_dialog_content'.tr(),
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white60,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              child: Text(
                'no'.tr(),
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentGlowCyan,
                foregroundColor: Colors.black87,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: Text(
                'yes_exit'.tr(),
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }
}

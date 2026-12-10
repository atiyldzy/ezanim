import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/providers/navigation_provider.dart';
import '../../../core/services/navigation_service.dart';
import '../providers/islamic_ai_provider.dart';
import '../screens/islamic_ai_screen.dart';

class IslamicAiFloatingButton extends StatefulWidget {
  const IslamicAiFloatingButton({super.key});

  @override
  State<IslamicAiFloatingButton> createState() => _IslamicAiFloatingButtonState();
}

class _IslamicAiFloatingButtonState extends State<IslamicAiFloatingButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseScaleAnimation;
  late Animation<double> _glowAuraAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _pulseScaleAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _glowAuraAnimation = Tween<double>(begin: 0.35, end: 0.8).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final navProvider = context.watch<NavigationProvider>();
    final aiProvider = context.watch<IslamicAiProvider>();

    // ── HIDE on Qibla screen (Tab index 2 is Qibla Finder) ────────────────────
    final bool isQiblaScreen = navProvider.currentIndex == 2 || aiProvider.isQiblaActive;

    // Also hide if chat sheet is open or keyboard is visible
    final bool isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;
    
    // Check if user is inside main app
    bool isInsideApp = true;
    try {
      if (Hive.isBoxOpen('settingsBox')) {
        final box = Hive.box('settingsBox');
        final isLoggedIn = box.get('isLoggedIn', defaultValue: false) as bool;
        final isGuest = box.get('isGuest', defaultValue: false) as bool;
        final session = Supabase.instance.client.auth.currentSession;
        isInsideApp = (session != null || isLoggedIn || isGuest);
      }
    } catch (_) {}

    final bool shouldShow = isInsideApp && !isQiblaScreen && !aiProvider.isChatOpen && !isKeyboardVisible;

    final accentColor = themeProvider.accentColor;

    return AnimatedSlide(
      offset: shouldShow ? Offset.zero : const Offset(1.5, 0),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeInOutCubic,
      child: AnimatedOpacity(
        opacity: shouldShow ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 250),
        child: IgnorePointer(
          ignoring: !shouldShow,
          child: AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Transform.scale(
                scale: _pulseScaleAnimation.value,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      // Dynamic theme aura
                      BoxShadow(
                        color: accentColor.withValues(
                          alpha: _glowAuraAnimation.value * 0.55,
                        ),
                        blurRadius: 18,
                        spreadRadius: 3,
                        offset: const Offset(0, 4),
                      ),
                      const BoxShadow(
                        color: Colors.black45,
                        blurRadius: 12,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {
                        final navState = NavigationService.navigatorKey.currentState;
                        if (navState != null) {
                          navState.push(
                            MaterialPageRoute(
                              builder: (_) => const IslamicAiScreen(),
                            ),
                          );
                        }
                      },
                      child: Ink(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              accentColor,
                              Color.lerp(accentColor, const Color(0xFF0F172A), 0.35)!,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                            width: 1.5,
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Islamic subtle background pattern or ring
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  width: 1,
                                ),
                              ),
                            ),
                            // Central AI & Islamic Icon
                            const Icon(
                              Icons.auto_awesome_rounded,
                              color: Colors.black87,
                              size: 27,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

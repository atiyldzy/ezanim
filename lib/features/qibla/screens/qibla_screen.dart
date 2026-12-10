import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/providers/qibla_provider.dart';
import '../../../core/providers/location_provider.dart';
import '../../../core/providers/navigation_provider.dart';
import '../../../core/services/location_service.dart';
import '../../../core/providers/theme_provider.dart';

import '../../../core/theme/glass_card.dart';
import '../services/qibla_compass_service.dart';
import '../../../core/utils/navigation_utils.dart';
import '../../../core/services/ad_service.dart';
import '../../achievements/providers/achievements_provider.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final QiblaCompassService _compassService = QiblaCompassService();
  StreamSubscription<QiblahDirection>? _compassSubscription;
  bool _isActiveTab = false;
  bool _isAppForeground = true;
  late AnimationController _pulseController;
  late AnimationController _glowController;
  late AnimationController _alignCelebrationController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _glowAnimation;
  bool _lastAligned = false;
  bool _showCelebration = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Pulse animation for Kaaba icon
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Glow animation for alignment aura
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _glowAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    // Celebration animation (one-shot)
    _alignCelebrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _initSensor();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final navProvider = context.watch<NavigationProvider>();
    _isActiveTab = (navProvider.currentIndex == 2);
    _checkCompassState();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _isAppForeground = true;
    } else {
      _isAppForeground = false;
    }
    _checkCompassState();
  }

  void _checkCompassState() {
    if (_isActiveTab && _isAppForeground) {
      _startCompass();
    } else {
      _stopCompass();
    }
  }

  void _startCompass() {
    _compassSubscription ??= _compassService.qiblahStream.listen((direction) {
      if (mounted) {
        context.read<QiblaProvider>().updateHeading(direction.direction);
      }
    });
  }

  void _stopCompass() {
    _compassSubscription?.cancel();
    _compassSubscription = null;
  }

  Future<void> _initSensor() async {
    try {
      if (mounted) context.read<AchievementsProvider>().unlock(context, 'qibla_finder');
    } catch (_) {}

    // 1. Pre-calculate Qibla angle from GPS coordinates
    try {
      final coords = await LocationService().getCurrentCoordinates();
      if (mounted && coords != null) {
        final bearing = QiblaCompassService.calculateQiblaBearing(
          coords.latitude, coords.longitude,
        );
        context.read<QiblaProvider>().updateQiblaDirection(bearing);
      }
    } catch (_) {
      if (mounted) {
        if (context.mounted) context.read<QiblaProvider>().updateQiblaDirection(155.0);
      }
    }

    // 3. Request location permissions for compass stream
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
    } catch (_) {}

    // 4. Check sensor availability
    final available = await _compassService.checkSensorAvailability();
    if (mounted) {
      context.read<QiblaProvider>().setSensorAvailable(available);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopCompass();
    _pulseController.dispose();
    _glowController.dispose();
    _alignCelebrationController.dispose();
    _compassService.dispose();
    super.dispose();
  }

  void _onAlignmentChanged(bool aligned) {
    if (aligned && !_lastAligned) {
      // Just entered alignment zone
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        QiblaCompassService.hapticAlignmentPulse();
        setState(() => _showCelebration = true);
        _alignCelebrationController.forward(from: 0.0).then((_) {
          if (mounted) setState(() => _showCelebration = false);
        });
      });
    }
    _lastAligned = aligned;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Consumer2<QiblaProvider, LocationProvider>(
      builder: (context, qibla, locProvider, child) {
        final aligned = qibla.isAligned;
        _onAlignmentChanged(aligned);

        return Scaffold(
          body: Container(
            decoration: themeProvider.currentDecoration,
            child: SafeArea(
              child: Stack(
                children: [
                  Column(
                    children: [
                      _buildAppBar(context, themeProvider),
                      if (!qibla.sensorAvailable)
                        _buildCalibrationWarning(themeProvider)
                      else ...[
                        const SizedBox(height: 8),
                        _buildInfoCard(qibla, locProvider, themeProvider),
                        const SizedBox(height: 16),
                        Expanded(
                          child: Center(
                            child: _buildCompass(qibla, aligned, themeProvider),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildBottomStats(qibla, themeProvider),
                        const SizedBox(height: 8),
                        const AdBannerWidget(),
                        const SizedBox(height: 16),
                      ],
                    ],
                  ),
                  // Celebration overlay
                  if (_showCelebration)
                    _buildCelebrationOverlay(themeProvider),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ── APP BAR ──────────────────────────────────────────────
  Widget _buildAppBar(BuildContext context, ThemeProvider theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => NavigationUtils.safePop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.arrow_back_ios_new, color: theme.textPrimaryColor, size: 20),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              'qibla_title'.tr(),
              style: TextStyle(
                color: theme.textPrimaryColor,
                fontSize: 24,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.explore_rounded, color: theme.accentColor, size: 22),
          ),
        ],
      ),
    );
  }

  // ── INFO CARD (Location + Bearing) ──────────────────────
  Widget _buildInfoCard(QiblaProvider qibla, LocationProvider locProvider, ThemeProvider theme) {
    final dirLabel = QiblaCompassService.getDirectionLabel(qibla.qiblaDirection);

    String locationName = 'Konum alınıyor...';
    if (locProvider.currentLocation != null) {
      locationName = '${locProvider.currentLocation!.district}, ${locProvider.currentLocation!.city}';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        borderRadius: BorderRadius.circular(20),
        child: Row(
          children: [
            // Location icon
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.accentColor.withValues(alpha: 0.2),
                    theme.accentColor.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.mosque_rounded, color: theme.accentColor, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    locationName,
                    style: TextStyle(
                      color: theme.textPrimaryColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Kıble Yönü: ${qibla.qiblaDirection.toStringAsFixed(1)}° $dirLabel',
                    style: TextStyle(
                      color: theme.textSecondaryColor,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            // Degree badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: theme.accentColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${qibla.heading.toStringAsFixed(0)}°',
                style: TextStyle(
                  color: theme.accentColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── MAIN COMPASS ─────────────────────────────────────────
  Widget _buildCompass(QiblaProvider qibla, bool aligned, ThemeProvider theme) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final screenHeight = mediaQuery.size.height;
    final compassSize = math.min(screenWidth * 0.76, math.min(screenHeight * 0.40, 320.0));

    return SizedBox(
      width: compassSize,
      height: compassSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Layer 1: Glow aura (only when aligned)
          if (aligned)
            AnimatedBuilder(
              animation: _glowAnimation,
              builder: (context, child) {
                return Container(
                  width: compassSize + 20,
                  height: compassSize + 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF10B981).withValues(alpha: _glowAnimation.value * 0.6),
                        blurRadius: 40,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                );
              },
            ),

          // Layer 2: Outer ring (golden/emerald gradient)
          Container(
            width: compassSize,
            height: compassSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: SweepGradient(
                colors: aligned
                    ? [
                        const Color(0xFF10B981),
                        const Color(0xFF34D399),
                        const Color(0xFF6EE7B7),
                        const Color(0xFF34D399),
                        const Color(0xFF10B981),
                      ]
                    : [
                        const Color(0xFFD4AF37),
                        const Color(0xFFF5D060),
                        const Color(0xFFD4AF37),
                        const Color(0xFFB8860B),
                        const Color(0xFFD4AF37),
                      ],
              ),
              boxShadow: [
                BoxShadow(
                  color: (aligned ? const Color(0xFF10B981) : const Color(0xFFD4AF37))
                      .withValues(alpha: 0.3),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),

          // Layer 3: Inner dark circle (compass face)
          Container(
            width: compassSize - 12,
            height: compassSize - 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: theme.isLightMode
                    ? [
                        const Color(0xFFF8FAF9),
                        const Color(0xFFE8F5E9),
                      ]
                    : [
                        const Color(0xFF1A2332),
                        const Color(0xFF0F172A),
                      ],
              ),
              border: Border.all(
                color: (aligned ? const Color(0xFF10B981) : const Color(0xFFD4AF37))
                    .withValues(alpha: 0.3),
                width: 2,
              ),
            ),
          ),

          // Layer 4: Rotating compass dial with markings
          Transform.rotate(
            angle: -qibla.heading * math.pi / 180,
            child: SizedBox(
              width: compassSize - 30,
              height: compassSize - 30,
              child: CustomPaint(
                painter: _CompassDialPainter(
                  isLightMode: theme.isLightMode,
                  accentColor: theme.accentColor,
                ),
              ),
            ),
          ),

          // Layer 5: Cardinal direction labels (rotate with dial)
          Transform.rotate(
            angle: -qibla.heading * math.pi / 180,
            child: SizedBox(
              width: compassSize - 50,
              height: compassSize - 50,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  _buildCardinalLabel('N', 0, compassSize - 50, theme, isNorth: true),
                  _buildCardinalLabel('E', 90, compassSize - 50, theme),
                  _buildCardinalLabel('S', 180, compassSize - 50, theme),
                  _buildCardinalLabel('W', 270, compassSize - 50, theme),
                ],
              ),
            ),
          ),

          // Layer 6: Kaaba icon on the edge (rotates to point at Mecca)
          Transform.rotate(
            angle: (qibla.relativeQiblaAngle) * math.pi / 180,
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 14.0),
                child: AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: aligned ? _pulseAnimation.value : 1.0,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: aligned ? const Color(0xFF10B981) : const Color(0xFFD4AF37),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.8),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (aligned ? const Color(0xFF10B981) : const Color(0xFFD4AF37))
                                  .withValues(alpha: 0.5),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            '🕋',
                            style: TextStyle(fontSize: 22),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          // Layer 7: Fixed Center Arrow (Points UP to the top of the phone)
          SizedBox(
            width: compassSize,
            height: compassSize,
            child: CustomPaint(
              painter: _CenterArrowPainter(
                aligned: aligned,
                accentColor: aligned ? const Color(0xFF10B981) : theme.accentColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Cardinal Direction Label ─────────────────────────────
  Widget _buildCardinalLabel(String label, double angleDeg, double dialSize, ThemeProvider theme,
      {bool isNorth = false}) {
    final angleRad = angleDeg * math.pi / 180;
    final radius = dialSize / 2 - 28;
    final dx = radius * math.sin(angleRad);
    final dy = -radius * math.cos(angleRad);

    return Transform.translate(
      offset: Offset(dx, dy),
      child: Transform.rotate(
        angle: 0, // Keep text upright relative to dial rotation
        child: Text(
          label,
          style: TextStyle(
            color: isNorth
                ? const Color(0xFFEF4444)
                : theme.textPrimaryColor.withValues(alpha: 0.8),
            fontSize: isNorth ? 22 : 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }


  // ── BOTTOM STATS ─────────────────────────────────────────
  Widget _buildBottomStats(QiblaProvider qibla, ThemeProvider theme) {
    final dirLabel = QiblaCompassService.getDirectionLabel(qibla.heading);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              icon: Icons.navigation_rounded,
              label: 'Pusula Yönü',
              value: '${qibla.heading.toStringAsFixed(1)}° $dirLabel',
              theme: theme,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.track_changes_rounded,
              label: 'Kıbleye Fark',
              value: '${qibla.angularDifference.toStringAsFixed(1)}°',
              theme: theme,
              highlight: qibla.isAligned,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required ThemeProvider theme,
    bool highlight = false,
  }) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: BorderRadius.circular(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (highlight ? const Color(0xFF10B981) : theme.accentColor)
                  .withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: highlight ? const Color(0xFF10B981) : theme.accentColor,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: theme.textSecondaryColor,
                    fontSize: 11,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: highlight ? const Color(0xFF10B981) : theme.textPrimaryColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── CALIBRATION WARNING ──────────────────────────────────
  Widget _buildCalibrationWarning(ThemeProvider theme) {
    return Expanded(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: GlassCard(
            padding: const EdgeInsets.all(24),
            borderRadius: BorderRadius.circular(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.screen_rotation_rounded,
                    color: Color(0xFFF59E0B),
                    size: 48,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Pusula Kalibrasyonu',
                  style: TextStyle(
                    color: theme.textPrimaryColor,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Telefonunuzu havada 8 şeklinde sallayarak pusula sensörünü kalibre edin.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: theme.textSecondaryColor,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                // Animated 8 figure icon
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 2 * math.pi),
                  duration: const Duration(seconds: 3),
                  builder: (context, value, child) {
                    return Transform.rotate(
                      angle: math.sin(value) * 0.3,
                      child: const Text('∞', style: TextStyle(fontSize: 48, color: Color(0xFFF59E0B))),
                    );
                  },
                  onEnd: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── CELEBRATION OVERLAY ──────────────────────────────────
  Widget _buildCelebrationOverlay(ThemeProvider theme) {
    return AnimatedBuilder(
      animation: _alignCelebrationController,
      builder: (context, child) {
        final opacity = _alignCelebrationController.value < 0.5
            ? _alignCelebrationController.value * 2
            : 2.0 - _alignCelebrationController.value * 2;

        return IgnorePointer(
          child: Center(
            child: Opacity(
              opacity: opacity.clamp(0.0, 1.0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF10B981), Color(0xFF059669)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF10B981).withValues(alpha: 0.4),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🕋', style: TextStyle(fontSize: 40)),
                    const SizedBox(height: 8),
                    const Text(
                      'Kıble Yönü Doğru!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Mekke\'ye doğru yöneldiniz',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 14,
                      ),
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
}

// ═══════════════════════════════════════════════════════════
// CUSTOM PAINTERS
// ═══════════════════════════════════════════════════════════

/// Draws the compass dial markings (degree ticks + intermediate labels)
class _CompassDialPainter extends CustomPainter {
  final bool isLightMode;
  final Color accentColor;

  _CompassDialPainter({required this.isLightMode, required this.accentColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Draw degree ticks
    for (int i = 0; i < 360; i += 2) {
      final isCardinal = i % 90 == 0;
      final isMajor = i % 30 == 0;
      final isMinor = i % 10 == 0;

      double tickLength;
      double tickWidth;
      Color tickColor;

      if (isCardinal) {
        tickLength = 18;
        tickWidth = 3;
        tickColor = i == 0
            ? const Color(0xFFEF4444) // North = Red
            : (isLightMode ? const Color(0xFF1B5E20) : Colors.white);
      } else if (isMajor) {
        tickLength = 14;
        tickWidth = 2;
        tickColor = isLightMode
            ? const Color(0xFF2E7D32).withValues(alpha: 0.7)
            : Colors.white.withValues(alpha: 0.6);
      } else if (isMinor) {
        tickLength = 10;
        tickWidth = 1.5;
        tickColor = isLightMode
            ? const Color(0xFF2E7D32).withValues(alpha: 0.4)
            : Colors.white.withValues(alpha: 0.35);
      } else {
        tickLength = 5;
        tickWidth = 0.8;
        tickColor = isLightMode
            ? const Color(0xFF2E7D32).withValues(alpha: 0.2)
            : Colors.white.withValues(alpha: 0.15);
      }

      final angle = i * math.pi / 180;
      final outerPoint = Offset(
        center.dx + (radius - 4) * math.sin(angle),
        center.dy - (radius - 4) * math.cos(angle),
      );
      final innerPoint = Offset(
        center.dx + (radius - 4 - tickLength) * math.sin(angle),
        center.dy - (radius - 4 - tickLength) * math.cos(angle),
      );

      canvas.drawLine(
        outerPoint,
        innerPoint,
        Paint()
          ..color = tickColor
          ..strokeWidth = tickWidth
          ..strokeCap = StrokeCap.round,
      );

      // Draw degree numbers at 30° intervals (except cardinals)
      if (isMajor && !isCardinal) {
        final textPainter = TextPainter(
          text: TextSpan(
            text: '$i°',
            style: TextStyle(
              color: isLightMode
                  ? const Color(0xFF2E7D32).withValues(alpha: 0.6)
                  : Colors.white.withValues(alpha: 0.5),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
          textDirection: ui.TextDirection.ltr,
        )..layout();

        final textRadius = radius - 30;
        final textCenter = Offset(
          center.dx + textRadius * math.sin(angle) - textPainter.width / 2,
          center.dy - textRadius * math.cos(angle) - textPainter.height / 2,
        );

        canvas.save();
        canvas.translate(textCenter.dx + textPainter.width / 2, textCenter.dy + textPainter.height / 2);
        canvas.rotate(angle);
        canvas.translate(-textPainter.width / 2, -textPainter.height / 2);
        textPainter.paint(canvas, Offset.zero);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CompassDialPainter oldDelegate) =>
      oldDelegate.isLightMode != isLightMode;
}

/// Draws the fixed center arrow pointing UP
class _CenterArrowPainter extends CustomPainter {
  final bool aligned;
  final Color accentColor;

  _CenterArrowPainter({required this.aligned, required this.accentColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Arrow pointing up (towards 0°) from the center
    final arrowLength = radius - 55;
    final arrowTip = Offset(center.dx, center.dy - arrowLength);
    final arrowLeft = Offset(center.dx - 14, center.dy - arrowLength + 28);
    final arrowRight = Offset(center.dx + 14, center.dy - arrowLength + 28);
    final arrowBottom = Offset(center.dx, center.dy + 15);

    final path = Path()
      ..moveTo(arrowTip.dx, arrowTip.dy)
      ..lineTo(arrowLeft.dx, arrowLeft.dy)
      ..lineTo(center.dx - 6, center.dy - arrowLength + 28)
      ..lineTo(center.dx - 6, arrowBottom.dy)
      ..lineTo(center.dx + 6, arrowBottom.dy)
      ..lineTo(center.dx + 6, center.dy - arrowLength + 28)
      ..lineTo(arrowRight.dx, arrowRight.dy)
      ..close();

    // Shadow
    canvas.drawPath(
      path.shift(const Offset(0, 4)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // Arrow Body
    canvas.drawPath(
      path,
      Paint()
        ..color = accentColor
        ..style = PaintingStyle.fill,
    );
    
    // Center pin
    canvas.drawCircle(
      center,
      10,
      Paint()
        ..color = accentColor
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      center,
      6,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill,
    );

    // Glow dot at tip
    canvas.drawCircle(
      arrowTip,
      4,
      Paint()
        ..color = Colors.white
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawCircle(
      arrowTip,
      3,
      Paint()..color = accentColor,
    );
  }

  @override
  bool shouldRepaint(covariant _CenterArrowPainter oldDelegate) =>
      oldDelegate.aligned != aligned;
}

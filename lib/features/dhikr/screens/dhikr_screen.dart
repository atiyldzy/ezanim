import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/dhikr_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/glass_card.dart';
import '../widgets/dhikr_library.dart';
import '../../../features/tools/models/dhikr_model.dart';
import '../../../core/utils/navigation_utils.dart';
import '../../achievements/providers/achievements_provider.dart';
import '../../../core/services/ad_service.dart';
import '../../premium/providers/premium_provider.dart';

class DhikrScreen extends StatefulWidget {
  const DhikrScreen({super.key});

  @override
  State<DhikrScreen> createState() => _DhikrScreenState();
}

class _DhikrScreenState extends State<DhikrScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _tapController;
  late AnimationController _celebrationController;
  late Animation<double> _tapAnimation;

  bool _showCelebration = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2000))
      ..repeat(reverse: true);

    _tapController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 100));
    _tapAnimation = Tween<double>(begin: 1.0, end: 0.94).animate(
        CurvedAnimation(parent: _tapController, curve: Curves.easeInOut));

    _celebrationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500));

    // Load default dhikr
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<DhikrProvider>();
      if (provider.activeDhikr == null) {
        provider.selectDhikr(DhikrLibrary.presets.first);
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _tapController.dispose();
    _celebrationController.dispose();
    super.dispose();
  }

  void _onTap(DhikrProvider provider) {
    // 1. Instant tactile vibration & audio feedback
    if (provider.isVibrationEnabled) {
      HapticFeedback.mediumImpact();
    }
    if (provider.isSoundEnabled) {
      SystemSound.play(SystemSoundType.click);
    }

    // 2. Animate tap smoothly without blocking
    _tapController.forward().then((_) {
      if (mounted) _tapController.reverse();
    });

    // 3. Increment counter
    provider.increment();

    if (provider.counter >= 100) {
      try {
        context.read<AchievementsProvider>().unlock(context, 'dhikr_master');
      } catch (_) {}
    }

    // 4. Check goal reached
    final dhikr = provider.activeDhikr;
    if (dhikr != null &&
        dhikr.targetCount > 0 &&
        provider.counter > 0 &&
        provider.counter % dhikr.targetCount == 0) {
      if (provider.isVibrationEnabled) {
        HapticFeedback.heavyImpact();
      }
      _triggerCelebration();
    }
  }

  void _triggerCelebration() {
    setState(() => _showCelebration = true);
    _celebrationController.forward(from: 0).then((_) {
      if (mounted) setState(() => _showCelebration = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DhikrProvider>(
      builder: (context, provider, child) {
        final dhikr = provider.activeDhikr;
        final progress = (dhikr != null && dhikr.targetCount > 0)
            ? (provider.counter % dhikr.targetCount) / dhikr.targetCount
            : 0.0;

        return Scaffold(
          body: Stack(
            children: [
              // Background gradient
              Container(
                decoration: context.watch<ThemeProvider>().currentDecoration,
              ),

              SafeArea(
                child: Column(
                  children: [
                    // ── App Bar ─────────────────────────────────────────
                    _buildAppBar(context, provider),

                    // ── Active Dhikr Info ───────────────────────────────
                    if (dhikr != null) _buildDhikrInfo(dhikr),

                    const SizedBox(height: 8),

                    // ── Circular Progress + Tap Button (with Ads) ───────
                    Expanded(
                      child: Row(
                        children: [
                          Consumer<PremiumProvider>(
                            builder: (context, premiumProv, child) {
                              if (premiumProv.isPro) return const SizedBox.shrink();
                              return const VerticalAdBannerWidget();
                            },
                          ),
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                return SingleChildScrollView(
                                  physics: const BouncingScrollPhysics(),
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const SizedBox(height: 8),
                                        // Circular arc progress
                                        _buildCircularCounter(provider, progress),

                                        const SizedBox(height: 20),

                                        // Lap row
                                        _buildLapRow(provider, dhikr),
                                        const SizedBox(height: 8),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          Consumer<PremiumProvider>(
                            builder: (context, premiumProv, child) {
                              if (premiumProv.isPro) return const SizedBox.shrink();
                              return const VerticalAdBannerWidget();
                            },
                          ),
                        ],
                      ),
                    ),

                    // ── Controls Row ────────────────────────────────────
                    _buildControlsRow(provider),

                    const SizedBox(height: 12),

                    // ── Dhikr Preset Selector ───────────────────────────
                    _buildPresetSelector(provider),

                    const SizedBox(height: 12),
                  ],
                ),
              ),

              // ── Celebration Overlay ─────────────────────────────────
              if (_showCelebration) _buildCelebrationOverlay(),
            ],
          ),
        );
      },
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  Widget _buildAppBar(BuildContext context, DhikrProvider provider) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => NavigationUtils.safePop(context),
            child: Icon(Icons.arrow_back_ios, color: themeProvider.textPrimaryColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Zikirmatik',
              style: TextStyle(
                  color: themeProvider.textPrimaryColor,
                  fontSize: 22,
                  fontWeight: FontWeight.bold),
            ),
          ),
          // Vibration toggle
          GestureDetector(
            onTap: () =>
                provider.toggleVibration(!provider.isVibrationEnabled),
            child: Icon(
              provider.isVibrationEnabled
                  ? Icons.vibration
                  : Icons.phonelink_erase,
              color: provider.isVibrationEnabled
                  ? AppColors.accentGlowCyan
                  : themeProvider.textSecondaryColor,
            ),
          ),
          const SizedBox(width: 16),
          // Add custom dhikr
          GestureDetector(
            onTap: () => _showAddDhikrSheet(context, provider),
            child: Icon(Icons.add_circle_outline, color: themeProvider.textPrimaryColor),
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  Widget _buildDhikrInfo(DhikrModel dhikr) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            Text(
              dhikr.arabicText,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: themeProvider.textPrimaryColor,
                fontSize: 24,
                fontFamily: 'Scheherazade',
                height: 1.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              dhikr.title,
              style: const TextStyle(
                  color: AppColors.accentGlowAmber,
                  fontSize: 15,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              dhikr.meaning,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  Widget _buildCircularCounter(DhikrProvider provider, double progress) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return GestureDetector(
      onTapDown: (_) => _onTap(provider),
      child: ScaleTransition(
        scale: _tapAnimation,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer glow ring
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentGlowCyan.withValues(alpha: 0.25),
                    blurRadius: 32,
                    spreadRadius: 6,
                  ),
                ],
              ),
            ),

            // Arc progress
            SizedBox(
              width: 190,
              height: 190,
              child: CustomPaint(
                painter: _ArcPainter(progress: progress),
              ),
            ),

            // Glass tap button
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: themeProvider.isLightMode ? Colors.black.withValues(alpha: 0.05) : Colors.white.withValues(alpha: 0.07),
                border: Border.all(
                    color: themeProvider.isLightMode ? Colors.black.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.15), width: 2),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${provider.counter}',
                    style: TextStyle(
                      color: themeProvider.textPrimaryColor,
                      fontSize: 46,
                      fontWeight: FontWeight.bold,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Dokunun',
                    style: TextStyle(
                        color: themeProvider.textSecondaryColor,
                        fontSize: 13,
                        letterSpacing: 1.2),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  Widget _buildLapRow(DhikrProvider provider, DhikrModel? dhikr) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: _StatChip(
            label: 'Tur',
            value: '${provider.lap}',
            icon: Icons.loop,
            color: AppColors.accentGlowAmber,
          ),
        ),
        const SizedBox(width: 12),
        if (dhikr != null && dhikr.targetCount > 0)
          Flexible(
            child: _StatChip(
              label: 'Hedef',
              value: '${dhikr.targetCount}',
              icon: Icons.flag,
              color: AppColors.accentGlowCyan,
            ),
          ),
      ],
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  Widget _buildControlsRow(DhikrProvider provider) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Reset button
        Flexible(
          child: GlassActionButton(
            icon: Icons.refresh,
            label: 'Sıfırla',
            color: Colors.redAccent,
            onTap: () {
              HapticFeedback.mediumImpact();
              provider.reset();
            },
          ),
        ),
        const SizedBox(width: 12),
        // Sound toggle
        Flexible(
          child: GlassActionButton(
            icon: provider.isSoundEnabled ? Icons.volume_up : Icons.volume_off,
            label: provider.isSoundEnabled ? 'Ses Açık' : 'Ses Kapalı',
            color: provider.isSoundEnabled
                ? AppColors.accentGlowCyan
                : themeProvider.textSecondaryColor,
            onTap: () => provider.toggleSound(!provider.isSoundEnabled),
          ),
        ),
      ],
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  Widget _buildPresetSelector(DhikrProvider provider) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: DhikrLibrary.presets.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = DhikrLibrary.presets[index];
          final isActive = provider.activeDhikr?.id == item.id;
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              provider.selectDhikr(item);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.accentGlowCyan.withValues(alpha: 0.2)
                    : themeProvider.isLightMode ? Colors.black.withValues(alpha: 0.06) : Colors.white.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: isActive
                      ? AppColors.accentGlowCyan
                      : themeProvider.isLightMode ? Colors.black.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.15),
                ),
              ),
              child: Text(
                item.title,
                style: TextStyle(
                  color: isActive ? AppColors.accentGlowCyan : themeProvider.textSecondaryColor,
                  fontWeight:
                      isActive ? FontWeight.bold : FontWeight.normal,
                  fontSize: 14,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  Widget _buildCelebrationOverlay() {
    return Positioned.fill(
      child: IgnorePointer(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Lottie placeholder — replace with real asset in production
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.amber.withValues(alpha: 0.1),
              ),
              child: const Icon(Icons.star, color: Colors.amber, size: 80),
            ),
            const SizedBox(height: 16),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: AppColors.accentGlowAmber, width: 1.5),
              ),
              child: const Text(
                'Mâşâallah! 🎉\nHedef tamamlandı!',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  void _showAddDhikrSheet(BuildContext context, DhikrProvider provider) {
    final titleCtrl = TextEditingController();
    final arabicCtrl = TextEditingController();
    final countCtrl = TextEditingController(text: '33');
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: BoxDecoration(
            color: themeProvider.isLightMode ? Colors.white : const Color(0xFF1E1E2E),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Özel Zikir Ekle',
                  style: TextStyle(
                      color: themeProvider.textPrimaryColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _SheetField(ctrl: titleCtrl, hint: 'Zikir adı (Türkçe)'),
              const SizedBox(height: 10),
              _SheetField(
                  ctrl: arabicCtrl,
                  hint: 'Arapça metin (opsiyonel)',
                  isArabic: true),
              const SizedBox(height: 10),
              _SheetField(
                  ctrl: countCtrl,
                  hint: 'Hedef sayı',
                  keyboardType: TextInputType.number),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentGlowCyan.withValues(alpha: 0.2),
                  foregroundColor: AppColors.accentGlowCyan,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  side: const BorderSide(color: AppColors.accentGlowCyan),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  if (titleCtrl.text.trim().isEmpty) return;
                  final custom = DhikrModel(
                    id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                    title: titleCtrl.text.trim(),
                    arabicText: arabicCtrl.text.trim(),
                    meaning: '',
                    targetCount: int.tryParse(countCtrl.text) ?? 33,
                    currentCount: 0,
                    lapCount: 0,
                  );
                  provider.selectDhikr(custom);
                  Navigator.pop(ctx);
                },
                child: const Text('Ekle & Başla',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Arc progress painter
// ─────────────────────────────────────────────────────────────────────────────
class _ArcPainter extends CustomPainter {
  final double progress;
  const _ArcPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
        center: Offset(size.width / 2, size.height / 2),
        radius: size.width / 2);

    // Background track
    canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi,
        false,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.08)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round);

    // Progress arc
    if (progress > 0) {
      canvas.drawArc(
          rect,
          -math.pi / 2,
          2 * math.pi * progress,
          false,
          Paint()
            ..shader = const LinearGradient(
              colors: [AppColors.accentGlowCyan, AppColors.accentGlowAmber],
            ).createShader(rect)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 8
            ..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(covariant _ArcPainter old) => old.progress != progress;
}

// ─────────────────────────────────────────────────────────────────────────────
// Small reusable widgets
// ─────────────────────────────────────────────────────────────────────────────
class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatChip(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      borderRadius: BorderRadius.circular(16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(value,
                      maxLines: 1,
                      style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 18)),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label,
                      maxLines: 1,
                      style:
                          TextStyle(color: themeProvider.textSecondaryColor, fontSize: 11)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class GlassActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const GlassActionButton(
      {super.key,
      required this.icon,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: GlassCard(
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          borderRadius: BorderRadius.circular(50),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label,
                      maxLines: 1,
                      style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w600,
                          fontSize: 14)),
                ),
              ),
            ],
          ),
        ),
      );
}

class _SheetField extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;
  final bool isArabic;
  final TextInputType? keyboardType;
  const _SheetField(
      {required this.ctrl,
      required this.hint,
      this.isArabic = false,
      this.keyboardType});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      textAlign: isArabic ? TextAlign.right : TextAlign.left,
      style: TextStyle(color: themeProvider.textPrimaryColor),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: themeProvider.textSecondaryColor),
        filled: true,
        fillColor: themeProvider.isLightMode ? Colors.black.withValues(alpha: 0.06) : Colors.white.withValues(alpha: 0.07),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
      ),
    );
  }
}

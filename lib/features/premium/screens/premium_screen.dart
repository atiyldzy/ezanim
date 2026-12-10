import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hive/hive.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/glass_card.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/progress_sync_service.dart';
import '../../achievements/providers/achievements_provider.dart';
import '../providers/premium_provider.dart';

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  final AuthService _authService = AuthService();
  bool _isSigningIn = false;

  void _handlePlanTap(BuildContext context, {required bool isMonthly}) async {
    final user = Supabase.instance.client.auth.currentUser;
    
    if (user == null) {
      // Guest user detected, prompt them to sign in first
      _showLoginRequiredDialog(context, isMonthly: isMonthly);
      return;
    }

    _executePurchase(context, isMonthly: isMonthly);
  }

  Future<void> _executePurchase(BuildContext context, {required bool isMonthly}) async {
    final premiumProv = Provider.of<PremiumProvider>(context, listen: false);
    try {
      if (isMonthly) {
        await premiumProv.buyMonthlyPlan();
      } else {
        await premiumProv.buyYearlyPlan();
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Satın alma hatası veya iptal edildi.')),
        );
      }
    }
  }

  void _showLoginRequiredDialog(BuildContext context, {required bool isMonthly}) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.lock_outline_rounded, color: Colors.amber, size: 24),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Oturum Açın',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: const Text(
          'Pro plana geçebilmek ve aboneliğinizi güvenceye almak için Google hesabınızla giriş yapmanız gerekmektedir.\n\nGiriş yaptıktan sonra aboneliğiniz tüm cihazlarınızda geçerli olacaktır.',
          style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Vazgeç', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(ctx);
              await _performGoogleSignInFromPaywall(isMonthly: isMonthly);
            },
            icon: const Icon(Icons.login, size: 18),
            label: const Text('Google ile Giriş Yap', style: TextStyle(fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: themeProvider.accentColor,
              foregroundColor: Colors.black87,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _performGoogleSignInFromPaywall({required bool isMonthly}) async {
    setState(() => _isSigningIn = true);
    try {
      await _authService.signInWithGoogle();
      
      final box = Hive.box('settingsBox');
      await box.put('isLoggedIn', true);
      await box.put('isGuest', false);

      await _authService.syncUserProfile();

      if (!mounted) return;
      final achProv = context.read<AchievementsProvider>();
      await ProgressSyncService().pullFromCloud(achProv);
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Giriş başarılı! Satın alma başlatılıyor...'),
          backgroundColor: Colors.green,
        ),
      );

      setState(() => _isSigningIn = false);
      _executePurchase(context, isMonthly: isMonthly);
    } catch (e) {
      debugPrint('Paywall Google Login Error: $e');
      if (mounted) {
        setState(() => _isSigningIn = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Giriş yapılamadı: ${e.toString().contains("iptal") ? "İşlem iptal edildi." : "Lütfen tekrar deneyin."}'),
            backgroundColor: Colors.orange.shade800,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final premiumProv = Provider.of<PremiumProvider>(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Ezanım Pro', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: themeProvider.currentDecoration,
        child: SafeArea(
          child: _isSigningIn
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Colors.amber),
                      SizedBox(height: 16),
                      Text('Giriş yapılıyor...', style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Icon Header
                      const SizedBox(height: 20),
                      Icon(Icons.workspace_premium, size: 80, color: Colors.amber.shade400),
                      const SizedBox(height: 16),
                      Text(
                        'Reklamsız ve Kesintisiz\nBir Deneyim',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: themeProvider.textPrimaryColor,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 32),
                      
                      // Pro Features
                      _buildFeatureRow(context, Icons.block, 'Tüm reklamları kaldırın'),
                      _buildFeatureRow(context, Icons.support_agent, 'Öncelikli destek hattı'),
                      _buildFeatureRow(context, Icons.favorite, 'Geliştirme ekibine destek olun'),
                      const SizedBox(height: 40),

                      if (premiumProv.isPro) ...[
                        GlassCard(
                          padding: const EdgeInsets.all(24),
                          borderRadius: BorderRadius.circular(24),
                          child: Column(
                            children: [
                              Icon(Icons.verified, color: Colors.green.shade400, size: 48),
                              const SizedBox(height: 16),
                              Text(
                                'Tebrikler, Ezanım Pro kullanıcısısınız!',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: themeProvider.textPrimaryColor, fontSize: 18),
                              )
                            ],
                          ),
                        ),
                      ] else ...[
                        // Subscription Cards
                        _buildPlanCard(
                          context,
                          title: 'Aylık Plan',
                          price: '50 ₺',
                          duration: '/ ay',
                          isPopular: false,
                          onTap: () => _handlePlanTap(context, isMonthly: true),
                        ),
                        const SizedBox(height: 16),
                        _buildPlanCard(
                          context,
                          title: 'Yıllık Plan',
                          price: '500 ₺',
                          duration: '/ yıl',
                          isPopular: true,
                          onTap: () => _handlePlanTap(context, isMonthly: false),
                        ),
                        const SizedBox(height: 24),
                        
                        // Support with Ads
                        const Divider(color: Colors.white24),
                        const SizedBox(height: 24),
                        Text(
                          'Veya Ücretsiz Destek Olun',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: themeProvider.textPrimaryColor, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => premiumProv.watchRewardedAd(context),
                          icon: const Icon(Icons.volunteer_activism),
                          label: const Text('Sadaka Ver (Reklam İzle)'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: themeProvider.accentColor.withValues(alpha: 0.8),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildFeatureRow(BuildContext context, IconData icon, String text) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.amber.shade400, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: themeProvider.textPrimaryColor, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard(BuildContext context, {required String title, required String price, required String duration, required bool isPopular, required VoidCallback onTap}) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: isPopular ? LinearGradient(colors: [Colors.amber.shade400, Colors.orange.shade600]) : null,
          color: isPopular ? null : Colors.white10,
        ),
        child: GlassCard(
          padding: const EdgeInsets.all(20),
          borderRadius: BorderRadius.circular(22),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isPopular) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('En Avantajlı', style: TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Text(title, style: TextStyle(color: themeProvider.textPrimaryColor, fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(price, style: TextStyle(color: themeProvider.textPrimaryColor, fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 4),
                  Text(duration, style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 14)),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}

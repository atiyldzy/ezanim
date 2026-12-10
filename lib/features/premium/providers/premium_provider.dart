import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/iap_service.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

class PremiumProvider extends ChangeNotifier {
  bool _isPro = false;
  
  bool get isPro => _isPro;

  final IAPService _iapService = IAPService();

  PremiumProvider() {
    _loadStatus();
    _initIAP();
  }

  void _initIAP() {
    _iapService.init((productId) {
      // Called when purchase or restore succeeds
      upgradeToPro();
    });
  }

  List<ProductDetails> get iapProducts => _iapService.products;

  void _loadStatus() async {
    final box = Hive.box('settingsBox');
    _isPro = box.get('isPro', defaultValue: false) as bool;
    notifyListeners();

    // Sync with Supabase if logged in
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      try {
        final data = await Supabase.instance.client
            .from('profiles')
            .select('plan_type')
            .eq('id', user.id)
            .single();
        
        final planType = data['plan_type'] as String?;
        final isProServer = planType == 'pro';
        if (_isPro != isProServer) {
          _isPro = isProServer;
          await box.put('isPro', _isPro);
          notifyListeners();
        }
      } catch (e) {
        debugPrint('Error fetching plan_type from Supabase: $e');
      }
    }
  }

  Future<void> upgradeToPro() async {
    final box = Hive.box('settingsBox');
    await box.put('isPro', true);
    _isPro = true;
    notifyListeners();

    // Update Supabase
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client
            .from('profiles')
            .update({'plan_type': 'pro', 'updated_at': DateTime.now().toIso8601String()})
            .eq('id', user.id);
      } catch (e) {
        debugPrint('Error upgrading to Pro on Supabase: $e');
      }
    }
  }

  Future<void> buyMonthlyPlan() async {
    final products = _iapService.products;
    final product = products.firstWhere(
      (p) => p.id == IAPService.monthlyPlanId,
      orElse: () => throw Exception('Product not found'),
    );
    await _iapService.buyProduct(product);
  }

  Future<void> buyYearlyPlan() async {
    final products = _iapService.products;
    final product = products.firstWhere(
      (p) => p.id == IAPService.yearlyPlanId,
      orElse: () => throw Exception('Product not found'),
    );
    await _iapService.buyProduct(product);
  }

  Future<void> restorePurchases() async {
    await _iapService.restorePurchases();
  }

  Future<void> watchRewardedAd(BuildContext context) async {
    // Mock Rewarded Ad Viewer
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Reklam İzleniyor...', style: TextStyle(color: Colors.white)),
        content: const SizedBox(
          height: 100,
          child: Center(child: CircularProgressIndicator(color: Colors.amber)),
        ),
      ),
    );

    await Future.delayed(const Duration(seconds: 3));
    if (context.mounted) {
      Navigator.pop(context); // Close dialog
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Allah razı olsun! Desteğiniz için teşekkür ederiz.'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}

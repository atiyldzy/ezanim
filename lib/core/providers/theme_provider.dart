import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../theme/app_colors.dart';

class ThemeProvider extends ChangeNotifier {
  String _themeMode = 'Koyu (Dark)';
  String _activePrayerSlot = 'isha'.tr();
  Color? _customAccentColor;

  ThemeProvider() {
    final box = Hive.box('settingsBox');
    final saved = box.get('themeMode', defaultValue: 'Koyu (Dark)') as String;
    // Map legacy values to new themes
    if (saved == 'Glassmorphism' || saved == 'System' || saved == 'Dark') {
      _themeMode = 'Koyu (Dark)';
    } else {
      _themeMode = saved;
    }
    
    final savedColor = box.get('customAccentColor') as int?;
    if (savedColor != null) {
      _customAccentColor = Color(savedColor);
    }
  }

  void setThemeMode(String mode) {
    _themeMode = mode;
    final box = Hive.box('settingsBox');
    box.put('themeMode', mode);
    notifyListeners();
  }

  void setCustomAccentColor(Color? color) {
    _customAccentColor = color;
    final box = Hive.box('settingsBox');
    if (color == null) {
      box.delete('customAccentColor');
    } else {
      box.put('customAccentColor', color.toARGB32());
    }
    notifyListeners();
  }

  String get themeMode => _themeMode;
  Color? get customAccentColor => _customAccentColor;

  bool get isLightMode => _themeMode == 'Yeşil & Beyaz';

  Color get cardColor {
    switch (_themeMode) {
      case 'Yeşil & Beyaz':
        return AppColors.emeraldLightCard;
      case 'Yeşil & Siyah':
        return AppColors.oledCard;
      case 'Koyu (Dark)':
      default:
        return AppColors.sleekDarkCard;
    }
  }

  Color get accentColor {
    if (_customAccentColor != null) return _customAccentColor!;
    
    switch (_themeMode) {
      case 'Yeşil & Beyaz':
        return AppColors.emeraldLightAccent;
      case 'Yeşil & Siyah':
        return AppColors.oledAccent;
      case 'Koyu (Dark)':
      default:
        return AppColors.sleekDarkAccent;
    }
  }

  Color get textPrimaryColor {
    switch (_themeMode) {
      case 'Yeşil & Beyaz':
        return AppColors.emeraldLightTextPrimary;
      case 'Yeşil & Siyah':
        return AppColors.oledTextPrimary;
      case 'Koyu (Dark)':
      default:
        return AppColors.sleekDarkTextPrimary;
    }
  }

  Color get textSecondaryColor {
    switch (_themeMode) {
      case 'Yeşil & Beyaz':
        return AppColors.emeraldLightTextSecondary;
      case 'Yeşil & Siyah':
        return AppColors.oledTextSecondary;
      case 'Koyu (Dark)':
      default:
        return AppColors.sleekDarkTextSecondary;
    }
  }

  BoxDecoration get currentDecoration {
    return BoxDecoration(
      gradient: currentGradient,
      image: const DecorationImage(
        image: AssetImage('assets/images/islamic_pattern.png'),
        repeat: ImageRepeat.repeat,
        opacity: 0.05,
      ),
    );
  }

  LinearGradient get currentGradient {
    switch (_themeMode) {
      case 'Yeşil & Beyaz':
        return const LinearGradient(
          colors: [AppColors.emeraldLightBgStart, AppColors.emeraldLightBgEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'Yeşil & Siyah':
        return const LinearGradient(
          colors: [AppColors.oledBgStart, AppColors.oledBgEnd],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case 'Koyu (Dark)':
      default:
        return _getGradientForSlot(_activePrayerSlot);
    }
  }

  void updateThemeForSlot(String activePrayerSlot) {
    _activePrayerSlot = activePrayerSlot;
    notifyListeners();
  }

  // Modern sleek dark gradients without yellow/orange!
  static LinearGradient _getGradientForSlot(String slot) {
    switch (slot) {
      case 'imsak':
        return const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E1B4B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'sunrise':
        return const LinearGradient(
          colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'dhuhr':
        return const LinearGradient(
          colors: [Color(0xFF0C4A6E), Color(0xFF0F172A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'asr':
        return const LinearGradient(
          colors: [Color(0xFF164E63), Color(0xFF0F172A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'maghrib':
        return const LinearGradient(
          colors: [Color(0xFF311B92), Color(0xFF0F172A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'isha':
      default:
        return const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF111827)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }
}

import 'package:flutter/material.dart';

class AppColors {
  // Legacy / Common
  static const Color backgroundDark = Color(0xFF121826);
  static const Color backgroundSlate = Color(0xFF1E293B);
  
  static const Color glassWhite = Color(0x1AFFFFFF);
  static const Color glassWhiteStrong = Color(0x33FFFFFF);
  static const Color glassBlack = Color(0x33000000);
  
  static const Color accentGlowCyan = Color(0xFF00E5FF);
  static const Color accentGlowAmber = Color(0xFF00FF87); // Replaced orange/amber with Emerald green glow
  
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xB3FFFFFF);

  // ── 1. Yeşil & Beyaz (Emerald Light) ──────────────────────────────────
  static const Color emeraldLightBgStart = Color(0xFFE8F5E9); // Soft Green Cream
  static const Color emeraldLightBgEnd = Color(0xFFC8E6C9); // Matte Light Green
  static const Color emeraldLightCard = Color(0xFFF1F8E9); // Soft Cream/Matte White
  static const Color emeraldLightAccent = Color(0xFF2E7D32); // Emerald Green
  static const Color emeraldLightTextPrimary = Color(0xFF1B5E20); // Dark Emerald
  static const Color emeraldLightTextSecondary = Color(0xFF388E3C);

  // ── 2. Koyu (Sleek Dark) ──────────────────────────────────────────────
  static const Color sleekDarkBgStart = Color(0xFF0F172A);
  static const Color sleekDarkBgEnd = Color(0xFF121826);
  static const Color sleekDarkCard = Color(0x331E293B);
  static const Color sleekDarkAccent = Color(0xFF38BDF8);
  static const Color sleekDarkTextPrimary = Color(0xFFFFFFFF);
  static const Color sleekDarkTextSecondary = Color(0xFF94A3B8);

  // ── 3. Yeşil & Siyah (Emerald Dark / OLED) ─────────────────────────────
  static const Color oledBgStart = Color(0xFF000000); // OLED Black
  static const Color oledBgEnd = Color(0xFF051009); // Very Dark Olive
  static const Color oledCard = Color(0xD3112015); // Matte Olive/Emerald Card
  static const Color oledAccent = Color(0xFF10B981); // Matte Emerald
  static const Color oledTextPrimary = Color(0xFFFFFFFF); // High contrast white
  static const Color oledTextSecondary = Color(0xFFD1FAE5); // Soft white/green tint
}

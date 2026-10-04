import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════
// 🎨 TEMA PALETTE
// ═══════════════════════════════════════════════════════════
class AppThemePalette {
  final String id;
  final String name;
  final String emoji;
  final String description;
  final Color primary;
  final Color primaryDark;
  final Color primaryLight;
  final Color accent;
  final Color bg;
  final Color bgCard;
  final Color bgSoft;
  final Color textDark;
  final Color textMedium;
  final Color textLight;
  final Color success;
  final Color warning;
  final Color danger;
  final Color coral;
  final Color mint;
  final LinearGradient primaryGradient;
  final LinearGradient accentGradient;
  final LinearGradient bgGradient;

  const AppThemePalette({
    required this.id,
    required this.name,
    required this.emoji,
    required this.description,
    required this.primary,
    required this.primaryDark,
    required this.primaryLight,
    required this.accent,
    required this.bg,
    required this.bgCard,
    required this.bgSoft,
    required this.textDark,
    required this.textMedium,
    required this.textLight,
    required this.success,
    required this.warning,
    required this.danger,
    required this.coral,
    required this.mint,
    required this.primaryGradient,
    required this.accentGradient,
    required this.bgGradient,
  });
}

// ═══════════════════════════════════════════════════════════
// 🎨 DAFTAR SEMUA TEMA
// ═══════════════════════════════════════════════════════════
class MonevaThemes {
  // ═══ 1. LAVENDER DREAM (Default) ═══
  static const lavenderDream = AppThemePalette(
    id: 'lavender_dream',
    name: 'Lavender Dream',
    emoji: '💜',
    description: 'Lembut & menenangkan',
    primary: Color(0xFF9B7FD4),
    primaryDark: Color(0xFF7A5FB8),
    primaryLight: Color(0xFFE6E0F5),
    accent: Color(0xFFFFB6C1),
    bg: Color(0xFFFAF8FF),
    bgCard: Color(0xFFFFFFFF),
    bgSoft: Color(0xFFF3EFFF),
    textDark: Color(0xFF4A4458),
    textMedium: Color(0xFF7A7189),
    textLight: Color(0xFFB0A8BD),
    success: Color(0xFF7DCEA0),
    warning: Color(0xFFFFCC80),
    danger: Color(0xFFE57373),
    coral: Color(0xFFFF8B94),
    mint: Color(0xFFA8E6CF),
    primaryGradient: LinearGradient(
      colors: [Color(0xFFB8A9D9), Color(0xFFD4C5F0)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    accentGradient: LinearGradient(
      colors: [Color(0xFFFFB6C1), Color(0xFFFFD4DC)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    bgGradient: LinearGradient(
      colors: [Color(0xFFB8A9D9), Color(0xFFD4C5F0), Color(0xFFFFD4DC)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  // ═══ 2. SAKURA PINK ═══
  static const sakuraPink = AppThemePalette(
    id: 'sakura_pink',
    name: 'Sakura Pink',
    emoji: '🌸',
    description: 'Feminin & manis',
    primary: Color(0xFFFF7FA3),
    primaryDark: Color(0xFFE55A85),
    primaryLight: Color(0xFFFFE0EB),
    accent: Color(0xFFFFB6C1),
    bg: Color(0xFFFFF5F8),
    bgCard: Color(0xFFFFFFFF),
    bgSoft: Color(0xFFFFEBF1),
    textDark: Color(0xFF5C3A47),
    textMedium: Color(0xFF8B6875),
    textLight: Color(0xFFC4A4AE),
    success: Color(0xFF7DCEA0),
    warning: Color(0xFFFFCC80),
    danger: Color(0xFFE57373),
    coral: Color(0xFFE57388),
    mint: Color(0xFFA8E6CF),
    primaryGradient: LinearGradient(
      colors: [Color(0xFFFF9BB5), Color(0xFFFFC4D4)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    accentGradient: LinearGradient(
      colors: [Color(0xFFFFB6C1), Color(0xFFFFE0EB)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    bgGradient: LinearGradient(
      colors: [Color(0xFFFF7FA3), Color(0xFFFFB6C1), Color(0xFFFFE0EB)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  // ═══ 3. OCEAN BREEZE ═══
  static const oceanBreeze = AppThemePalette(
    id: 'ocean_breeze',
    name: 'Ocean Breeze',
    emoji: '🌊',
    description: 'Segar & tenang',
    primary: Color(0xFF4A90E2),
    primaryDark: Color(0xFF2E6BB8),
    primaryLight: Color(0xFFD6E8FA),
    accent: Color(0xFF7ED6DF),
    bg: Color(0xFFF2F9FF),
    bgCard: Color(0xFFFFFFFF),
    bgSoft: Color(0xFFE1F0FB),
    textDark: Color(0xFF2C3E50),
    textMedium: Color(0xFF5A7184),
    textLight: Color(0xFF9BB1C4),
    success: Color(0xFF52C41A),
    warning: Color(0xFFFAAD14),
    danger: Color(0xFFFF4D4F),
    coral: Color(0xFFFF7875),
    mint: Color(0xFF95DE64),
    primaryGradient: LinearGradient(
      colors: [Color(0xFF5BA3F5), Color(0xFF8CC5FF)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    accentGradient: LinearGradient(
      colors: [Color(0xFF7ED6DF), Color(0xFFB8E9EE)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    bgGradient: LinearGradient(
      colors: [Color(0xFF4A90E2), Color(0xFF7ED6DF), Color(0xFFD6E8FA)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  // ═══ 4. COFFEE WARM ═══
  static const coffeeWarm = AppThemePalette(
    id: 'coffee_warm',
    name: 'Coffee Warm',
    emoji: '☕',
    description: 'Hangat & cozy',
    primary: Color(0xFFB8875C),
    primaryDark: Color(0xFF8B6342),
    primaryLight: Color(0xFFF0E1D2),
    accent: Color(0xFFE8B88F),
    bg: Color(0xFFFDF8F3),
    bgCard: Color(0xFFFFFFFF),
    bgSoft: Color(0xFFF5E6D3),
    textDark: Color(0xFF4A342A),
    textMedium: Color(0xFF7A5A48),
    textLight: Color(0xFFB89880),
    success: Color(0xFF7DCEA0),
    warning: Color(0xFFFFCC80),
    danger: Color(0xFFE57373),
    coral: Color(0xFFD97560),
    mint: Color(0xFFA8E6CF),
    primaryGradient: LinearGradient(
      colors: [Color(0xFFC9A07A), Color(0xFFE0C4A8)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    accentGradient: LinearGradient(
      colors: [Color(0xFFE8B88F), Color(0xFFF5D9BC)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    bgGradient: LinearGradient(
      colors: [Color(0xFFB8875C), Color(0xFFE8B88F), Color(0xFFF5E6D3)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  // ═══ 5. MIDNIGHT DARK ═══
  static const midnightDark = AppThemePalette(
    id: 'midnight_dark',
    name: 'Midnight Dark',
    emoji: '🌙',
    description: 'Elegan malam',
    primary: Color(0xFF9B7FD4),
    primaryDark: Color(0xFFB8A9D9),
    primaryLight: Color(0xFF3A2F5C),
    accent: Color(0xFFFF8FA3),
    bg: Color(0xFF1A1625),
    bgCard: Color(0xFF252038),
    bgSoft: Color(0xFF2E2742),
    textDark: Color(0xFFF5F3FA),
    textMedium: Color(0xFFB8B0C8),
    textLight: Color(0xFF7A7290),
    success: Color(0xFF6BCB9A),
    warning: Color(0xFFFFCC80),
    danger: Color(0xFFEF5350),
    coral: Color(0xFFFF7B85),
    mint: Color(0xFF6BCB9A),
    primaryGradient: LinearGradient(
      colors: [Color(0xFF9B7FD4), Color(0xFFB8A9D9)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    accentGradient: LinearGradient(
      colors: [Color(0xFFFF8FA3), Color(0xFFFFB6C1)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    bgGradient: LinearGradient(
      colors: [Color(0xFF1A1625), Color(0xFF252038), Color(0xFF3A2F5C)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  // ═══ SEMUA TEMA ═══
  static const List<AppThemePalette> all = [
    lavenderDream,
    sakuraPink,
    oceanBreeze,
    coffeeWarm,
    midnightDark,
  ];

  // ═══ CARI TEMA BY ID ═══
  static AppThemePalette byId(String id) {
    return all.firstWhere(
      (t) => t.id == id,
      orElse: () => lavenderDream,
    );
  }
}

// ═══════════════════════════════════════════════════════════
// 🎨 LEGACY: AppColors (biar tidak error di file lama)
// ═══════════════════════════════════════════════════════════
class AppColors {
  static const Color primary = Color(0xFF9B7FD4);
  static const Color primaryDark = Color(0xFF8B7AB8);
  static const Color primaryLight = Color(0xFFE6E0F5);
  static const Color accent = Color(0xFFFFB6C1);
  static const Color accentDark = Color(0xFFFF8FA3);
  static const Color gold = Color(0xFFFFD700);
  static const Color mint = Color(0xFFA8E6CF);
  static const Color coral = Color(0xFFFF8B94);
  static const Color bg = Color(0xFFFAF8FF);
  static const Color bgCard = Color(0xFFFFFFFF);
  static const Color bgSoft = Color(0xFFF3EFFF);
  static const Color textDark = Color(0xFF4A4458);
  static const Color textMedium = Color(0xFF7A7189);
  static const Color textLight = Color(0xFFB0A8BD);
  static const Color success = Color(0xFF7DCEA0);
  static const Color warning = Color(0xFFFFCC80);
  static const Color danger = Color(0xFFE57373);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFB8A9D9), Color(0xFFD4C5F0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient pinkGradient = LinearGradient(
    colors: [Color(0xFFFFB6C1), Color(0xFFFFD4DC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFFD700), Color(0xFFFFE97F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

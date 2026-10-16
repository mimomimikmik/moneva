import 'package:flutter/material.dart';

class AppThemeData {
  final String id;
  final String name;
  final String emoji; // ikon tema
  final String description; // deskripsi singkat

  // Warna
  final Color primary;
  final Color primaryDark;
  final Color primaryLight;
  final Color accent;
  final Color accentDark;
  final Color gold;
  final Color mint;
  final Color coral;
  final Color bg;
  final Color bgCard;
  final Color bgSoft;
  final Color textDark;
  final Color textMedium;
  final Color textLight;
  final Color success;
  final Color warning;
  final Color danger;

  // Gradient
  final LinearGradient primaryGradient;
  final LinearGradient pinkGradient;
  final LinearGradient goldGradient;

  const AppThemeData({
    required this.id,
    required this.name,
    required this.emoji,
    required this.description,
    required this.primary,
    required this.primaryDark,
    required this.primaryLight,
    required this.accent,
    required this.accentDark,
    required this.gold,
    required this.mint,
    required this.coral,
    required this.bg,
    required this.bgCard,
    required this.bgSoft,
    required this.textDark,
    required this.textMedium,
    required this.textLight,
    required this.success,
    required this.warning,
    required this.danger,
    required this.primaryGradient,
    required this.pinkGradient,
    required this.goldGradient,
  });

  bool get isDark => bg.computeLuminance() < 0.5;
}

class AppThemes {
  // ═══════════════════════════════════════════════════════
  // 1. 💜 LAVENDER DREAM (default)
  // ═══════════════════════════════════════════════════════
  static const lavender = AppThemeData(
    id: 'lavender',
    name: 'Lavender Dream',
    emoji: '💜',
    description: 'Lembut & feminin',
    primary: Color(0xFF9B7FD4),
    primaryDark: Color(0xFF8B7AB8),
    primaryLight: Color(0xFFE6E0F5),
    accent: Color(0xFFFFB6C1),
    accentDark: Color(0xFFFF8FA3),
    gold: Color(0xFFFFD700),
    mint: Color(0xFFA8E6CF),
    coral: Color(0xFFFF8B94),
    bg: Color(0xFFFAF8FF),
    bgCard: Color(0xFFFFFFFF),
    bgSoft: Color(0xFFF3EFFF),
    textDark: Color(0xFF4A4458),
    textMedium: Color(0xFF7A7189),
    textLight: Color(0xFFB0A8BD),
    success: Color(0xFF7DCEA0),
    warning: Color(0xFFFFCC80),
    danger: Color(0xFFE57373),
    primaryGradient: LinearGradient(
      colors: [Color(0xFFB8A9D9), Color(0xFFD4C5F0)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    pinkGradient: LinearGradient(
      colors: [Color(0xFFFFB6C1), Color(0xFFFFD4DC)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    goldGradient: LinearGradient(
      colors: [Color(0xFFFFD700), Color(0xFFFFE97F)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  // ═══════════════════════════════════════════════════════
  // 2. 🌙 MIDNIGHT DARK
  // ═══════════════════════════════════════════════════════
  static const midnight = AppThemeData(
    id: 'midnight',
    name: 'Midnight Dark',
    emoji: '🌙',
    description: 'Gelap & nyaman di mata',
    primary: Color(0xFF8B7AB8),
    primaryDark: Color(0xFF6B5A98),
    primaryLight: Color(0xFF3A3550),
    accent: Color(0xFFE8A0B0),
    accentDark: Color(0xFFC97A8C),
    gold: Color(0xFFE8C547),
    mint: Color(0xFF7DCEA0),
    coral: Color(0xFFFF8B94),
    bg: Color(0xFF1A1625),
    bgCard: Color(0xFF252032),
    bgSoft: Color(0xFF2E2838),
    textDark: Color(0xFFF5F0FF),
    textMedium: Color(0xFFB8AED0),
    textLight: Color(0xFF7A7190),
    success: Color(0xFF7DCEA0),
    warning: Color(0xFFFFCC80),
    danger: Color(0xFFE57373),
    primaryGradient: LinearGradient(
      colors: [Color(0xFF8B7AB8), Color(0xFF6B5A98)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    pinkGradient: LinearGradient(
      colors: [Color(0xFFE8A0B0), Color(0xFFC97A8C)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    goldGradient: LinearGradient(
      colors: [Color(0xFFE8C547), Color(0xFFB89C2E)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  // ═══════════════════════════════════════════════════════
  // 3. 🍓 STRAWBERRY MILK (Hand-drawn Cute)
  // ═══════════════════════════════════════════════════════
  static const strawberry = AppThemeData(
    id: 'strawberry',
    name: 'Strawberry Milk',
    emoji: '🍓',
    description: 'Manis & menggemaskan',
    primary: Color(0xFFFF6B8A), // pink strawberry
    primaryDark: Color(0xFFD94A6A),
    primaryLight: Color(0xFFFFE0E7),
    accent: Color(0xFFB5EAD7), // mint cream
    accentDark: Color(0xFF7DC9A8),
    gold: Color(0xFFFFD93D),
    mint: Color(0xFFB5EAD7),
    coral: Color(0xFFFF8FA3),
    bg: Color(0xFFFFF5F7), // putih susu strawberry
    bgCard: Color(0xFFFFFFFF),
    bgSoft: Color(0xFFFFEBF0),
    textDark: Color(0xFF5C2A35),
    textMedium: Color(0xFF9A5C68),
    textLight: Color(0xFFC99FA7),
    success: Color(0xFF7DCEA0),
    warning: Color(0xFFFFCC80),
    danger: Color(0xFFE57373),
    primaryGradient: LinearGradient(
      colors: [Color(0xFFFF8FA3), Color(0xFFFFC2CE)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    pinkGradient: LinearGradient(
      colors: [Color(0xFFFFB6C1), Color(0xFFFFE0E7)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    goldGradient: LinearGradient(
      colors: [Color(0xFFFFD93D), Color(0xFFFFF0A0)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  // ═══════════════════════════════════════════════════════
  // 4. 🥬 MINT GARDEN (Hand-drawn Cute)
  // ═══════════════════════════════════════════════════════
  static const mintGarden = AppThemeData(
    id: 'mint',
    name: 'Mint Garden',
    emoji: '🥬',
    description: 'Segar seperti sayur',
    primary: Color(0xFF6BCB77), // hijau daun
    primaryDark: Color(0xFF4A9E56),
    primaryLight: Color(0xFFDCF5E0),
    accent: Color(0xFFFFD93D), // kuning lemon
    accentDark: Color(0xFFD4B100),
    gold: Color(0xFFFFD93D),
    mint: Color(0xFFA8E6CF),
    coral: Color(0xFFFF8B94),
    bg: Color(0xFFF3FCF4),
    bgCard: Color(0xFFFFFFFF),
    bgSoft: Color(0xFFE3F5E6),
    textDark: Color(0xFF2C4A33),
    textMedium: Color(0xFF5C7A63),
    textLight: Color(0xFF9CB0A1),
    success: Color(0xFF6BCB77),
    warning: Color(0xFFFFCC80),
    danger: Color(0xFFE57373),
    primaryGradient: LinearGradient(
      colors: [Color(0xFF6BCB77), Color(0xFFA8E6CF)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    pinkGradient: LinearGradient(
      colors: [Color(0xFFB5EAD7), Color(0xFFDCF5E0)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    goldGradient: LinearGradient(
      colors: [Color(0xFFFFD93D), Color(0xFFFFF0A0)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  // ═══════════════════════════════════════════════════════
  // 5. 🍑 SUNNY PEACH (Hand-drawn Cute)
  // ═══════════════════════════════════════════════════════
  static const peach = AppThemeData(
    id: 'peach',
    name: 'Sunny Peach',
    emoji: '🍑',
    description: 'Hangat & cerah',
    primary: Color(0xFFFF9A76), // peach/orange
    primaryDark: Color(0xFFE0734D),
    primaryLight: Color(0xFFFFE5DA),
    accent: Color(0xFF8FD9C4), // toska lembut
    accentDark: Color(0xFF5BB8A0),
    gold: Color(0xFFFFC93C),
    mint: Color(0xFFA8E6CF),
    coral: Color(0xFFFF8B94),
    bg: Color(0xFFFFF8F3),
    bgCard: Color(0xFFFFFFFF),
    bgSoft: Color(0xFFFFEEDF),
    textDark: Color(0xFF5C3A2A),
    textMedium: Color(0xFF9A6B52),
    textLight: Color(0xFFC9A68F),
    success: Color(0xFF7DCEA0),
    warning: Color(0xFFFFCC80),
    danger: Color(0xFFE57373),
    primaryGradient: LinearGradient(
      colors: [Color(0xFFFF9A76), Color(0xFFFFC2A8)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    pinkGradient: LinearGradient(
      colors: [Color(0xFFFFB6C1), Color(0xFFFFE0E7)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    goldGradient: LinearGradient(
      colors: [Color(0xFFFFC93C), Color(0xFFFFE97F)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  // Daftar semua tema
  static const List<AppThemeData> all = [
    lavender,
    midnight,
    strawberry,
    mintGarden,
    peach,
  ];

  static AppThemeData byId(String id) {
    return all.firstWhere(
      (t) => t.id == id,
      orElse: () => lavender,
    );
  }
}

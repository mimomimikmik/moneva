import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ═══════════════════════════════════════════════════════════
// 🎨 THEME PRESETS - 5 TEMA HANDWRITTEN AESTHETIC
// ═══════════════════════════════════════════════════════════

enum AppThemeType {
  kawaiiPink, // 1. Japanese Kawaii - pink + stiker
  journalCream, // 2. Journal Cream - kertas buku vintage
  pastelDoodle, // 3. Pastel Doodle - rainbow pastel + doodle
  bohoEarth, // 4. Boho Earth - earthy natural handwritten
  skyNotebook, // 5. Sky Notebook - biru buku tulis sekolah
}

class ThemePreset {
  final String name;
  final String emoji;
  final String description;

  // Warna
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

  // Gradient
  final LinearGradient primaryGradient;
  final LinearGradient accentGradient;
  final LinearGradient bgGradient;

  // Handwritten style
  final TextStyle Function({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
  }) headingFont;
  final TextStyle Function({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
  }) bodyFont;

  // Decoration
  final String bgDoodleEmoji;
  final double cardRadius;
  final bool hasNotebookLines; // garis buku tulis
  final bool hasDottedBorder; // border titik-titik (untuk tombol)
  final Color decorationInkColor;

  const ThemePreset({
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
    required this.primaryGradient,
    required this.accentGradient,
    required this.bgGradient,
    required this.headingFont,
    required this.bodyFont,
    required this.bgDoodleEmoji,
    required this.decorationInkColor,
    this.cardRadius = 24,
    this.hasNotebookLines = false,
    this.hasDottedBorder = true,
  });
}

class AppThemes {
  // ═══════════════════════════════════════════════════════════
  // 1️⃣ KAWAII PINK — Japanese sticker style
  // ═══════════════════════════════════════════════════════════
  static final kawaiiPink = ThemePreset(
    name: 'Kawaii Pink',
    emoji: '🌸',
    description: 'Japanese sticker aesthetic yang manis & lucu',
    primary: const Color(0xFFFF8FB8),
    primaryDark: const Color(0xFFE86A99),
    primaryLight: const Color(0xFFFFE0EC),
    accent: const Color(0xFFFFD166),
    bg: const Color(0xFFFFF5F8),
    bgCard: const Color(0xFFFFFFFF),
    bgSoft: const Color(0xFFFFEBF1),
    textDark: const Color(0xFF6B3A4C),
    textMedium: const Color(0xFFA06882),
    textLight: const Color(0xFFD4A5B8),
    success: const Color(0xFF9DD9B8),
    warning: const Color(0xFFFFCB77),
    danger: const Color(0xFFFF8B94),
    primaryGradient: const LinearGradient(
      colors: [Color(0xFFFFB6D0), Color(0xFFFFD9E8)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    accentGradient: const LinearGradient(
      colors: [Color(0xFFFFE0EC), Color(0xFFFFF0F5)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    bgGradient: const LinearGradient(
      colors: [Color(0xFFFFF5F8), Color(0xFFFFEBF1)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
    headingFont: _kawaiiHeading,
    bodyFont: _kawaiiBody,
    bgDoodleEmoji: '🌸',
    decorationInkColor: Color(0xFFFFB6D0),
  );

  // ═══════════════════════════════════════════════════════════
  // 2️⃣ JOURNAL CREAM — Kertas buku vintage aesthetic
  // ═══════════════════════════════════════════════════════════
  static final journalCream = ThemePreset(
    name: 'Journal Cream',
    emoji: '📖',
    description: 'Vintage journal aesthetic dengan kertas krem',
    primary: const Color(0xFFD4A574),
    primaryDark: const Color(0xFFA67C52),
    primaryLight: const Color(0xFFF5E6D3),
    accent: const Color(0xFF8B7355),
    bg: const Color(0xFFFAF3E8),
    bgCard: const Color(0xFFFFFDF7),
    bgSoft: const Color(0xFFF5EBDC),
    textDark: const Color(0xFF5C4A3A),
    textMedium: const Color(0xFF8A7561),
    textLight: const Color(0xFFB8A48E),
    success: const Color(0xFF8FB88F),
    warning: const Color(0xFFD9A85C),
    danger: const Color(0xFFC77B7B),
    primaryGradient: const LinearGradient(
      colors: [Color(0xFFE0BA8F), Color(0xFFD4A574)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    accentGradient: const LinearGradient(
      colors: [Color(0xFFF5E6D3), Color(0xFFEAD9C0)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    bgGradient: const LinearGradient(
      colors: [Color(0xFFFAF3E8), Color(0xFFF0E4D0)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
    headingFont: _journalHeading,
    bodyFont: _journalBody,
    bgDoodleEmoji: '🍂',
    decorationInkColor: Color(0xFFB8A48E),
    hasNotebookLines: true,
  );

  // ═══════════════════════════════════════════════════════════
  // 3️⃣ PASTEL DOODLE — Rainbow pastel & doodle
  // ═══════════════════════════════════════════════════════════
  static final pastelDoodle = ThemePreset(
    name: 'Pastel Doodle',
    emoji: '🎨',
    description: 'Pastel rainbow dengan doodle tangan lucu',
    primary: const Color(0xFFB8A9E8),
    primaryDark: const Color(0xFF8B7AC8),
    primaryLight: const Color(0xFFEDE7FA),
    accent: const Color(0xFFFFB8D9),
    bg: const Color(0xFFFDFBFF),
    bgCard: const Color(0xFFFFFFFF),
    bgSoft: const Color(0xFFF5F0FF),
    textDark: const Color(0xFF4A4266),
    textMedium: const Color(0xFF8078A0),
    textLight: const Color(0xFFB8B0CC),
    success: const Color(0xFFB8E8C8),
    warning: const Color(0xFFFFE0A8),
    danger: const Color(0xFFFFB8C8),
    primaryGradient: const LinearGradient(
      colors: [Color(0xFFB8A9E8), Color(0xFFFFB8D9), Color(0xFFB8E0FF)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    accentGradient: const LinearGradient(
      colors: [Color(0xFFFFD9E8), Color(0xFFE0D9FF)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    bgGradient: const LinearGradient(
      colors: [Color(0xFFFDFBFF), Color(0xFFF0EBFF), Color(0xFFFFF0F8)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    headingFont: _pastelHeading,
    bodyFont: _pastelBody,
    bgDoodleEmoji: '✨',
    decorationInkColor: Color(0xFFB8A9E8),
  );

  // ═══════════════════════════════════════════════════════════
  // 4️⃣ BOHO EARTH — Earthy natural handwritten
  // ═══════════════════════════════════════════════════════════
  static final bohoEarth = ThemePreset(
    name: 'Boho Earth',
    emoji: '🌿',
    description: 'Earthy natural dengan nuansa hangat boho',
    primary: const Color(0xFFC88A6B),
    primaryDark: const Color(0xFF9E6A50),
    primaryLight: const Color(0xFFF0DDD0),
    accent: const Color(0xFF8FA878),
    bg: const Color(0xFFFAF5F0),
    bgCard: const Color(0xFFFFFDFA),
    bgSoft: const Color(0xFFF0E6DD),
    textDark: const Color(0xFF4D3A2E),
    textMedium: const Color(0xFF806B5C),
    textLight: const Color(0xFFB8A598),
    success: const Color(0xFF8FB878),
    warning: const Color(0xFFD9A85C),
    danger: const Color(0xFFC77B6B),
    primaryGradient: const LinearGradient(
      colors: [Color(0xFFD9A68A), Color(0xFFC88A6B)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    accentGradient: const LinearGradient(
      colors: [Color(0xFFF0DDD0), Color(0xFFE0C8B8)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    bgGradient: const LinearGradient(
      colors: [Color(0xFFFAF5F0), Color(0xFFF0E6DD)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
    headingFont: _bohoHeading,
    bodyFont: _bohoBody,
    bgDoodleEmoji: '🌿',
    decorationInkColor: Color(0xFFB8A598),
  );

  // ═══════════════════════════════════════════════════════════
  // 5️⃣ SKY NOTEBOOK — Buku tulis sekolah biru
  // ═══════════════════════════════════════════════════════════
  static final skyNotebook = ThemePreset(
    name: 'Sky Notebook',
    emoji: '📘',
    description: 'Buku tulis sekolah dengan garis biru klasik',
    primary: const Color(0xFF7EB6E8),
    primaryDark: const Color(0xFF4A8BC8),
    primaryLight: const Color(0xFFDCEEFB),
    accent: const Color(0xFFFFB8A8),
    bg: const Color(0xFFF5FAFF),
    bgCard: const Color(0xFFFFFFFF),
    bgSoft: const Color(0xFFE5F0FA),
    textDark: const Color(0xFF2E4A6B),
    textMedium: const Color(0xFF5C7A9E),
    textLight: const Color(0xFFA8C0D8),
    success: const Color(0xFF8FD9B8),
    warning: const Color(0xFFFFCB77),
    danger: const Color(0xFFFF9B94),
    primaryGradient: const LinearGradient(
      colors: [Color(0xFF9CCBF0), Color(0xFF7EB6E8)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    accentGradient: const LinearGradient(
      colors: [Color(0xFFDCEEFB), Color(0xFFC8E0F5)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    bgGradient: const LinearGradient(
      colors: [Color(0xFFF5FAFF), Color(0xFFE5F0FA)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
    headingFont: _skyHeading,
    bodyFont: _skyBody,
    bgDoodleEmoji: '📘',
    decorationInkColor: Color(0xFFA8C0D8),
    hasNotebookLines: true,
  );

  static final Map<AppThemeType, ThemePreset> all = {
    AppThemeType.kawaiiPink: kawaiiPink,
    AppThemeType.journalCream: journalCream,
    AppThemeType.pastelDoodle: pastelDoodle,
    AppThemeType.bohoEarth: bohoEarth,
    AppThemeType.skyNotebook: skyNotebook,
  };
}

// ═══════════════════════════════════════════════════════════
// ✍️ FONT HELPERS - Handwritten Fonts dari Google Fonts
// ═══════════════════════════════════════════════════════════

// 1. Kawaii — Patrick Hand (rapi) + Caveat (aksen)
TextStyle _kawaiiHeading(
        {double? fontSize, FontWeight? fontWeight, Color? color}) =>
    GoogleFonts.patrickHand(
      fontSize: fontSize ?? 22,
      fontWeight: fontWeight ?? FontWeight.w400,
      color: color ?? const Color(0xFF6B3A4C),
      letterSpacing: 0.5,
    );

TextStyle _kawaiiBody(
        {double? fontSize, FontWeight? fontWeight, Color? color}) =>
    GoogleFonts.caveat(
      fontSize: fontSize ?? 16,
      fontWeight: fontWeight ?? FontWeight.w500,
      color: color ?? const Color(0xFFA06882),
      letterSpacing: 0.3,
    );

// 2. Journal — Caveat + Gloria Hallelujah
TextStyle _journalHeading(
        {double? fontSize, FontWeight? fontWeight, Color? color}) =>
    GoogleFonts.caveat(
      fontSize: fontSize ?? 24,
      fontWeight: fontWeight ?? FontWeight.w700,
      color: color ?? const Color(0xFF5C4A3A),
      letterSpacing: 0.3,
    );

TextStyle _journalBody(
        {double? fontSize, FontWeight? fontWeight, Color? color}) =>
    GoogleFonts.gloriaHallelujah(
      fontSize: fontSize ?? 13,
      fontWeight: fontWeight ?? FontWeight.w400,
      color: color ?? const Color(0xFF8A7561),
    );

// 3. Pastel Doodle — Indie Flower + Shadows Into Light
TextStyle _pastelHeading(
        {double? fontSize, FontWeight? fontWeight, Color? color}) =>
    GoogleFonts.indieFlower(
      fontSize: fontSize ?? 22,
      fontWeight: fontWeight ?? FontWeight.w400,
      color: color ?? const Color(0xFF4A4266),
      letterSpacing: 0.4,
    );

TextStyle _pastelBody(
        {double? fontSize, FontWeight? fontWeight, Color? color}) =>
    GoogleFonts.shadowsIntoLight(
      fontSize: fontSize ?? 16,
      fontWeight: fontWeight ?? FontWeight.w400,
      color: color ?? const Color(0xFF8078A0),
      letterSpacing: 0.3,
    );

// 4. Boho Earth — Kalam + Shadows Into Light
TextStyle _bohoHeading(
        {double? fontSize, FontWeight? fontWeight, Color? color}) =>
    GoogleFonts.kalam(
      fontSize: fontSize ?? 22,
      fontWeight: fontWeight ?? FontWeight.w700,
      color: color ?? const Color(0xFF4D3A2E),
      letterSpacing: 0.3,
    );

TextStyle _bohoBody({double? fontSize, FontWeight? fontWeight, Color? color}) =>
    GoogleFonts.shadowsIntoLight(
      fontSize: fontSize ?? 16,
      fontWeight: fontWeight ?? FontWeight.w400,
      color: color ?? const Color(0xFF806B5C),
    );

// 5. Sky Notebook — Amatic SC + Patrick Hand
TextStyle _skyHeading(
        {double? fontSize, FontWeight? fontWeight, Color? color}) =>
    GoogleFonts.amaticSc(
      fontSize: fontSize != null ? fontSize * 1.3 : 28,
      fontWeight: fontWeight ?? FontWeight.w700,
      color: color ?? const Color(0xFF2E4A6B),
      letterSpacing: 1.0,
    );

TextStyle _skyBody({double? fontSize, FontWeight? fontWeight, Color? color}) =>
    GoogleFonts.patrickHand(
      fontSize: fontSize ?? 16,
      fontWeight: fontWeight ?? FontWeight.w400,
      color: color ?? const Color(0xFF5C7A9E),
      letterSpacing: 0.3,
    );

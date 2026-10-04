import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'color_themes.dart';
import 'theme_manager.dart';

// ═══════════════════════════════════════════════════════════
// 🎨 TEXT STYLES — Pakai warna dari ThemeManager
// ═══════════════════════════════════════════════════════════
class AppTextStyles {
  static TextStyle get heading1 => GoogleFonts.quicksand(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: ThemeManager.textDark,
      );

  static TextStyle get heading2 => GoogleFonts.quicksand(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: ThemeManager.textDark,
      );

  static TextStyle get heading3 => GoogleFonts.quicksand(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: ThemeManager.textDark,
      );

  static TextStyle get body => GoogleFonts.nunito(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: ThemeManager.textMedium,
      );

  static TextStyle get bodyBold => GoogleFonts.nunito(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: ThemeManager.textDark,
      );

  static TextStyle get caption => GoogleFonts.nunito(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: ThemeManager.textLight,
      );

  static TextStyle get money => GoogleFonts.quicksand(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        color: ThemeManager.textDark,
      );

  static TextStyle get moneySmall => GoogleFonts.quicksand(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: ThemeManager.textDark,
      );
}

// ═══════════════════════════════════════════════════════════
// 🎨 BUILD THEME DARI PALETTE
// ═══════════════════════════════════════════════════════════
ThemeData buildThemeFromPalette(AppThemePalette p) {
  return ThemeData(
    useMaterial3: true,
    brightness: p.id == 'midnight_dark' ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: p.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: p.primary,
      brightness: p.id == 'midnight_dark' ? Brightness.dark : Brightness.light,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: p.bg,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Quicksand',
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: p.textDark,
      ),
      iconTheme: IconThemeData(color: p.textDark),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: p.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        textStyle:
            GoogleFonts.quicksand(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    cardTheme: CardThemeData(
      color: p.bgCard,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.bgCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}

// ═══ LEGACY ═══
ThemeData buildAppTheme() => buildThemeFromPalette(MonevaThemes.lavenderDream);

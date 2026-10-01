import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ═══════════════════════════════════════════════════════════
// 🎨 PALET WARNA LAVENDER DREAM
// ═══════════════════════════════════════════════════════════
class AppColors {
  // Warna utama
  static const Color primary = Color(0xFF9B7FD4); // Lavender
  static const Color primaryDark = Color(0xFF8B7AB8); // Lavender gelap
  static const Color primaryLight = Color(0xFFE6E0F5); // Lavender muda

  // Aksen
  static const Color accent = Color(0xFFFFB6C1); // Pink pastel
  static const Color accentDark = Color(0xFFFF8FA3); // Pink tua
  static const Color gold = Color(0xFFFFD700); // Gold
  static const Color mint = Color(0xFFA8E6CF); // Mint (pemasukan)
  static const Color coral = Color(0xFFFF8B94); // Coral (pengeluaran)

  // Background
  static const Color bg = Color(0xFFFAF8FF); // Background utama
  static const Color bgCard = Color(0xFFFFFFFF); // Card putih
  static const Color bgSoft = Color(0xFFF3EFFF); // Lavender soft

  // Text
  static const Color textDark = Color(0xFF4A4458); // Text utama
  static const Color textMedium = Color(0xFF7A7189); // Text medium
  static const Color textLight = Color(0xFFB0A8BD); // Text secondary

  // Status
  static const Color success = Color(0xFF7DCEA0);
  static const Color warning = Color(0xFFFFCC80);
  static const Color danger = Color(0xFFE57373);

  // Gradient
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

// ═══════════════════════════════════════════════════════════
// 📝 TEXT STYLES
// ═══════════════════════════════════════════════════════════
class AppTextStyles {
  static TextStyle heading1 = GoogleFonts.quicksand(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textDark,
  );

  static TextStyle heading2 = GoogleFonts.quicksand(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.textDark,
  );

  static TextStyle heading3 = GoogleFonts.quicksand(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textDark,
  );

  static TextStyle body = GoogleFonts.nunito(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textMedium,
  );

  static TextStyle bodyBold = GoogleFonts.nunito(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.textDark,
  );

  static TextStyle caption = GoogleFonts.nunito(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textLight,
  );

  static TextStyle money = GoogleFonts.quicksand(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: AppColors.textDark,
  );

  static TextStyle moneySmall = GoogleFonts.quicksand(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textDark,
  );
}

// ═══════════════════════════════════════════════════════════
// 🎨 THEME DATA
// ═══════════════════════════════════════════════════════════
ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.bg,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: AppTextStyles.heading3,
      iconTheme: const IconThemeData(color: AppColors.textDark),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        textStyle: GoogleFonts.quicksand(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.bgCard,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
  );
}

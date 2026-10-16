import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ═══════════════════════════════════════════════════════════
// 🎨 LIGHT COLORS — LAVENDER DREAM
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

// ═══════════════════════════════════════════════════════════
// 🌙 DARK COLORS — MIDNIGHT LAVENDER
// ═══════════════════════════════════════════════════════════
class DarkColors {
  static const Color primary = Color(0xFFB8A9D9);
  static const Color primaryDark = Color(0xFF9B7FD4);
  static const Color primaryLight = Color(0xFF2D2640);

  static const Color accent = Color(0xFFFFB6C1);
  static const Color accentDark = Color(0xFFFF8FA3);
  static const Color gold = Color(0xFFFFD700);
  static const Color mint = Color(0xFFA8E6CF);
  static const Color coral = Color(0xFFFF8B94);

  static const Color bg = Color(0xFF15121F);
  static const Color bgCard = Color(0xFF221D33);
  static const Color bgSoft = Color(0xFF2A2440);

  static const Color textDark = Color(0xFFF5F2FF);
  static const Color textMedium = Color(0xFFC5BEE0);
  static const Color textLight = Color(0xFF8B82A8);

  static const Color success = Color(0xFF7DCEA0);
  static const Color warning = Color(0xFFFFCC80);
  static const Color danger = Color(0xFFE57373);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF4A3F6B), Color(0xFF6B5B8F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient pinkGradient = LinearGradient(
    colors: [Color(0xFF5C3A4A), Color(0xFF7A4F5E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFF8B7020), Color(0xFFB8932E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// ═══════════════════════════════════════════════════════════
// 🎨 DYNAMIC COLOR HELPER
// Pakai: context.colors.bg  → otomatis ambil sesuai tema aktif
// ═══════════════════════════════════════════════════════════
class DynamicColors {
  final bool isDark;
  const DynamicColors(this.isDark);

  Color get primary => isDark ? DarkColors.primary : AppColors.primary;
  Color get primaryDark =>
      isDark ? DarkColors.primaryDark : AppColors.primaryDark;
  Color get primaryLight =>
      isDark ? DarkColors.primaryLight : AppColors.primaryLight;

  Color get accent => isDark ? DarkColors.accent : AppColors.accent;
  Color get accentDark => isDark ? DarkColors.accentDark : AppColors.accentDark;
  Color get gold => isDark ? DarkColors.gold : AppColors.gold;
  Color get mint => isDark ? DarkColors.mint : AppColors.mint;
  Color get coral => isDark ? DarkColors.coral : AppColors.coral;

  Color get bg => isDark ? DarkColors.bg : AppColors.bg;
  Color get bgCard => isDark ? DarkColors.bgCard : AppColors.bgCard;
  Color get bgSoft => isDark ? DarkColors.bgSoft : AppColors.bgSoft;

  Color get textDark => isDark ? DarkColors.textDark : AppColors.textDark;
  Color get textMedium => isDark ? DarkColors.textMedium : AppColors.textMedium;
  Color get textLight => isDark ? DarkColors.textLight : AppColors.textLight;

  Color get success => isDark ? DarkColors.success : AppColors.success;
  Color get warning => isDark ? DarkColors.warning : AppColors.warning;
  Color get danger => isDark ? DarkColors.danger : AppColors.danger;

  LinearGradient get primaryGradient =>
      isDark ? DarkColors.primaryGradient : AppColors.primaryGradient;
  LinearGradient get pinkGradient =>
      isDark ? DarkColors.pinkGradient : AppColors.pinkGradient;
  LinearGradient get goldGradient =>
      isDark ? DarkColors.goldGradient : AppColors.goldGradient;
}

extension ThemeContextX on BuildContext {
  DynamicColors get colors =>
      DynamicColors(Theme.of(this).brightness == Brightness.dark);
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
// ☀️ LIGHT THEME
// ═══════════════════════════════════════════════════════════
ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        textStyle: GoogleFonts.quicksand(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.bgCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
    ),
    dividerColor: AppColors.primaryLight,
    iconTheme: const IconThemeData(color: AppColors.textDark),
  );
}

// ═══════════════════════════════════════════════════════════
// 🌙 DARK THEME
// ═══════════════════════════════════════════════════════════
ThemeData buildAppDarkTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: DarkColors.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: DarkColors.primary,
      brightness: Brightness.dark,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: DarkColors.bg,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.quicksand(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: DarkColors.textDark,
      ),
      iconTheme: const IconThemeData(color: DarkColors.textDark),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: DarkColors.primary,
        foregroundColor: DarkColors.bg,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        textStyle: GoogleFonts.quicksand(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: DarkColors.bgCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
    ),
    dividerColor: DarkColors.bgSoft,
    iconTheme: const IconThemeData(color: DarkColors.textDark),
    dialogTheme: DialogThemeData(
      backgroundColor: DarkColors.bgCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: DarkColors.bg,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: DarkColors.bgSoft,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
}

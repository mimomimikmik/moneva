import 'package:flutter/material.dart';
import 'color_themes.dart';

// ═══════════════════════════════════════════════════════════
// 🎨 THEME MANAGER — Global state untuk tema aktif
// ═══════════════════════════════════════════════════════════
class ThemeManager {
  static final ValueNotifier<AppThemePalette> current =
      ValueNotifier<AppThemePalette>(MonevaThemes.lavenderDream);

  static AppThemePalette get theme => current.value;

  static void setTheme(String id) {
    current.value = MonevaThemes.byId(id);
  }

  // ═══ Helper akses warna (shortcut) ═══
  static Color get primary => theme.primary;
  static Color get primaryDark => theme.primaryDark;
  static Color get primaryLight => theme.primaryLight;
  static Color get accent => theme.accent;
  static Color get bg => theme.bg;
  static Color get bgCard => theme.bgCard;
  static Color get bgSoft => theme.bgSoft;
  static Color get textDark => theme.textDark;
  static Color get textMedium => theme.textMedium;
  static Color get textLight => theme.textLight;

  // ═══ STATUS COLORS (BARU) ═══
  static Color get success => theme.success;
  static Color get warning => theme.warning;
  static Color get danger => theme.danger;
  static Color get coral => theme.coral;
  static Color get mint => theme.mint;

  // ═══ GRADIENTS ═══
  static LinearGradient get primaryGradient => theme.primaryGradient;
  static LinearGradient get accentGradient => theme.accentGradient;
  static LinearGradient get bgGradient => theme.bgGradient;
}

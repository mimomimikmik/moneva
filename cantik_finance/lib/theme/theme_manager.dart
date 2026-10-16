import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'color_themes.dart';

// ═══════════════════════════════════════════════════════════
// 🎨 THEME MANAGER — Global state untuk tema aktif
// ═══════════════════════════════════════════════════════════
class ThemeManager {
  static final ValueNotifier<AppThemePalette> current =
      ValueNotifier<AppThemePalette>(MonevaThemes.lavenderDream);

  static AppThemePalette get theme => current.value;

  // ⬇️ Ubah jadi async & simpan ke Hive
  static Future<void> setTheme(String id) async {
    current.value = MonevaThemes.byId(id);
    try {
      final box = Hive.box('settings');
      await box.put('theme_id', id);
    } catch (e) {
      debugPrint('[THEME] Gagal simpan tema: $e');
    }
  }

  // static void setTheme(String id) {
  //   current.value = MonevaThemes.byId(id);
  // }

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

import 'package:flutter/material.dart';
import 'database_service.dart';

// ═══════════════════════════════════════════════════════════
// 🎨 THEME MODE
// ═══════════════════════════════════════════════════════════
enum AppThemeMode {
  light,
  dark,
  system,
}

extension AppThemeModeInfo on AppThemeMode {
  String get id => name;

  String get title {
    switch (this) {
      case AppThemeMode.light:
        return 'Terang';
      case AppThemeMode.dark:
        return 'Gelap';
      case AppThemeMode.system:
        return 'Ikuti Sistem';
    }
  }

  String get subtitle {
    switch (this) {
      case AppThemeMode.light:
        return 'Selalu pakai tema terang';
      case AppThemeMode.dark:
        return 'Selalu pakai tema gelap';
      case AppThemeMode.system:
        return 'Ikuti pengaturan HP';
    }
  }

  String get emoji {
    switch (this) {
      case AppThemeMode.light:
        return '☀️';
      case AppThemeMode.dark:
        return '🌙';
      case AppThemeMode.system:
        return '⚙️';
    }
  }

  ThemeMode get themeMode {
    switch (this) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }
}

// ═══════════════════════════════════════════════════════════
// 💾 THEME SERVICE — simpan tema di Hive
// ═══════════════════════════════════════════════════════════
class ThemeService {
  static const String _key = 'theme_mode';

  static AppThemeMode getCurrentTheme() {
    final saved = DatabaseService.settings.get(_key);
    if (saved == null) return AppThemeMode.light;
    return AppThemeMode.values.firstWhere(
      (t) => t.id == saved,
      orElse: () => AppThemeMode.light,
    );
  }

  static Future<void> setTheme(AppThemeMode theme) async {
    await DatabaseService.settings.put(_key, theme.id);
  }
}

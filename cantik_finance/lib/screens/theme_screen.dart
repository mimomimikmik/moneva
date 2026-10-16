import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart';
import '../services/theme_service.dart';

class ThemeScreen extends StatelessWidget {
  const ThemeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.bg,
      appBar: AppBar(
        title: const Text('🎨 Pengaturan Tema'),
        backgroundColor: context.colors.bg,
      ),
      body: ValueListenableBuilder(
        valueListenable: DatabaseService.settings.listenable(),
        builder: (context, _, __) {
          final current = ThemeService.getCurrentTheme();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Pilih tema aplikasi',
                style: AppTextStyles.bodyBold.copyWith(
                  color: context.colors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tema akan tersimpan otomatis dan tetap aktif walau app ditutup',
                style: AppTextStyles.caption.copyWith(
                  color: context.colors.textLight,
                ),
              ),
              const SizedBox(height: 20),
              ...AppThemeMode.values.map((theme) {
                final isSelected = theme == current;
                return _buildThemeCard(context, theme, isSelected);
              }),
            ],
          );
        },
      ),
    );
  }

  Widget _buildThemeCard(
    BuildContext context,
    AppThemeMode theme,
    bool isSelected,
  ) {
    return GestureDetector(
      onTap: () => ThemeService.setTheme(theme),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.colors.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: isSelected
              ? Border.all(color: context.colors.primary, width: 2)
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: context.colors.primaryLight,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(
                theme.emoji,
                style: const TextStyle(fontSize: 26),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    theme.title,
                    style: AppTextStyles.bodyBold.copyWith(
                      color: context.colors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    theme.subtitle,
                    style: AppTextStyles.caption.copyWith(
                      color: context.colors.textLight,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: context.colors.success, size: 24),
          ],
        ),
      ),
    );
  }
}

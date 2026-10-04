import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/theme_manager.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ThemeManager.current,
      builder: (context, theme, _) {
        return Scaffold(
          backgroundColor: theme.bg,
          appBar: AppBar(
            title: const Text('ℹ️ Tentang Aplikasi'),
            backgroundColor: theme.bg,
            iconTheme: IconThemeData(color: theme.textDark),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 20),

                // ═══ LOGO ═══
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: theme.primaryGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: theme.primary.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text('🌸', style: TextStyle(fontSize: 60)),
                  ),
                ),
                const SizedBox(height: 20),

                // ═══ APP NAME ═══
                Text(
                  'Keuangan Cantik',
                  style: AppTextStyles.heading2.copyWith(color: theme.textDark),
                ),
                const SizedBox(height: 4),
                Text(
                  'v1.0.0',
                  style: AppTextStyles.caption.copyWith(color: theme.textLight),
                ),
                const SizedBox(height: 20),

                // ═══ DESCRIPTION ═══
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.bgCard,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Aplikasi catat keuangan yang cantik, lucu, dan mudah untuk perempuan Indonesia 💜\n\n'
                    'Dibuat dengan ❤️ untuk membantu kamu lebih sadar ke mana uangmu pergi.',
                    style: AppTextStyles.body.copyWith(
                      color: theme.textMedium,
                      height: 1.6,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 16),

                // ═══ FITUR ═══
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.bgCard,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '✨ Fitur',
                        style: AppTextStyles.bodyBold
                            .copyWith(color: theme.textDark),
                      ),
                      const SizedBox(height: 12),
                      _featureRow('📝', 'Catat transaksi cepat', theme),
                      _featureRow('📅', 'Backdate & future date', theme),
                      _featureRow('🎤', 'Voice input Bahasa Indonesia', theme),
                      _featureRow('📸', 'Scan struk dengan OCR', theme),
                      _featureRow('📊', 'Chart & statistik cantik', theme),
                      _featureRow('🐱', 'Pet virtual & achievement', theme),
                      _featureRow('🎨', '5 tema cantik bisa dipilih', theme),
                      _featureRow('🔒', '100% offline & private', theme),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ═══ DEVELOPER ═══
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.bgCard,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '👨‍💻 Developer',
                        style: AppTextStyles.bodyBold
                            .copyWith(color: theme.textDark),
                      ),
                      const SizedBox(height: 12),
                      _infoRow('🏢', 'HM Production', theme),
                      _infoRow('🌏', 'Indonesia', theme),
                      _infoRow('💜', 'Dibuat dengan Flutter', theme),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ═══ APP INFO ═══
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.bgCard,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '📦 Info Aplikasi',
                        style: AppTextStyles.bodyBold
                            .copyWith(color: theme.textDark),
                      ),
                      const SizedBox(height: 12),
                      _infoRow('📱', 'Keuangan Cantik', theme),
                      _infoRow('🔢', 'Versi 1.0.0', theme),
                      _infoRow('📅', 'Rilis Oktober 2026', theme),
                      _infoRow('⚖️', 'MIT License', theme),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // ═══ COPYRIGHT ═══
                Text(
                  '© 2026 HM Production',
                  style: AppTextStyles.caption.copyWith(color: theme.textLight),
                ),
                const SizedBox(height: 4),
                Text(
                  'Dibuat dengan 💜 di Indonesia',
                  style: AppTextStyles.caption.copyWith(
                    color: theme.textLight,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _featureRow(String emoji, String text, dynamic theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text,
                style: AppTextStyles.body.copyWith(color: theme.textMedium)),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String emoji, String text, dynamic theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text,
                style: AppTextStyles.body.copyWith(color: theme.textMedium)),
          ),
        ],
      ),
    );
  }
}

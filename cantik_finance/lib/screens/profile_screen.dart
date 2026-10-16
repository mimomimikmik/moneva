import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/theme_manager.dart';
import '../services/database_service.dart';
import 'pet_screen.dart';
import 'achievements_screen.dart';
import 'settings_screen.dart';
import 'about_screen.dart';
import 'theme_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ThemeManager.current,
      builder: (context, theme, _) {
        return Scaffold(
          backgroundColor: theme.bg,
          appBar: AppBar(
            title: const Text('👤 Profil'),
            backgroundColor: theme.bg,
            iconTheme: IconThemeData(color: theme.textDark),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Avatar
                Container(
                  padding: const EdgeInsets.all(24),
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
                  child: const Text('🌸', style: TextStyle(fontSize: 48)),
                ),
                const SizedBox(height: 16),
                Text(
                  DatabaseService.settings
                      .get('user_name', defaultValue: 'Cantik') as String,
                  style: AppTextStyles.heading2.copyWith(color: theme.textDark),
                ),
                const SizedBox(height: 4),
                Text(
                  'cantik@email.com',
                  style: AppTextStyles.body.copyWith(color: theme.textMedium),
                ),
                const SizedBox(height: 24),

                // Stats
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.bgCard,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                          child: _statItem(
                              '${DatabaseService.getAllTransactions().length}',
                              'Transaksi',
                              theme)),
                      Container(width: 1, height: 40, color: theme.bgSoft),
                      Expanded(
                          child: _statItem('${DatabaseService.getStreak()}',
                              'Hari Streak', theme)),
                      Container(width: 1, height: 40, color: theme.bgSoft),
                      Expanded(
                          child: _statItem(
                              'Lvl ${DatabaseService.getPetLevel()}',
                              'Level',
                              theme)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Menu
                _buildMenuItem(
                  context,
                  '🐱',
                  'Pet Saya',
                  '${DatabaseService.getPetName()} • Level ${DatabaseService.getPetLevel()}',
                  theme,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PetScreen()),
                    );
                    setState(() {});
                  },
                ),
                _buildMenuItem(
                  context,
                  '🏆',
                  'Pencapaian',
                  '${DatabaseService.getUnlockedAchievements().length} badge terkumpul',
                  theme,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AchievementsScreen()),
                    );
                    setState(() {});
                  },
                ),
                _buildMenuItem(
                  context,
                  '🎯',
                  'Target & Budget',
                  'Kelola target tabungan',
                  theme,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            const Text('🎯 Fitur Target & Budget coming soon!'),
                        backgroundColor: theme.primary,
                      ),
                    );
                  },
                ),
                _buildMenuItem(
                  context,
                  '⚙️',
                  'Pengaturan Tema',
                  'Terang, gelap, atau ikuti sistem',
                  theme,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ThemeScreen()),
                    );
                    setState(() {});
                  },
                ),
                _buildMenuItem(
                  context,
                  'ℹ️',
                  'Tentang Aplikasi',
                  'Versi, developer, kontak',
                  theme,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AboutScreen()),
                    );
                  },
                ),

                const SizedBox(height: 32),

                // Footer
                Text(
                  'Dibuat dengan 💜 oleh HM Production',
                  style: AppTextStyles.caption.copyWith(color: theme.textLight),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text('v1.0.0',
                    style: AppTextStyles.caption.copyWith(
                      color: theme.textLight,
                      fontSize: 11,
                    )),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _statItem(String value, String label, dynamic theme) {
    return Column(
      children: [
        Text(value,
            style: AppTextStyles.heading3.copyWith(color: theme.textDark)),
        const SizedBox(height: 4),
        Text(label,
            style: AppTextStyles.caption.copyWith(color: theme.textLight)),
      ],
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    String emoji,
    String title,
    String subtitle,
    dynamic theme, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.bgCard,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: theme.bgSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(emoji, style: const TextStyle(fontSize: 22)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: AppTextStyles.bodyBold
                          .copyWith(color: theme.textDark)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: AppTextStyles.caption
                          .copyWith(color: theme.textLight)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: theme.textLight, size: 14),
          ],
        ),
      ),
    );
  }
}

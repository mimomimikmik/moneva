import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'pet_screen.dart';
import 'achievements_screen.dart';
import '../services/database_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('👤 Profil'),
        backgroundColor: AppColors.bg,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Avatar
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Text('🌸', style: TextStyle(fontSize: 48)),
            ),
            const SizedBox(height: 16),
            Text('Cantik', style: AppTextStyles.heading2),
            Text('cantik@email.com', style: AppTextStyles.body),
            const SizedBox(height: 32),

            // Stats
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Expanded(child: _statItem('28', 'Transaksi')),
                  Container(width: 1, height: 40, color: AppColors.bgSoft),
                  Expanded(child: _statItem('5', 'Hari Streak')),
                  Container(width: 1, height: 40, color: AppColors.bgSoft),
                  Expanded(child: _statItem('Lvl 5', 'Level')),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Menu
            _buildMenuItem(
              '🐱',
              'Pet Saya',
              '${DatabaseService.getPetName()} • Level ${DatabaseService.getPetLevel()}',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PetScreen()),
              ),
            ),
            _buildMenuItem(
              '🏆',
              'Pencapaian',
              '${DatabaseService.getUnlockedAchievements().length} badge terkumpul',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AchievementsScreen()),
              ),
            ),
            _buildMenuItem('🎯', 'Target & Budget', '3 target aktif'),
            _buildMenuItem('🔒', 'Keamanan', 'PIN aktif'),
            _buildMenuItem('💾', 'Backup & Restore', 'Terakhir: 2 hari lalu'),
            _buildMenuItem('⚙️', 'Pengaturan', 'Tema, bahasa, dll'),
            _buildMenuItem('❓', 'Bantuan', 'FAQ & kontak'),

            const SizedBox(height: 32),
            Text(
              'Dibuat dengan 💜 oleh HM Production',
              style: AppTextStyles.caption,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text('v1.0.0', style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String value, String label) {
    return Column(
      children: [
        Text(value, style: AppTextStyles.heading3),
        const SizedBox(height: 4),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }

  Widget _buildMenuItem(String emoji, String title, String subtitle,
      {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.bgSoft,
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
                  Text(title, style: AppTextStyles.bodyBold),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppTextStyles.caption),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                color: AppColors.textLight, size: 14),
          ],
        ),
      ),
    );
  }
}

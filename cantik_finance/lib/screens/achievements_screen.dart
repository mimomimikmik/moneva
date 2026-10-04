import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/theme_manager.dart';
import '../services/database_service.dart';
import '../data/achievements_data.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ThemeManager.current,
      builder: (context, theme, _) {
        return Scaffold(
          backgroundColor: theme.bg,
          appBar: AppBar(
            title: const Text('🏆 Pencapaian'),
            backgroundColor: theme.bg,
            iconTheme: IconThemeData(color: theme.textDark),
          ),
          body: FutureBuilder(
            future: Future.value(DatabaseService.getStats()),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final stats = snapshot.data as Map<String, dynamic>;
              final unlocked = DatabaseService.getUnlockedAchievements();

              Future.microtask(() async {
                for (final a in allAchievements) {
                  if (!unlocked.contains(a.id) &&
                      checkAchievement(a.id, stats)) {
                    await DatabaseService.unlockAchievement(a.id);
                    await DatabaseService.addXp(a.xpReward);
                  }
                }
              });

              final grouped = <String, List>{};
              for (final a in allAchievements) {
                grouped.putIfAbsent(a.category, () => []).add(a);
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummary(unlocked.length, theme),
                    const SizedBox(height: 24),
                    ...grouped.entries.map((entry) => _buildCategory(
                          entry.key,
                          entry.value,
                          unlocked,
                          theme,
                        )),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildSummary(int unlocked, dynamic theme) {
    final total = allAchievements.length;
    final progress = unlocked / total;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: theme.primaryGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text('🏆', style: TextStyle(fontSize: 40)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Koleksi Badge',
                        style: AppTextStyles.bodyBold.copyWith(
                          color: Colors.white,
                          fontSize: 16,
                        )),
                    const SizedBox(height: 4),
                    Text('$unlocked dari $total terbuka',
                        style: AppTextStyles.body.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        )),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.white.withOpacity(0.3),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategory(
      String category, List achievements, Set<String> unlocked, dynamic theme) {
    final categoryLabel = _categoryLabel(category);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12, top: 8),
          child: Text(categoryLabel,
              style: AppTextStyles.heading3.copyWith(color: theme.textDark)),
        ),
        ...achievements.map(
            (a) => _buildAchievementCard(a, unlocked.contains(a.id), theme)),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildAchievementCard(
      dynamic achievement, bool isUnlocked, dynamic theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnlocked ? theme.bgCard : theme.bgCard.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: isUnlocked
            ? Border.all(color: theme.primaryLight, width: 1.5)
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: isUnlocked ? theme.primaryLight : theme.bgSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: Text(
              isUnlocked ? achievement.emoji : '🔒',
              style: TextStyle(
                fontSize: isUnlocked ? 28 : 24,
                color: isUnlocked ? null : theme.textLight,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement.title,
                  style: AppTextStyles.bodyBold.copyWith(
                    color: isUnlocked ? theme.textDark : theme.textLight,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  achievement.description,
                  style:
                      AppTextStyles.caption.copyWith(color: theme.textMedium),
                ),
              ],
            ),
          ),
          if (isUnlocked)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: theme.success.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '+${achievement.xpReward} XP',
                style: AppTextStyles.caption.copyWith(
                  color: theme.success,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _categoryLabel(String category) {
    switch (category) {
      case 'transaction':
        return '📝 Transaksi';
      case 'income':
        return '💰 Pemasukan';
      case 'streak':
        return '🔥 Streak';
      case 'pet':
        return '🐱 Pet';
      case 'special':
        return '✨ Special';
      default:
        return category;
    }
  }
}

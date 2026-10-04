import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../theme/app_theme.dart';
import '../theme/theme_manager.dart';
import '../services/database_service.dart';

class PetScreen extends StatefulWidget {
  const PetScreen({super.key});

  @override
  State<PetScreen> createState() => _PetScreenState();
}

class _PetScreenState extends State<PetScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;
  bool _isFeeding = false;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..repeat(reverse: true);

    _bounceAnimation = Tween<double>(begin: 0, end: -10).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ThemeManager.current,
      builder: (context, theme, _) {
        return Scaffold(
          backgroundColor: theme.bg,
          appBar: AppBar(
            title: const Text('🐱 Pet Saya'),
            backgroundColor: theme.bg,
            iconTheme: IconThemeData(color: theme.textDark),
          ),
          body: ValueListenableBuilder(
            valueListenable: DatabaseService.pet.listenable(),
            builder: (context, box, _) {
              final level = DatabaseService.getPetLevel();
              final xp = DatabaseService.getPetXp();
              final name = DatabaseService.getPetName();
              final streak = DatabaseService.getStreak();
              final progress = DatabaseService.getXpProgress();
              final remaining = DatabaseService.getXpRemaining();
              final hunger = (DatabaseService.pet.get('hunger') ?? 100) as int;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildPetCard(name, level, streak, hunger, theme),
                    const SizedBox(height: 24),
                    _buildXpCard(xp, level, progress, remaining, theme),
                    const SizedBox(height: 20),
                    _buildStatsCard(theme),
                    const SizedBox(height: 20),
                    _buildActions(name, theme),
                    const SizedBox(height: 20),
                    _buildTips(theme),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildPetCard(
      String name, int level, int streak, int hunger, dynamic theme) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: theme.accentGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: theme.accent.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _bounceAnimation,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _bounceAnimation.value),
                child: child,
              );
            },
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                _petEmoji(level),
                style: const TextStyle(fontSize: 80),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            name,
            style: AppTextStyles.heading1.copyWith(
              color: Colors.white,
              fontSize: 28,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildBadge('Lvl $level', '⭐'),
              const SizedBox(width: 8),
              _buildBadge('$streak hari', '🔥'),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('🍖 Kenyang',
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        )),
                    Text('$hunger%',
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        )),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: hunger / 100,
                    minHeight: 8,
                    backgroundColor: Colors.white.withOpacity(0.3),
                    valueColor: AlwaysStoppedAnimation(
                      hunger > 50 ? Colors.white : Colors.orange,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String label, String emoji) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          Text(label,
              style: AppTextStyles.caption.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              )),
        ],
      ),
    );
  }

  Widget _buildXpCard(
      int xp, int level, double progress, int remaining, dynamic theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.bgCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text('⭐', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 8),
                  Text('Level $level',
                      style: AppTextStyles.heading3
                          .copyWith(color: theme.textDark)),
                ],
              ),
              Text('$xp XP',
                  style: AppTextStyles.bodyBold.copyWith(color: theme.primary)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              backgroundColor: theme.bgSoft,
              valueColor: AlwaysStoppedAnimation(theme.primary),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '💪 $remaining XP lagi untuk naik ke level ${level + 1}',
            style: AppTextStyles.caption.copyWith(color: theme.textMedium),
          ),
          const SizedBox(height: 8),
          Text(
            '💡 Dapatkan 10 XP setiap catat transaksi + 5 XP setiap beri makan pet',
            style: AppTextStyles.caption.copyWith(
              color: theme.textLight,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(dynamic theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.bgCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('📊 Statistik Pet',
              style: AppTextStyles.heading3.copyWith(color: theme.textDark)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                  child: _buildStatItem(
                '📝',
                '${DatabaseService.getAllTransactions().length}',
                'Transaksi',
                theme,
              )),
              Expanded(
                  child: _buildStatItem(
                '🔥',
                '${DatabaseService.getStreak()}',
                'Streak',
                theme,
              )),
              Expanded(
                  child: _buildStatItem(
                '⭐',
                '${DatabaseService.getPetXp()}',
                'Total XP',
                theme,
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
      String emoji, String value, String label, dynamic theme) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 28)),
        const SizedBox(height: 6),
        Text(value,
            style: AppTextStyles.heading3.copyWith(color: theme.textDark)),
        const SizedBox(height: 2),
        Text(label,
            style: AppTextStyles.caption.copyWith(color: theme.textLight)),
      ],
    );
  }

  Widget _buildActions(String name, dynamic theme) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _isFeeding ? null : () => _feedPet(),
            icon: Text(
              _isFeeding ? '⏳' : '🍖',
              style: const TextStyle(fontSize: 20),
            ),
            label: Text(_isFeeding ? 'Memberi makan...' : 'Beri Makan'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: theme.accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _editPetName(name),
            icon: const Icon(Icons.edit, size: 20),
            label: const Text('Ganti Nama'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              foregroundColor: theme.primaryDark,
              side: BorderSide(color: theme.primary, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTips(dynamic theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.primaryLight.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('💡', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tips Pet',
                    style:
                        AppTextStyles.bodyBold.copyWith(color: theme.textDark)),
                const SizedBox(height: 4),
                Text(
                  'Catat transaksi setiap hari biar pet kamu makin besar & dapat achievement!',
                  style:
                      AppTextStyles.caption.copyWith(color: theme.textMedium),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _petEmoji(int level) {
    if (level >= 10) return '🦁';
    if (level >= 7) return '🐯';
    if (level >= 5) return '🐈';
    if (level >= 3) return '😺';
    return '🐱';
  }

  Future<void> _feedPet() async {
    setState(() => _isFeeding = true);
    await Future.delayed(const Duration(milliseconds: 800));
    await DatabaseService.feedPet();
    setState(() => _isFeeding = false);

    if (mounted) {
      final theme = ThemeManager.theme;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('🍖 Nyam nyam! Pet kamu kenyang & dapat 5 XP'),
          backgroundColor: theme.success,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _editPetName(String currentName) async {
    final theme = ThemeManager.theme;
    final controller = TextEditingController(text: currentName);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('✏️ Ganti Nama Pet'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'Misal: Mochi, Cimol, Coki',
            filled: true,
            fillColor: theme.bgSoft,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          maxLength: 20,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) Navigator.pop(ctx, name);
            },
            style: ElevatedButton.styleFrom(backgroundColor: theme.primary),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      await DatabaseService.setPetName(result);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Nama pet diganti jadi "$result"'),
            backgroundColor: theme.success,
          ),
        );
      }
    }
  }
}

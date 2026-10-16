import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../services/database_service.dart';
import '../../theme/color_themes.dart' hide AppColors;
import '../all_transactions_screen.dart';
import '../add_screen.dart';

class BubbleKawaiiLayout extends StatelessWidget {
  const BubbleKawaiiLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: DatabaseService.transactions.listenable(),
      builder: (context, _, __) {
        final balance = DatabaseService.getBalance();
        final totalTx = DatabaseService.getAllTransactions().length;

        final formatter = NumberFormat.currency(
          locale: 'id_ID',
          symbol: 'Rp ',
          decimalDigits: 0,
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ═══ HEADER ═══
              _buildHeader(),
              const SizedBox(height: 24),

              // ═══ BUBBLE CHAT PET ═══
              _buildPetBubble(),
              const SizedBox(height: 8),

              // ═══ BUBBLE CHAT USER ═══
              _buildUserBubble(balance, formatter),
              const SizedBox(height: 32),

              // ═══ SALDO BESAR (di tengah) ═══
              _buildBalanceBubble(balance, totalTx, formatter),
              const SizedBox(height: 32),

              // ═══ AKSI CEPAT (3 tombol) ═══
              _buildQuickActions(context),
              const SizedBox(height: 24),

              // ═══ KARTU STREAK ═══
              _buildStreakCard(),
              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Text('Hai, Cantik!', style: AppTextStyles.heading1),
              const SizedBox(width: 8),
              const Text('✨', style: TextStyle(fontSize: 28)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Text('🌸', style: TextStyle(fontSize: 20)),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Text('💖', style: TextStyle(fontSize: 20)),
        ),
      ],
    );
  }

  Widget _buildPetBubble() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('🐱', style: TextStyle(fontSize: 36)),
        const SizedBox(width: 10),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFFF8D7E8),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomRight: Radius.circular(20),
                bottomLeft: Radius.circular(4),
              ),
            ),
            child: Text(
              'Ada yang baru hari ini?',
              style: AppTextStyles.body.copyWith(
                fontStyle: FontStyle.italic,
                color: AppColors.textDark,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUserBubble(double balance, NumberFormat formatter) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFFFFE0B2),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomRight: Radius.circular(4),
                bottomLeft: Radius.circular(20),
              ),
            ),
            child: Text(
              'Saldo kamu sekarang ${formatter.format(balance)} 🎉',
              style: AppTextStyles.body.copyWith(
                fontStyle: FontStyle.italic,
                color: AppColors.textDark,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Text('🙋‍♀️', style: TextStyle(fontSize: 36)),
      ],
    );
  }

  Widget _buildBalanceBubble(
    double balance,
    int totalTx,
    NumberFormat formatter,
  ) {
    return Center(
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              // Bubble/kantong besar dengan efek
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0).withOpacity(0.6),
                  shape: BoxShape.circle,
                ),
              ),
              Positioned(
                top: 10,
                child: const Text('👛', style: TextStyle(fontSize: 60)),
              ),
              Positioned(
                bottom: 60,
                child: Column(
                  children: [
                    Text(
                      formatter.format(balance),
                      style: AppTextStyles.heading1.copyWith(fontSize: 28),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$totalTx transaksi tercatat 📝',
                      style: AppTextStyles.caption.copyWith(
                        fontStyle: FontStyle.italic,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        // 📷 SCAN STRUK
        Expanded(
          child: _buildActionCard(
            '📷',
            'Scan\nStruk',
            const Color(0xFFFFE0EC),
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddScreen(autoStartScan: true),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 10),

        // 🎤 BICARA SAJA
        Expanded(
          child: _buildActionCard(
            '🎤',
            'Bicara\nSaja',
            const Color(0xFFFFF3C4),
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddScreen(autoStartVoice: true),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 10),

        // ✏️ CATAT MANUAL
        Expanded(
          child: _buildActionCard(
            '✏️',
            'Catat\nManual',
            const Color(0xFFD4F1DD),
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddScreen(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(
    String emoji,
    String label,
    Color bgColor,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 34)),
            const SizedBox(height: 10),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyBold.copyWith(
                fontSize: 13,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakCard() {
    final streak = DatabaseService.getStreak();
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.accent.withOpacity(0.5),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              const Text('🌟', style: TextStyle(fontSize: 48)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kamu Hebat!',
                      style: AppTextStyles.heading3.copyWith(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Sudah $streak kali kamu konsisten\nmencatat keuangan 💕',
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.white.withOpacity(0.95),
                        fontStyle: FontStyle.italic,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: -10,
          right: 16,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Text('🏆', style: TextStyle(fontSize: 22)),
          ),
        ),
      ],
    );
  }
}

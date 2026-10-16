import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../services/database_service.dart';
import '../../theme/color_themes.dart' hide AppColors;
import '../all_transactions_screen.dart';
import '../add_screen.dart';

class PolaroidGridLayout extends StatelessWidget {
  const PolaroidGridLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: DatabaseService.transactions.listenable(),
      builder: (context, _, __) {
        final balance = DatabaseService.getBalance();
        final byCategory = DatabaseService.getExpenseByCategory();

        final sortedCats = byCategory.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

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
              _buildHeader(context),
              const SizedBox(height: 24),

              // ═══ HERO CARD (Saldo) ═══
              _buildHeroCard(balance, formatter),
              const SizedBox(height: 24),

              // ═══ GRID POLAROID KATEGORI ═══
              if (sortedCats.isEmpty)
                _buildEmptyState()
              else
                _buildPolaroidGrid(sortedCats, formatter),

              const SizedBox(height: 24),

              // ═══ TOMBOL CATAT MOMEN ═══
              Center(
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddScreen()),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: AppColors.accentDark,
                        width: 1.5,
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('📸', style: TextStyle(fontSize: 18)),
                        const SizedBox(width: 8),
                        Text(
                          'Catat Momen Baru',
                          style: AppTextStyles.bodyBold.copyWith(
                            color: AppColors.accentDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Scrapbook', style: AppTextStyles.heading1),
                  const SizedBox(width: 8),
                  const Text('📷', style: TextStyle(fontSize: 26)),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Koleksi momen finansialmu',
                style: AppTextStyles.caption.copyWith(
                  fontStyle: FontStyle.italic,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeroCard(double balance, NumberFormat formatter) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: Text('💖', style: TextStyle(fontSize: 56)),
          ),
          const SizedBox(height: 20),
          Text(
            'Saldo Kamu',
            style: AppTextStyles.caption.copyWith(
              fontStyle: FontStyle.italic,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            formatter.format(balance),
            style: AppTextStyles.heading1.copyWith(fontSize: 30),
          ),
        ],
      ),
    );
  }

  Widget _buildPolaroidGrid(
    List<MapEntry<String, double>> sortedCats,
    NumberFormat formatter,
  ) {
    final display = sortedCats.take(6).toList();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.78,
      ),
      itemCount: display.length,
      itemBuilder: (context, index) {
        final entry = display[index];
        return _buildPolaroidCard(entry.key, entry.value, formatter);
      },
    );
  }

  Widget _buildPolaroidCard(
    String category,
    double amount,
    NumberFormat formatter,
  ) {
    final bgColor = _colorForCategory(category);
    final emoji = _emojiForCategory(category);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Foto area
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(6),
              ),
              alignment: Alignment.center,
              child: Text(emoji, style: const TextStyle(fontSize: 52)),
            ),
          ),
          const SizedBox(height: 10),
          // Caption ala polaroid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category,
                  style: AppTextStyles.caption.copyWith(
                    fontStyle: FontStyle.italic,
                    fontSize: 12,
                    color: AppColors.textMedium,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  formatter.format(amount),
                  style: AppTextStyles.bodyBold.copyWith(fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text('📷', style: TextStyle(fontSize: 60)),
          const SizedBox(height: 12),
          Text('Album masih kosong', style: AppTextStyles.bodyBold),
          const SizedBox(height: 4),
          Text(
            'Yuk mulai kumpulkan momen finansialmu!',
            style: AppTextStyles.caption.copyWith(fontStyle: FontStyle.italic),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _emojiForCategory(String name) {
    const map = {
      'Makanan': '🍔',
      'Minuman': '🧋',
      'Transport': '🚗',
      'Belanja': '🛍️',
      'Beauty': '💄',
      'Kesehatan': '💊',
      'Hiburan': '🎬',
      'Pendidikan': '📚',
      'Rumah': '🏠',
      'Tagihan': '🧾',
      'Listrik': '⚡',
      'Pulsa': '📱',
      'Lainnya': '📦',
      'Gaji': '💰',
      'Bonus': '🎁',
      'Investasi': '📈',
      'Hadiah': '💝',
    };
    return map[name] ?? '📦';
  }

  Color _colorForCategory(String name) {
    const map = {
      'Makanan': Color(0xFFFFE082),
      'Minuman': Color(0xFFF8BBD0),
      'Transport': Color(0xFFB3E5FC),
      'Belanja': Color(0xFFF8BBD0),
      'Beauty': Color(0xFFFFCDD2),
      'Kesehatan': Color(0xFFB2DFDB),
      'Hiburan': Color(0xFFE1BEE7),
      'Pendidikan': Color(0xFFC5CAE9),
      'Rumah': Color(0xFFFFE082),
      'Tagihan': Color(0xFFBBDEFB),
      'Listrik': Color(0xFFFFF9C4),
      'Pulsa': Color(0xFFB3E5FC),
      'Lainnya': Color(0xFFCFD8DC),
      'Gaji': Color(0xFFC8E6C9),
      'Bonus': Color(0xFFFFF9C4),
      'Investasi': Color(0xFFB2EBF2),
      'Hadiah': Color(0xFFF8BBD0),
    };
    return map[name] ?? const Color(0xFFCFD8DC);
  }
}

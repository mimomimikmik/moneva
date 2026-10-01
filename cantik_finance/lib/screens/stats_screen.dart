import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('📊 Statistik'),
        backgroundColor: AppColors.bg,
      ),
      body: ValueListenableBuilder(
        valueListenable: DatabaseService.transactions.listenable(),
        builder: (context, box, _) {
          final totalIncome = DatabaseService.getTotalIncome();
          final totalExpense = DatabaseService.getTotalExpense();
          final byCategory = DatabaseService.getExpenseByCategory();
          final allTx = DatabaseService.getAllTransactions();

          // Sort kategori by amount desc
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
                // Summary cards
                Row(
                  children: [
                    Expanded(
                        child: _buildSummaryCard(
                      '💚 Pemasukan',
                      formatter.format(totalIncome),
                      AppColors.mint,
                    )),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _buildSummaryCard(
                      '❤️ Pengeluaran',
                      formatter.format(totalExpense),
                      AppColors.coral,
                    )),
                  ],
                ),
                const SizedBox(height: 24),

                // Total transaksi
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      const Text('📝', style: TextStyle(fontSize: 36)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Transaksi',
                              style: AppTextStyles.body.copyWith(
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${allTx.length} transaksi',
                              style: AppTextStyles.heading3.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Chart placeholder
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('🍩 Pengeluaran per Kategori',
                          style: AppTextStyles.heading3),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 180,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('📊', style: TextStyle(fontSize: 60)),
                              const SizedBox(height: 8),
                              Text(
                                byCategory.isEmpty
                                    ? 'Belum ada pengeluaran'
                                    : 'Chart akan di sini',
                                style: AppTextStyles.body,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Rincian kategori
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('🏷️ Rincian Kategori',
                          style: AppTextStyles.heading3),
                      const SizedBox(height: 16),
                      if (sortedCats.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child: Text(
                              'Belum ada transaksi pengeluaran',
                              style: AppTextStyles.caption,
                            ),
                          ),
                        )
                      else
                        ...sortedCats.map((entry) {
                          final percent = totalExpense > 0
                              ? entry.value / totalExpense
                              : 0.0;
                          return _buildCategoryRow(
                            _emojiForCategory(entry.key),
                            entry.key,
                            formatter.format(entry.value),
                            percent,
                          );
                        }),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption),
          const SizedBox(height: 8),
          Text(value, style: AppTextStyles.moneySmall.copyWith(fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildCategoryRow(
      String emoji, String name, String amount, double percent) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.bgSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(emoji, style: const TextStyle(fontSize: 20)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(name, style: AppTextStyles.bodyBold),
                    Text(amount, style: AppTextStyles.bodyBold),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: percent,
                    minHeight: 6,
                    backgroundColor: AppColors.bgSoft,
                    valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                  ),
                ),
              ],
            ),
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
      'Gaji': '💰',
      'Bonus': '🎁',
      'Investasi': '📈',
      'Hadiah': '💝',
      'Tagihan': '🧾',
      'Listrik': '⚡',
      'Pulsa': '📱',
      'Lainnya': '📦',
    };
    return map[name] ?? '📦';
  }
}

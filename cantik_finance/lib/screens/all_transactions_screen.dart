import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_detail_screen.dart';
import 'search_screen.dart';
import 'filter_screen.dart';

class AllTransactionsScreen extends StatefulWidget {
  const AllTransactionsScreen({super.key});

  @override
  State<AllTransactionsScreen> createState() => _AllTransactionsScreenState();
}

class _AllTransactionsScreenState extends State<AllTransactionsScreen> {
  String _sortBy = 'date_desc';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('📋 Semua Transaksi'),
        backgroundColor: AppColors.bg,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Cari',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: 'Filter',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FilterScreen()),
              );
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            tooltip: 'Sort',
            onSelected: (value) => setState(() => _sortBy = value),
            itemBuilder: (_) => [
              _sortItem('date_desc', '📅 Terbaru'),
              _sortItem('date_asc', '📅 Terlama'),
              _sortItem('amount_desc', '💸 Nominal Besar'),
              _sortItem('amount_asc', '💸 Nominal Kecil'),
            ],
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: DatabaseService.transactions.listenable(),
        builder: (context, box, _) {
          final list = DatabaseService.filterAdvanced(sortBy: _sortBy);

          if (list.isEmpty) {
            return _buildEmpty();
          }

          // Hitung total
          double totalIncome = 0, totalExpense = 0;
          for (final t in list) {
            if (t['isIncome'] == true) {
              totalIncome += (t['amount'] as num).toDouble();
            } else {
              totalExpense += (t['amount'] as num).toDouble();
            }
          }

          final formatter = NumberFormat.currency(
            locale: 'id_ID',
            symbol: 'Rp ',
            decimalDigits: 0,
          );

          return Column(
            children: [
              // Summary bar
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('💚 Pemasukan', style: AppTextStyles.caption),
                          const SizedBox(height: 2),
                          Text(formatter.format(totalIncome),
                              style: AppTextStyles.bodyBold.copyWith(
                                color: AppColors.success,
                                fontSize: 13,
                              )),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 32, color: AppColors.bgSoft),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('❤️ Pengeluaran',
                                style: AppTextStyles.caption),
                            const SizedBox(height: 2),
                            Text(formatter.format(totalExpense),
                                style: AppTextStyles.bodyBold.copyWith(
                                  color: AppColors.coral,
                                  fontSize: 13,
                                )),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Info jumlah
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Text('${list.length} transaksi',
                        style: AppTextStyles.caption),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final t = list[index];
                    return TransactionTile(
                      transaction: t,
                      onTap: () => TransactionDetailSheet.show(context, t),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  PopupMenuItem<String> _sortItem(String value, String label) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          if (_sortBy == value)
            const Icon(Icons.check, size: 18, color: AppColors.primary),
          if (_sortBy == value) const SizedBox(width: 8),
          if (_sortBy != value) const SizedBox(width: 26),
          Text(label),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📭', style: TextStyle(fontSize: 80)),
            const SizedBox(height: 16),
            Text('Belum ada transaksi', style: AppTextStyles.heading3),
            const SizedBox(height: 8),
            Text('Yuk mulai catat transaksi pertamamu!',
                style: AppTextStyles.body, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

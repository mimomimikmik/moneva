import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../theme/theme_manager.dart';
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
    return ValueListenableBuilder(
      valueListenable: ThemeManager.current,
      builder: (context, theme, _) {
        return Scaffold(
          backgroundColor: theme.bg,
          appBar: AppBar(
            title: const Text('📋 Semua Transaksi'),
            backgroundColor: theme.bg,
            iconTheme: IconThemeData(color: theme.textDark),
            actions: [
              IconButton(
                icon: const Icon(Icons.search),
                tooltip: 'Cari',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SearchScreen()),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.tune),
                tooltip: 'Filter',
                onPressed: () {
                  Navigator.push(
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
                  _sortItem('date_desc', '📅 Terbaru', theme),
                  _sortItem('date_asc', '📅 Terlama', theme),
                  _sortItem('amount_desc', '💸 Nominal Besar', theme),
                  _sortItem('amount_asc', '💸 Nominal Kecil', theme),
                ],
              ),
            ],
          ),
          body: ValueListenableBuilder(
            valueListenable: DatabaseService.transactions.listenable(),
            builder: (context, box, _) {
              final list = DatabaseService.filterAdvanced(sortBy: _sortBy);

              if (list.isEmpty) {
                return _buildEmpty(theme);
              }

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
                  Container(
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                    decoration: BoxDecoration(
                      color: theme.bgCard,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('💚 Pemasukan',
                                  style: AppTextStyles.caption
                                      .copyWith(color: theme.textLight)),
                              const SizedBox(height: 2),
                              Text(formatter.format(totalIncome),
                                  style: AppTextStyles.bodyBold.copyWith(
                                    color: theme.success,
                                    fontSize: 13,
                                  )),
                            ],
                          ),
                        ),
                        Container(width: 1, height: 32, color: theme.bgSoft),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('❤️ Pengeluaran',
                                    style: AppTextStyles.caption
                                        .copyWith(color: theme.textLight)),
                                const SizedBox(height: 2),
                                Text(formatter.format(totalExpense),
                                    style: AppTextStyles.bodyBold.copyWith(
                                      color: theme.coral,
                                      fontSize: 13,
                                    )),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Text('${list.length} transaksi',
                            style: AppTextStyles.caption
                                .copyWith(color: theme.textLight)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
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
      },
    );
  }

  PopupMenuItem<String> _sortItem(String value, String label, dynamic theme) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          if (_sortBy == value)
            Icon(Icons.check, size: 18, color: theme.primary),
          if (_sortBy == value) const SizedBox(width: 8),
          if (_sortBy != value) const SizedBox(width: 26),
          Text(label, style: TextStyle(color: theme.textDark)),
        ],
      ),
    );
  }

  Widget _buildEmpty(dynamic theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📭', style: TextStyle(fontSize: 80)),
            const SizedBox(height: 16),
            Text('Belum ada transaksi',
                style: AppTextStyles.heading3.copyWith(color: theme.textDark)),
            const SizedBox(height: 8),
            Text('Yuk mulai catat transaksi pertamamu!',
                style: AppTextStyles.body.copyWith(color: theme.textMedium),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  final List<String> _quickKeywords = [
    'makan',
    'minum',
    'transport',
    'belanja',
    'gaji',
    'listrik',
    'pulsa',
    'kesehatan',
    'hiburan',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(16),
          ),
          child: TextField(
            controller: _searchController,
            autofocus: true,
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: 'Cari transaksi...',
              hintStyle: AppTextStyles.body,
              icon: const Icon(Icons.search, color: AppColors.primary),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 20),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
            ),
            style: AppTextStyles.body,
            onChanged: (value) {
              setState(() => _query = value.trim());
            },
          ),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: DatabaseService.transactions.listenable(),
        builder: (context, box, _) {
          if (_query.isEmpty) {
            return _buildQuickKeywords();
          }

          final results = DatabaseService.filterAdvanced(search: _query);

          if (results.isEmpty) {
            return _buildNoResults();
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
                child: Row(
                  children: [
                    Text(
                      '${results.length} hasil untuk "$_query"',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final t = results[index];
                    return _buildResultTile(t, _query);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQuickKeywords() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('🔥 Kata kunci populer', style: AppTextStyles.bodyBold),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _quickKeywords.map((keyword) {
              return GestureDetector(
                onTap: () {
                  _searchController.text = keyword;
                  setState(() => _query = keyword);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: AppColors.primaryLight, width: 1.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.search,
                          size: 14, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Text(keyword, style: AppTextStyles.body),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Text('💡', style: TextStyle(fontSize: 40)),
                const SizedBox(height: 8),
                Text('Tips Pencarian', style: AppTextStyles.bodyBold),
                const SizedBox(height: 8),
                Text(
                  'Cari berdasarkan:\n'
                  '• Nama transaksi (mis. "boba")\n'
                  '• Kategori (mis. "makanan")\n'
                  '• Wallet (mis. "BCA")\n'
                  '• Atau kombinasi',
                  style: AppTextStyles.caption,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🔍', style: TextStyle(fontSize: 80)),
            const SizedBox(height: 16),
            Text('Tidak ada hasil', style: AppTextStyles.heading3),
            const SizedBox(height: 8),
            Text('untuk "$_query"', style: AppTextStyles.body),
            const SizedBox(height: 20),
            Text(
              'Coba kata kunci lain atau\nperiksa ejaanmu',
              style: AppTextStyles.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultTile(Map<String, dynamic> t, String query) {
    return TransactionTile(
      transaction: t,
      onTap: () => TransactionDetailSheet.show(context, t),
    );
  }
}

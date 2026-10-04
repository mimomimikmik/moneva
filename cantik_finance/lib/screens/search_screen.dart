import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../theme/app_theme.dart';
import '../theme/theme_manager.dart';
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
    return ValueListenableBuilder(
      valueListenable: ThemeManager.current,
      builder: (context, theme, _) {
        return Scaffold(
          backgroundColor: theme.bg,
          appBar: AppBar(
            backgroundColor: theme.bg,
            iconTheme: IconThemeData(color: theme.textDark),
            title: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: theme.bgCard,
                borderRadius: BorderRadius.circular(16),
              ),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                style: TextStyle(color: theme.textDark),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Cari transaksi...',
                  hintStyle: TextStyle(color: theme.textLight),
                  icon: Icon(Icons.search, color: theme.primary),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear,
                              size: 20, color: theme.textLight),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                ),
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
                return _buildQuickKeywords(theme);
              }

              final results = DatabaseService.filterAdvanced(search: _query);

              if (results.isEmpty) {
                return _buildNoResults(theme);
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
                            color: theme.primaryDark,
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

  Widget _buildQuickKeywords(dynamic theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('🔥 Kata kunci populer',
              style: AppTextStyles.bodyBold.copyWith(color: theme.textDark)),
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
                    color: theme.bgCard,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: theme.primaryLight, width: 1.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.search, size: 14, color: theme.primary),
                      const SizedBox(width: 6),
                      Text(keyword,
                          style: AppTextStyles.body
                              .copyWith(color: theme.textDark)),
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
              color: theme.bgCard,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Text('💡', style: TextStyle(fontSize: 40)),
                const SizedBox(height: 8),
                Text('Tips Pencarian',
                    style:
                        AppTextStyles.bodyBold.copyWith(color: theme.textDark)),
                const SizedBox(height: 8),
                Text(
                  'Cari berdasarkan:\n'
                  '• Nama transaksi (mis. "boba")\n'
                  '• Kategori (mis. "makanan")\n'
                  '• Wallet (mis. "BCA")\n'
                  '• Atau kombinasi',
                  style:
                      AppTextStyles.caption.copyWith(color: theme.textMedium),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults(dynamic theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🔍', style: TextStyle(fontSize: 80)),
            const SizedBox(height: 16),
            Text('Tidak ada hasil',
                style: AppTextStyles.heading3.copyWith(color: theme.textDark)),
            const SizedBox(height: 8),
            Text('untuk "$_query"',
                style: AppTextStyles.body.copyWith(color: theme.textMedium)),
            const SizedBox(height: 20),
            Text(
              'Coba kata kunci lain atau\nperiksa ejaanmu',
              style: AppTextStyles.caption.copyWith(color: theme.textLight),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

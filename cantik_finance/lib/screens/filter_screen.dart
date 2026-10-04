import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../theme/theme_manager.dart';
import '../services/database_service.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_detail_screen.dart';
import '../models/transaction.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  String? _datePreset;
  final Set<String> _selectedCategories = {};
  final Set<String> _selectedWallets = {};
  String? _typeFilter;
  double? _minAmount;
  double? _maxAmount;

  final _minController = TextEditingController();
  final _maxController = TextEditingController();

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilter =>
      _startDate != null ||
      _endDate != null ||
      _selectedCategories.isNotEmpty ||
      _selectedWallets.isNotEmpty ||
      _typeFilter != null ||
      _minAmount != null ||
      _maxAmount != null;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ThemeManager.current,
      builder: (context, theme, _) {
        return Scaffold(
          backgroundColor: theme.bg,
          appBar: AppBar(
            title: const Text('⚙️ Filter'),
            backgroundColor: theme.bg,
            iconTheme: IconThemeData(color: theme.textDark),
            actions: [
              if (_hasActiveFilter)
                TextButton(
                  onPressed: _resetFilter,
                  child: Text('Reset', style: TextStyle(color: theme.danger)),
                ),
            ],
          ),
          body: ValueListenableBuilder(
            valueListenable: DatabaseService.transactions.listenable(),
            builder: (context, box, _) {
              final results = _applyFilter();
              final allCategories = <String>{
                ...Categories.expense.map((c) => c['name'] as String),
                ...Categories.income.map((c) => c['name'] as String),
                ...DatabaseService.getUsedCategories(),
              }.toList()
                ..sort();

              final allWallets = <String>{
                ...Categories.wallets.map((w) => w['name'] as String),
                ...DatabaseService.getUsedWallets(),
              }.toList()
                ..sort();

              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionHeader('📅 Tanggal', theme),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _presetChip('Hari Ini', 'today', theme),
                              _presetChip('Minggu Ini', 'week', theme),
                              _presetChip('Bulan Ini', 'month', theme),
                              _presetChip('Bulan Lalu', 'last_month', theme),
                              _presetChip('3 Bulan', '3month', theme),
                              _presetChip('1 Tahun', 'year', theme),
                              _presetChip('Custom', 'custom', theme),
                            ],
                          ),
                          if (_startDate != null && _endDate != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: theme.primaryLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.event,
                                      size: 18, color: theme.primaryDark),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${DateFormat('d MMM yyyy', 'id_ID').format(_startDate!)} '
                                      '→ ${DateFormat('d MMM yyyy', 'id_ID').format(_endDate!)}',
                                      style: AppTextStyles.bodyBold.copyWith(
                                        color: theme.primaryDark,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          _sectionHeader('💰 Tipe Transaksi', theme),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(child: _typeChip('Semua', null, theme)),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: _typeChip(
                                      '💚 Pemasukan', 'income', theme)),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: _typeChip(
                                      '❤️ Pengeluaran', 'expense', theme)),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if (allCategories.isNotEmpty) ...[
                            _sectionHeader(
                                '🏷️ Kategori (${_selectedCategories.length} dipilih)',
                                theme),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: allCategories.map((cat) {
                                final selected =
                                    _selectedCategories.contains(cat);
                                final emoji = _emojiForCategory(cat);
                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      if (selected) {
                                        _selectedCategories.remove(cat);
                                      } else {
                                        _selectedCategories.add(cat);
                                      }
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? theme.primary
                                          : theme.bgCard,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: selected
                                            ? theme.primaryDark
                                            : theme.primaryLight,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(emoji,
                                            style:
                                                const TextStyle(fontSize: 14)),
                                        const SizedBox(width: 6),
                                        Text(
                                          cat,
                                          style: AppTextStyles.caption.copyWith(
                                            color: selected
                                                ? Colors.white
                                                : theme.textDark,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 24),
                          ],
                          if (allWallets.isNotEmpty) ...[
                            _sectionHeader(
                                '🏦 Wallet (${_selectedWallets.length} dipilih)',
                                theme),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: allWallets.map((w) {
                                final selected = _selectedWallets.contains(w);
                                final emoji = _emojiForWallet(w);
                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      if (selected) {
                                        _selectedWallets.remove(w);
                                      } else {
                                        _selectedWallets.add(w);
                                      }
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? theme.primary
                                          : theme.bgCard,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: selected
                                            ? theme.primaryDark
                                            : theme.primaryLight,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(emoji,
                                            style:
                                                const TextStyle(fontSize: 14)),
                                        const SizedBox(width: 6),
                                        Text(
                                          w,
                                          style: AppTextStyles.caption.copyWith(
                                            color: selected
                                                ? Colors.white
                                                : theme.textDark,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 24),
                          ],
                          _sectionHeader('💵 Range Nominal', theme),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _minController,
                                  keyboardType: TextInputType.number,
                                  style: TextStyle(color: theme.textDark),
                                  decoration: InputDecoration(
                                    hintText: 'Min',
                                    hintStyle:
                                        TextStyle(color: theme.textLight),
                                    prefixText: 'Rp ',
                                    prefixStyle:
                                        TextStyle(color: theme.textMedium),
                                    filled: true,
                                    fillColor: theme.bgCard,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 12),
                                  ),
                                  onChanged: (v) {
                                    setState(() {
                                      _minAmount = double.tryParse(v);
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: _maxController,
                                  keyboardType: TextInputType.number,
                                  style: TextStyle(color: theme.textDark),
                                  decoration: InputDecoration(
                                    hintText: 'Max',
                                    hintStyle:
                                        TextStyle(color: theme.textLight),
                                    prefixText: 'Rp ',
                                    prefixStyle:
                                        TextStyle(color: theme.textMedium),
                                    filled: true,
                                    fillColor: theme.bgCard,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 12),
                                  ),
                                  onChanged: (v) {
                                    setState(() {
                                      _maxAmount = double.tryParse(v);
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),
                          _sectionHeader(
                              '🎯 Hasil (${results.length} transaksi)', theme),
                          const SizedBox(height: 12),
                          if (results.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(30),
                              decoration: BoxDecoration(
                                color: theme.bgCard,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  const Text('🔍',
                                      style: TextStyle(fontSize: 40)),
                                  const SizedBox(height: 8),
                                  Text('Tidak ada yang cocok',
                                      style: AppTextStyles.body
                                          .copyWith(color: theme.textMedium)),
                                ],
                              ),
                            )
                          else
                            ...results.take(20).map((t) => TransactionTile(
                                  transaction: t,
                                  onTap: () {
                                    TransactionDetailSheet.show(context, t);
                                  },
                                )),
                          if (results.length > 20)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                  '... dan ${results.length - 20} lainnya',
                                  style: AppTextStyles.caption
                                      .copyWith(color: theme.textLight)),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.bgCard,
                      boxShadow: [
                        BoxShadow(
                          color: theme.primary.withOpacity(0.1),
                          blurRadius: 15,
                          offset: const Offset(0, -5),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: theme.primary,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(
                            _hasActiveFilter
                                ? 'Lihat ${results.length} Hasil ✨'
                                : 'Tutup',
                          ),
                        ),
                      ),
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

  Widget _sectionHeader(String title, dynamic theme) {
    return Text(title,
        style: AppTextStyles.bodyBold.copyWith(color: theme.textDark));
  }

  Widget _presetChip(String label, String value, dynamic theme) {
    final active = _datePreset == value;
    return GestureDetector(
      onTap: () => _handlePreset(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: active ? theme.primary : theme.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? theme.primaryDark : theme.primaryLight,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: active ? Colors.white : theme.textDark,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _typeChip(String label, String? value, dynamic theme) {
    final active = _typeFilter == value;
    return GestureDetector(
      onTap: () => setState(() => _typeFilter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? theme.primary : theme.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? theme.primaryDark : theme.primaryLight,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.caption.copyWith(
            color: active ? Colors.white : theme.textDark,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  void _handlePreset(String preset) {
    final now = DateTime.now();
    DateTime? start;
    DateTime? end;

    switch (preset) {
      case 'today':
        start = DateTime(now.year, now.month, now.day);
        end = DateTime(now.year, now.month, now.day, 23, 59, 59);
        break;
      case 'week':
        start = now.subtract(Duration(days: now.weekday - 1));
        start = DateTime(start.year, start.month, start.day);
        end = now;
        break;
      case 'month':
        start = DateTime(now.year, now.month, 1);
        end = now;
        break;
      case 'last_month':
        start = DateTime(now.year, now.month - 1, 1);
        end = DateTime(now.year, now.month, 0, 23, 59, 59);
        break;
      case '3month':
        start = DateTime(now.year, now.month - 3, 1);
        end = now;
        break;
      case 'year':
        start = DateTime(now.year, 1, 1);
        end = now;
        break;
      case 'custom':
        _pickCustomRange();
        return;
    }

    setState(() {
      _datePreset = preset;
      _startDate = start;
      _endDate = end;
    });
  }

  Future<void> _pickCustomRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('id', 'ID'),
    );

    if (picked != null) {
      setState(() {
        _datePreset = 'custom';
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  List<Map<String, dynamic>> _applyFilter() {
    return DatabaseService.filterAdvanced(
      startDate: _startDate,
      endDate: _endDate,
      categories:
          _selectedCategories.isEmpty ? null : _selectedCategories.toList(),
      wallets: _selectedWallets.isEmpty ? null : _selectedWallets.toList(),
      isIncome: _typeFilter == null ? null : _typeFilter == 'income',
      minAmount: _minAmount,
      maxAmount: _maxAmount,
    );
  }

  void _resetFilter() {
    setState(() {
      _startDate = null;
      _endDate = null;
      _datePreset = null;
      _selectedCategories.clear();
      _selectedWallets.clear();
      _typeFilter = null;
      _minAmount = null;
      _maxAmount = null;
      _minController.clear();
      _maxController.clear();
    });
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
    return map[name] ?? '🏷️';
  }

  String _emojiForWallet(String name) {
    const map = {
      'Cash': '💵',
      'BCA': '🏦',
      'GoPay': '💙',
      'OVO': '💜',
      'Dana': '💚',
      'ShopeePay': '🧡',
    };
    return map[name] ?? '👛';
  }
}
